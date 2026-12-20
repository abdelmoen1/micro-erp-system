<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ProductResource;
use App\Models\Product;
use App\Services\ClothingService;
use App\Services\ProductVariantService;
use App\Support\Money;
use App\Support\Quantity;
use Illuminate\Http\Request;

/**
 * 2.0 clothing shops (2026-12-19): the whole model at once, the shop's own barcodes for labels,
 * the end-of-season sale (تصفية) and the clothing stock report. Changing prices and reading cost
 * figures is for owners and managers, like the stock value.
 */
class ClothingController extends Controller
{
    public function __construct(private ClothingService $clothing, private ProductVariantService $variants)
    {
    }

    /** POST /products/{product}/variants/barcodes: every size and colour without a barcode gets the shop's own. */
    public function barcodes(Request $request, Product $product)
    {
        $this->authorize('update', $product);

        return response()->json([
            'message' => 'كل المقاسات صار إلها باركود.',
            'data' => ProductResource::collection($this->variants->ensureBarcodes($request->user(), $product)),
        ]);
    }

    /** PATCH /products/{product}/model: name, prices, section or season of every size and colour. */
    public function updateModel(Request $request, Product $product)
    {
        $this->authorize('update', $product);
        $data = $request->validate([
            'name' => ['sometimes', 'required', 'string', 'max:200'],
            'selling_price' => ['sometimes', 'required', ...Money::inputRules()],
            'cost_price' => ['sometimes', 'nullable', 'numeric', 'decimal:0,2', 'min:0', 'max:' . Money::MAX],
            'minimum_stock' => ['sometimes', ...Quantity::inputRules(Quantity::UNIT_PIECE)],
            'category' => ['sometimes', 'nullable', 'string', 'max:40'],
            'season' => ['sometimes', 'nullable', 'string', 'max:20'],
        ], [
            'name.required' => 'اكتب اسم الموديل.',
            'selling_price.required' => 'اكتب سعر البيع.',
            'category.max' => 'اسم القسم 40 حرفًا كحد أقصى.',
            'season.max' => 'الموسم 20 حرفًا كحد أقصى.',
        ]);

        return response()->json([
            'message' => 'تم تعديل الموديل بكل مقاساته.',
            'data' => ProductResource::collection($this->clothing->updateModel($request->user(), $product, $data)),
        ]);
    }

    /** POST /clothing/markdown {percent, group_id | product_ids | category | season} */
    public function markdown(Request $request)
    {
        $this->authorize('adjustStock', Product::class);
        $data = $this->scopeInput($request, withPercent: true);

        $changed = $this->clothing->markdown($request->user(), (int) $data['percent'], $this->ids($request, $data), $data['category'] ?? null, $data['season'] ?? null);
        $count = $changed->count();

        return response()->json(['message' => "تم الخصم على {$count} صنف.", 'data' => ['changed' => $count, 'products' => ProductResource::collection($changed)->resolve($request)]]);
    }

    /** POST /clothing/markdown/end {group_id | product_ids | category | season} */
    public function endMarkdown(Request $request)
    {
        $this->authorize('adjustStock', Product::class);
        $data = $this->scopeInput($request, withPercent: false);

        $changed = $this->clothing->endMarkdown($request->user(), $this->ids($request, $data), $data['category'] ?? null, $data['season'] ?? null);
        $count = $changed->count();

        return response()->json(['message' => "رجع السعر الأصلي لـ {$count} صنف.", 'data' => ['changed' => $count, 'products' => ProductResource::collection($changed)->resolve($request)]]);
    }

    /** GET /clothing/labels: the store's sections and seasons, most used first. */
    public function labels(Request $request)
    {
        return response()->json(['data' => $this->clothing->labels($request->user()->store_id)]);
    }

    /** GET /clothing/report?slow_days=60 */
    public function report(Request $request)
    {
        $this->authorize('adjustStock', Product::class);
        $data = $request->validate(['slow_days' => ['nullable', 'integer', 'min:7', 'max:365']]);

        return response()->json(['data' => $this->clothing->report($request->user()->store_id, (int) ($data['slow_days'] ?? 60))]);
    }

    private function scopeInput(Request $request, bool $withPercent): array
    {
        return $request->validate([
            ...($withPercent ? ['percent' => ['required', 'integer', 'min:1', 'max:90']] : []),
            'group_id' => ['nullable', 'integer'],
            'product_ids' => ['nullable', 'array', 'max:500'],
            'product_ids.*' => ['integer'],
            'category' => ['nullable', 'string', 'max:40'],
            'season' => ['nullable', 'string', 'max:20'],
        ], [
            'percent.required' => 'اكتب نسبة الخصم.',
            'percent.min' => 'الخصم بين 1% و 90%.',
            'percent.max' => 'الخصم بين 1% و 90%.',
        ]);
    }

    /** @return list<int> the model's rows for group_id, else the ids sent (only this store's). */
    private function ids(Request $request, array $data): array
    {
        if (isset($data['group_id'])) {
            $root = Product::query()->forStore($request->user()->store_id)->findOrFail($data['group_id']);

            return $this->variants->group($root)->pluck('id')->all();
        }

        return array_values(array_map('intval', $data['product_ids'] ?? []));
    }
}
