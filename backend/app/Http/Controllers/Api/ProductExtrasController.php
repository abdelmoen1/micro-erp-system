<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ProductResource;
use App\Models\Product;
use App\Models\ProductBatch;
use App\Services\ExpiryService;
use App\Services\ProductVariantService;
use App\Support\Quantity;
use Illuminate\Http\Request;

/**
 * 2.0 product extras: a clothing model's sizes and colours, and the expiry dates of the goods on
 * the shelf (pharmacies, perfume shops). Reading is open to every role; adding and removing follow
 * the product's own edit rights (owner or manager).
 */
class ProductExtrasController extends Controller
{
    public function __construct(private ProductVariantService $variants, private ExpiryService $expiry)
    {
    }

    /** GET /products/{product}/variants: every size and colour of the product's model. */
    public function variants(Product $product)
    {
        return ProductResource::collection($this->variants->group($product));
    }

    /** POST /products/{product}/variants {sizes: [...], colors: [...]} */
    public function addVariants(Request $request, Product $product)
    {
        $this->authorize('update', $product);
        $data = $request->validate([
            'sizes' => ['nullable', 'array', 'max:30'],
            'sizes.*' => ['string', 'max:16'],
            'colors' => ['nullable', 'array', 'max:30'],
            'colors.*' => ['string', 'max:32'],
        ], [
            'sizes.*.max' => 'المقاس 16 حرفًا كحد أقصى.',
            'colors.*.max' => 'اللون 32 حرفًا كحد أقصى.',
        ]);

        $group = $this->variants->add($request->user(), $product, $data['sizes'] ?? [], $data['colors'] ?? []);

        return response()->json([
            'message' => 'تم تجهيز المقاسات والألوان.',
            'data' => ProductResource::collection($group),
        ], 201);
    }

    /** GET /products/{product}/batches: what arrived with which expiry date, and what is left. */
    public function batches(Product $product)
    {
        return response()->json(['data' => array_map(
            fn(array $row) => $this->batchRow($product, $row),
            $this->expiry->batchesOf($product),
        )]);
    }

    /** POST /products/{product}/batches {expiry_date, quantity} */
    public function addBatch(Request $request, Product $product)
    {
        $this->authorize('update', $product);
        $data = $request->validate([
            'expiry_date' => ['required', 'date_format:Y-m-d', 'after:2000-01-01', 'before:2100-01-01'],
            'quantity' => ['required', ...Quantity::inputRules($product->unit)],
        ], [
            'expiry_date.required' => 'اختر تاريخ الانتهاء.',
            'expiry_date.date_format' => 'تاريخ الانتهاء غير صحيح.',
            'quantity.required' => 'اكتب الكمية.',
        ]);

        $this->expiry->add($request->user(), $product, $data['expiry_date'], (string) $data['quantity']);

        return response()->json([
            'message' => 'تم حفظ تاريخ الانتهاء.',
            'data' => array_map(fn(array $row) => $this->batchRow($product, $row), $this->expiry->batchesOf($product->refresh())),
        ], 201);
    }

    /** DELETE /products/{product}/batches/{batch} */
    public function removeBatch(Request $request, Product $product, int $batch)
    {
        $this->authorize('update', $product);
        $row = ProductBatch::query()->forStore($product->store_id)->where('product_id', $product->id)->findOrFail($batch);
        $this->expiry->remove($request->user(), $product, $row);

        return response()->json(['message' => 'تم حذف تاريخ الانتهاء.']);
    }

    /** GET /products/expiring?days=60: goods on the shelf that expire soon (or already did). */
    public function expiring(Request $request)
    {
        $days = (int) ($request->validate(['days' => ['nullable', 'integer', 'min:0', 'max:730']])['days'] ?? 60);

        return response()->json(['data' => array_map(fn(array $row) => [
            'product' => new ProductResource($row['product']),
            ...$this->batchRow($row['product'], $row),
        ], $this->expiry->expiring($request->user()->store_id, $days))]);
    }

    private function batchRow(Product $product, array $row): array
    {
        return [
            'id' => $row['batch']->id,
            'expiry_date' => $row['batch']->expiry_date->toDateString(),
            'quantity' => Quantity::format($row['batch']->quantity, $product->unit),
            'remaining' => Quantity::format($row['remaining'], $product->unit),
            'days_left' => $row['days_left'],
            'expired' => $row['days_left'] < 0,
        ];
    }
}
