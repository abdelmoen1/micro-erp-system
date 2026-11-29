<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ProductResource;
use App\Http\Resources\StockCountResource;
use App\Models\Product;
use App\Models\StockCount;
use App\Models\StockCountLine;
use App\Services\StockCountService;
use App\Support\Barcode;
use App\Support\BusinessClock;
use App\Support\Quantity;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

/**
 * Full shop count (owner / manager, like every stock correction): start, count product by
 * product while the shop keeps selling, then close and book the shortage. See StockCountService.
 */
class StockCountController extends Controller
{
    /** Below this many days without a sale, Home does not suggest the way back. */
    public const IDLE_DAYS = 7;

    public function __construct(private readonly StockCountService $counts) {}

    /** The open count (with its progress) and how long the store has gone without a sale. */
    public function current(Request $request)
    {
        $this->authorize('adjustStock', Product::class);
        $store = $request->user()->store;
        $count = $this->counts->current($store->id);
        $lastSale = $this->counts->lastSaleAt($store->id);
        $clock = BusinessClock::forStore($store);
        $idleDays = $lastSale === null
            ? null
            : (int) $lastSale->setTimezone($clock->timezone())->startOfDay()->diffInDays($clock->now()->startOfDay());

        return response()->json(($count ? $this->payload($count, withLines: false) : ['stock_count' => null, 'summary' => null]) + [
            'last_sale_at' => $lastSale?->toIso8601String(),
            'idle_days' => $idleDays,
            'suggest_catch_up' => $count === null && $idleDays !== null && $idleDays >= self::IDLE_DAYS,
        ]);
    }

    public function index(Request $request)
    {
        $this->authorize('adjustStock', Product::class);

        return StockCountResource::collection(
            StockCount::query()->forStore($request->user()->store_id)->latest('id')->limit(20)->get()
        );
    }

    public function store(Request $request)
    {
        $this->authorize('adjustStock', Product::class);
        $data = $request->validate(['kind' => ['nullable', Rule::in(StockCount::KINDS)]]);

        $count = $this->counts->start($request->user(), $data['kind'] ?? StockCount::KIND_CATCH_UP);

        return response()->json($this->payload($count) + ['message' => 'بدأ الجرد.'], 201);
    }

    public function show(StockCount $stockCount)
    {
        $this->authorize('adjustStock', Product::class);

        return response()->json($this->payload($stockCount));
    }

    /** The returning store's checklist: `goods_done`, `debts_done`. */
    public function update(Request $request, StockCount $stockCount)
    {
        $this->authorize('adjustStock', Product::class);
        $data = $request->validate([
            'goods_done' => ['sometimes', 'boolean'],
            'debts_done' => ['sometimes', 'boolean'],
        ]);

        $count = $this->counts->check($request->user(), $stockCount, $data);

        return response()->json($this->payload($count, withLines: false));
    }

    /**
     * The store's products for counting, each with its line in this count: `status=pending` (not
     * counted yet), `counted`, or `diff` (counted and the stock changed); `search` by name or code.
     */
    public function products(Request $request, StockCount $stockCount)
    {
        $this->authorize('adjustStock', Product::class);
        $filters = $request->validate([
            'status' => ['nullable', Rule::in(['pending', 'counted', 'diff'])],
            'search' => ['nullable', 'string', 'max:255'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:50'],
        ]);
        $counted = StockCountLine::query()->select('product_id')->where('stock_count_id', $stockCount->id);

        $products = Product::query()
            ->forStore($stockCount->store_id)
            ->where(fn($q) => $q->where('status', Product::STATUS_ACTIVE)->orWhereIn('id', clone $counted))
            ->when($filters['search'] ?? null, function ($query, string $search) {
                $query->where(fn($q) => $q->where('name', 'like', '%' . $search . '%')
                    ->orWhere('barcode', Barcode::normalize($search) ?? $search));
            })
            ->when(($filters['status'] ?? null) === 'pending', fn($q) => $q->whereNotIn('id', clone $counted))
            ->when(($filters['status'] ?? null) === 'counted', fn($q) => $q->whereIn('id', clone $counted))
            ->when(($filters['status'] ?? null) === 'diff', fn($q) => $q->whereIn('id', (clone $counted)->where('difference', '<>', 0)))
            ->orderBy('name')
            ->paginate($filters['per_page'] ?? 30);

        $lines = StockCountLine::query()
            ->where('stock_count_id', $stockCount->id)
            ->whereIn('product_id', $products->getCollection()->pluck('id'))
            ->get()
            ->keyBy('product_id');

        return response()->json([
            'data' => $products->getCollection()->map(function (Product $product) use ($lines) {
                $line = $lines->get($product->id)?->setRelation('product', $product);

                return [
                    'product' => new ProductResource($product),
                    'line' => $line ? StockCountResource::line($line) : null,
                ];
            })->values(),
            'meta' => [
                'current_page' => $products->currentPage(),
                'last_page' => $products->lastPage(),
                'total' => $products->total(),
            ],
        ]);
    }

    /** What is on the shelf: `counted` in the product's unit (pieces whole, kg up to 3 decimals). */
    public function count(Request $request, StockCount $stockCount)
    {
        $this->authorize('adjustStock', Product::class);
        $data = $request->validate([
            'product_id' => ['required', 'integer', Rule::exists('products', 'id')->where('store_id', $request->user()->store_id)],
            'counted' => ['required', 'numeric', 'min:0', 'max:9999999'],
        ], [
            'product_id.required' => 'يرجى تحديد المنتج.',
            'product_id.exists' => 'المنتج المحدد غير موجود.',
            'counted.required' => 'اكتب الكمية الموجودة على الرف.',
            'counted.numeric' => 'الكمية يجب أن تكون رقمًا.',
            'counted.min' => 'الكمية لا تكون أقل من صفر.',
        ]);
        $unit = Product::query()->whereKey($data['product_id'])->value('unit');
        if (!Quantity::fitsUnit((string) $data['counted'], $unit)) {
            throw ValidationException::withMessages(['counted' => [
                $unit === Quantity::UNIT_PIECE ? 'هذا المنتج بالقطعة؛ اكتب عددًا صحيحًا.' : 'الوزن يقبل ثلاث خانات عشرية كحد أقصى.',
            ]]);
        }

        [$line, $product] = $this->counts->record($request->user(), $stockCount, (int) $data['product_id'], (string) $data['counted']);

        return response()->json([
            'line' => StockCountResource::line($line),
            'product' => new ProductResource($product),
            'summary' => $this->counts->summary($stockCount),
        ], 201);
    }

    /**
     * Ends the count. `settlement=sales`: the shortages become one paid cash sale on `sales_date`
     * (default: the day before the count began), except `loss_product_ids`; `loss`: none is sold.
     */
    public function close(Request $request, StockCount $stockCount)
    {
        $this->authorize('adjustStock', Product::class);
        $today = BusinessClock::forStore($request->user()->store)->now()->toDateString();
        $data = $request->validate([
            'settlement' => ['required', Rule::in(StockCount::SETTLEMENTS)],
            'loss_product_ids' => ['nullable', 'array'],
            'loss_product_ids.*' => ['integer'],
            'sales_date' => ['nullable', 'date_format:Y-m-d', "before_or_equal:{$today}"],
        ], [
            'settlement.required' => 'اختر كيف يُسجَّل النقص.',
            'settlement.in' => 'اختر كيف يُسجَّل النقص.',
            'sales_date.before_or_equal' => 'تاريخ المبيعات لا يكون في المستقبل.',
            'sales_date.date_format' => 'صيغة التاريخ يجب أن تكون YYYY-MM-DD.',
        ]);

        $count = $this->counts->close(
            $request->user(),
            $stockCount,
            $data['settlement'],
            $data['loss_product_ids'] ?? [],
            $data['sales_date'] ?? null,
        );

        return response()->json($this->payload($count) + ['message' => 'انتهى الجرد.']);
    }

    /** The count, its totals and (unless asked not to) the products whose stock changed. */
    private function payload(StockCount $count, bool $withLines = true): array
    {
        return [
            'stock_count' => new StockCountResource($count),
            'summary' => $this->counts->summary($count),
        ] + ($withLines ? [
            'differences' => $this->counts->differenceLines($count)->map(fn($line) => StockCountResource::line($line))->values(),
        ] : []);
    }
}
