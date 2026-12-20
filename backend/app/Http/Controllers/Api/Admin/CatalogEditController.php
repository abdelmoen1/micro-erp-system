<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\CatalogImage;
use App\Models\CatalogProduct;
use App\Models\Product;
use App\Services\AuditService;
use App\Support\Barcode;
use App\Support\Quantity;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

/**
 * Platform admin: adds an item to the shared catalog, corrects a shared catalog item's name and gives it a photo, which every store's
 * app shows. A rename may also rename the stores' own products that still carry the old name; a
 * store that named the product itself keeps its name. Products linked to the item are touched, so
 * phones fetch the new name or photo on their next sync.
 */
class CatalogEditController extends Controller
{
    /** Enough for a product photo the browser already shrank (about 512 px). */
    public const MAX_IMAGE_KB = 400;

    public function __construct(private AuditService $audit)
    {
    }

    /**
     * POST /admin/catalog-products {barcode, name, unit?}
     * Adds an item to the shared catalog before any shop sells it: only its identity (no price,
     * stock or supplier). A shop that later scans the barcode gets the name and photo ready.
     */
    public function store(Request $request)
    {
        $request->merge(['barcode' => is_string($request->barcode) ? Barcode::normalize($request->barcode) : $request->barcode]);
        $data = $request->validate([
            'barcode' => ['required', 'string', 'max:64'],
            'name' => ['required', 'string', 'max:255'],
            'unit' => ['sometimes', 'string', Rule::in(Quantity::UNITS)],
        ], [
            'barcode.required' => 'امسح الباركود أو اكتبه.',
            'name.required' => 'اكتب اسم المنتج.',
            'name.max' => 'اسم المنتج طويل.',
        ]);

        if (!Barcode::isGlobal($data['barcode'])) {
            throw ValidationException::withMessages(['barcode' => ['هذا باركود محلي (من المحل)، مش باركود مصنع.']]);
        }
        $existing = CatalogProduct::query()->where('barcode', $data['barcode'])->first();
        if ($existing) {
            return response()->json([
                'message' => 'هذا الباركود موجود بالكتالوج باسم «' . $existing->name . '».',
                'errors' => ['barcode' => ['هذا الباركود موجود بالكتالوج باسم «' . $existing->name . '».']],
                'data' => $this->summary($existing),
            ], 422);
        }

        $item = CatalogProduct::create([
            'barcode' => $data['barcode'],
            'name' => trim($data['name']),
            'unit' => $data['unit'] ?? Quantity::UNIT_PIECE,
            'created_by' => $request->user()->id,
        ]);
        $this->audit->record('platform.catalog_added', $item, ['barcode' => $item->barcode]);

        return response()->json(['message' => 'انضاف المنتج للكتالوج.', 'data' => $this->summary($item)], 201);
    }

    /** PATCH /admin/catalog-products/{catalogProduct} {name, apply_to_stores} */
    public function update(Request $request, CatalogProduct $catalogProduct)
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'apply_to_stores' => ['sometimes', 'boolean'],
        ], [
            'name.required' => 'اكتب اسم المنتج.',
            'name.max' => 'اسم المنتج طويل.',
        ]);
        $name = trim($data['name']);
        $old = $catalogProduct->name;

        $renamed = DB::transaction(function () use ($catalogProduct, $name, $old, $data) {
            $catalogProduct->update(['name' => $name]);
            if (!($data['apply_to_stores'] ?? false) || $name === $old) {
                return 0;
            }

            return Product::query()
                ->where('catalog_product_id', $catalogProduct->id)
                ->where('name', $old)
                ->update(['name' => $name, 'updated_at' => now()]);
        });

        $this->audit->record('platform.catalog_renamed', $catalogProduct, [
            'before' => $old,
            'after' => $name,
            'store_products_renamed' => $renamed,
        ]);

        return response()->json([
            'message' => $renamed > 0 ? "تم تغيير الاسم، وفي {$renamed} متجر كمان." : 'تم تغيير الاسم.',
            'data' => $this->summary($catalogProduct->refresh()) + ['store_products_renamed' => $renamed],
        ]);
    }

    /** POST /admin/catalog-products/{catalogProduct}/image (multipart `image`) */
    public function storeImage(Request $request, CatalogProduct $catalogProduct)
    {
        $file = $request->validate([
            'image' => ['required', 'file', 'mimes:jpg,jpeg,png,webp', 'max:' . self::MAX_IMAGE_KB, 'dimensions:max_width=2048,max_height=2048'],
        ], [
            'image.required' => 'اختر صورة.',
            'image.mimes' => 'الصورة لازم تكون JPG أو PNG أو WebP.',
            'image.max' => 'حجم الصورة كبير؛ الحد ' . self::MAX_IMAGE_KB . ' كيلوبايت.',
            'image.dimensions' => 'أبعاد الصورة كبيرة.',
        ])['image'];

        DB::transaction(function () use ($request, $catalogProduct, $file) {
            CatalogImage::query()->updateOrCreate(
                ['catalog_product_id' => $catalogProduct->id],
                ['mime' => $file->getMimeType(), 'data' => base64_encode($file->get()), 'uploaded_by' => $request->user()->id],
            );
            $catalogProduct->update(['image_updated_at' => now()]);
            $this->touchProducts($catalogProduct);
        });

        $this->audit->record('platform.catalog_image_set', $catalogProduct, ['bytes' => $file->getSize()]);

        return response()->json(['message' => 'تم حفظ الصورة، وبتظهر بالتطبيق عند كل المتاجر.', 'data' => $this->summary($catalogProduct->refresh())]);
    }

    /** DELETE /admin/catalog-products/{catalogProduct}/image */
    public function destroyImage(CatalogProduct $catalogProduct)
    {
        DB::transaction(function () use ($catalogProduct) {
            CatalogImage::query()->whereKey($catalogProduct->id)->delete();
            $catalogProduct->update(['image_updated_at' => null]);
            $this->touchProducts($catalogProduct);
        });

        $this->audit->record('platform.catalog_image_removed', $catalogProduct);

        return response()->json(['message' => 'تم حذف الصورة.', 'data' => $this->summary($catalogProduct->refresh())]);
    }

    private function touchProducts(CatalogProduct $item): void
    {
        // Flavours without a photo of their own show the group's, so their shops refresh too.
        Product::query()
            ->where(fn($q) => $q->where('catalog_product_id', $item->id)
                ->orWhereIn('catalog_product_id', CatalogProduct::query()->select('id')->where('flavour_of_id', $item->id)))
            ->update(['updated_at' => now()]);
    }

    private function summary(CatalogProduct $item): array
    {
        return ['id' => $item->id, 'barcode' => $item->barcode, 'name' => $item->name, 'unit' => $item->unit, 'image_url' => $item->imageUrl()];
    }
}
