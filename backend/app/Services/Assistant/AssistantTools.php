<?php

namespace App\Services\Assistant;

use App\Models\Customer;
use App\Models\Debt;
use App\Models\Product;
use App\Models\Supplier;
use App\Models\User;
use App\Services\DashboardService;
use App\Services\ExpiryService;
use App\Support\Money;
use App\Support\Quantity;
use Illuminate\Support\Str;

/**
 * What the assistant can do in the shop. Questions (find_*, list_*, sales_summary) are answered
 * here from the store's own data. Changes (propose_*) are never made here: they come back to the
 * phone as a card with what will happen, and run through the app's own screens and the usual API
 * only when the shopkeeper confirms. Every id the model sends is checked against the user's store
 * and every change against the user's role, so the model cannot reach another shop or do more than
 * the user may.
 */
class AssistantTools
{
    /** Actions proposed during the current turn, in order. */
    private array $actions = [];

    public function __construct(
        private readonly User $user,
        private readonly DashboardService $dashboard,
        private readonly ExpiryService $expiry,
    ) {}

    /** @return list<array> the actions proposed since the last call */
    public function takeActions(): array
    {
        $actions = $this->actions;
        $this->actions = [];

        return $actions;
    }

    /** Gemini function declarations (OpenAPI schema subset). */
    public function declarations(): array
    {
        $store = $this->user->store;
        $id = fn(string $what) => ['type' => 'integer', 'description' => "رقم $what كما رجع من البحث"];
        $str = fn(string $d) => ['type' => 'string', 'description' => $d];
        $num = fn(string $d) => ['type' => 'number', 'description' => $d];

        $tools = [
            $this->fn('find_products', 'ابحث عن أصناف المحل بالاسم أو جزء منه أو الباركود' . ($store?->tracksExpiry() ? ' أو المادة الفعالة' : '') . '. استعمله قبل أي عملية على صنف لتعرف رقمه وسعره ومخزونه.', [
                'query' => $str('كلمة البحث، مثل: بيبسي، سكر، 7290001234567'),
            ], ['query']),
            $this->fn('list_low_stock', 'الأصناف التي وصلت حد التنبيه أو خلصت (الناقص في المحل).', []),
            $this->fn('sales_summary', 'ملخص المبيعات والتحصيل والديون والمرتجعات لفترة.', [
                'period' => ['type' => 'string', 'enum' => ['today', 'this_week', 'this_month', 'this_year'], 'description' => 'الفترة'],
            ], ['period']),
            $this->fn('find_customers', 'ابحث عن زبون بالاسم أو رقم الجوال، مع المبلغ الذي عليه.', [
                'query' => $str('اسم الزبون أو جزء منه أو رقمه'),
            ], ['query']),
            $this->fn('list_debtors', 'الزبائن الذين عليهم ديون، الأكبر أولًا.', []),
            $this->fn('find_suppliers', 'ابحث عن مورد بالاسم، مع المبلغ المستحق له.', [
                'query' => $str('اسم المورد أو جزء منه، أو اتركه فارغًا لكل الموردين'),
            ]),
            $this->fn('propose_sale', 'جهّز فاتورة بيع: الأصناف تدخل سلة البيع ويكمل البائع الدفع على شاشة الدفع. لا يتم البيع إلا بعد تأكيده.', [
                'items' => ['type' => 'array', 'description' => 'الأصناف والكميات', 'items' => [
                    'type' => 'object',
                    'properties' => [
                        'product_id' => $id('الصنف'),
                        'quantity' => $num('الكمية (قطع، أو كيلو للموزون)'),
                    ],
                    'required' => ['product_id', 'quantity'],
                ]],
                'customer_id' => $id('الزبون إذا كان البيع على حسابه (اختياري)'),
            ], ['items']),
            $this->fn('propose_product_update', 'عدّل بيانات صنف موجود (الاسم، سعر البيع، سعر التكلفة، حد التنبيه، الباركود' . ($store?->tracksExpiry() ? '، المادة الفعالة' : '') . '). أرسل فقط ما سيتغير.', [
                'product_id' => $id('الصنف'),
                'name' => $str('الاسم الجديد'),
                'selling_price' => $num('سعر البيع الجديد بالشيكل'),
                'cost_price' => $num('سعر التكلفة الجديد بالشيكل'),
                'minimum_stock' => $num('حد التنبيه الجديد'),
                'barcode' => $str('الباركود الجديد'),
                'generic_name' => $str('المادة الفعالة (للأدوية)'),
            ], ['product_id']),
            $this->fn('propose_stock_set', 'صحّح مخزون صنف إلى الكمية الموجودة فعلًا على الرف (جرد صنف).', [
                'product_id' => $id('الصنف'),
                'new_stock' => $num('الكمية الموجودة فعلًا'),
                'reason' => $str('السبب، مثل: جرد، تالف، هدية'),
            ], ['product_id', 'new_stock']),
            $this->fn('propose_new_product', 'أضف صنفًا جديدًا غير موجود في المحل. ابحث أولًا لتتأكد أنه غير موجود.', [
                'name' => $str('اسم الصنف'),
                'selling_price' => $num('سعر البيع بالشيكل'),
                'cost_price' => $num('سعر التكلفة بالشيكل (اختياري)'),
                'stock' => $num('الكمية الموجودة الآن (اختياري، صفر إذا لم تذكر)'),
                'unit' => ['type' => 'string', 'enum' => ['piece', 'kg'], 'description' => 'قطعة أو كيلو'],
                'barcode' => $str('الباركود (اختياري)'),
                'generic_name' => $str('المادة الفعالة (للأدوية، اختياري)'),
            ], ['name', 'selling_price']),
            $this->fn('propose_goods_receipt', 'سجّل بضاعة وصلت من مورد (فاتورة شراء): تفتح شاشة «تسجيل بضاعة» معبأة ليراجعها البائع ويحفظها. للأصناف الموجودة أرسل product_id، وللجديدة name وselling_price. للزيادة البسيطة في المخزون بدون مورد استعمل propose_stock_set.', [
                'supplier_name' => $str('اسم المورد كما قاله البائع (اختياري؛ ابحث بـ find_suppliers لتطابق اسمًا موجودًا)'),
                'items' => ['type' => 'array', 'description' => 'الأصناف التي وصلت', 'items' => [
                    'type' => 'object',
                    'properties' => [
                        'product_id' => $id('الصنف الموجود'),
                        'name' => $str('اسم الصنف الجديد (فقط إذا لم يكن موجودًا)'),
                        'selling_price' => $num('سعر بيع القطعة أو الكيلو (مطلوب للصنف الجديد)'),
                        'cartons' => $num('عدد الكراتين'),
                        'pack_size' => $num('عدد القطع في الكرتونة'),
                        'pieces' => $num('قطع مفردة زيادة على الكراتين، أو العدد كله إذا وصل بالحبة'),
                        'kilos' => $num('الكمية بالكيلو للصنف الموزون'),
                        'buy_price' => $num('سعر الشراء: للكرتونة، أو للكيلو للموزون، أو للحبة إذا وصل بالحبة'),
                    ],
                ]],
            ], ['items']),
            $this->fn('propose_new_customer', 'أضف زبونًا جديدًا.', [
                'name' => $str('اسم الزبون'),
                'phone' => $str('رقم الجوال، 10 أرقام يبدأ بـ 05'),
            ], ['name', 'phone']),
            $this->fn('propose_debt', 'سجّل دينًا قديمًا على زبون (مبلغ عليه من قبل، بدون بيع).', [
                'customer_id' => $id('الزبون'),
                'amount' => $num('المبلغ بالشيكل'),
                'note' => $str('ملاحظة (اختياري)'),
            ], ['customer_id', 'amount']),
            $this->fn('propose_payment', 'سجّل دفعة من زبون على ديونه. يختار البائع الحساب الذي استلم عليه ويؤكد.', [
                'customer_id' => $id('الزبون'),
                'amount' => $num('المبلغ المدفوع بالشيكل'),
            ], ['customer_id', 'amount']),
        ];

        if ($store?->tracksExpiry()) {
            $tools[] = $this->fn('list_expiring', 'الأصناف التي على الرف وتنتهي صلاحيتها قريبًا أو انتهت.', [
                'days' => ['type' => 'integer', 'description' => 'خلال كم يوم (افتراضي 60)'],
            ]);
            $tools[] = $this->fn('propose_expiry_batch', 'سجّل تاريخ انتهاء لكمية من صنف.', [
                'product_id' => $id('الصنف'),
                'expiry_date' => $str('تاريخ الانتهاء بصيغة YYYY-MM-DD'),
                'quantity' => $num('الكمية التي تنتهي في هذا التاريخ'),
            ], ['product_id', 'expiry_date', 'quantity']);
        }

        if ($store?->sellsVariants()) {
            $tools[] = $this->fn('propose_variants', 'أضف مقاسات و/أو ألوانًا لموديل ملابس موجود؛ كل مقاس ولون يصير صنفًا له مخزونه.', [
                'product_id' => $id('الموديل'),
                'sizes' => ['type' => 'array', 'items' => ['type' => 'string'], 'description' => 'المقاسات مثل S, M, L أو 38, 40'],
                'colors' => ['type' => 'array', 'items' => ['type' => 'string'], 'description' => 'الألوان مثل أسود، أبيض'],
            ], ['product_id']);
        }

        return $tools;
    }

    /** Runs one function call; the result is what the model reads back. */
    public function call(string $name, array $args): array
    {
        try {
            return match ($name) {
                'find_products' => $this->findProducts((string) ($args['query'] ?? '')),
                'list_low_stock' => $this->lowStock(),
                'sales_summary' => $this->salesSummary((string) ($args['period'] ?? 'today')),
                'find_customers' => $this->findCustomers((string) ($args['query'] ?? '')),
                'list_debtors' => $this->debtors(),
                'find_suppliers' => $this->findSuppliers((string) ($args['query'] ?? '')),
                'list_expiring' => $this->expiring((int) ($args['days'] ?? 60)),
                'propose_sale' => $this->proposeSale($args),
                'propose_product_update' => $this->proposeProductUpdate($args),
                'propose_stock_set' => $this->proposeStockSet($args),
                'propose_new_product' => $this->proposeNewProduct($args),
                'propose_goods_receipt' => $this->proposeGoodsReceipt($args),
                'propose_new_customer' => $this->proposeNewCustomer($args),
                'propose_debt' => $this->proposeDebt($args),
                'propose_payment' => $this->proposePayment($args),
                'propose_expiry_batch' => $this->proposeExpiryBatch($args),
                'propose_variants' => $this->proposeVariants($args),
                default => ['error' => 'أداة غير معروفة'],
            };
        } catch (AssistantRefusal $refusal) {
            return ['error' => $refusal->getMessage()];
        }
    }

    // ---- questions ----

    private function findProducts(string $query): array
    {
        $query = trim($query);
        if ($query === '') {
            return ['error' => 'اكتب كلمة البحث'];
        }

        $products = Product::query()->forStore($this->user->store_id)->active()->search($query)
            ->orderBy('name')->limit(12)->get();

        return ['products' => $products->map(fn(Product $p) => $this->productRow($p))->values()->all()];
    }

    private function lowStock(): array
    {
        $products = Product::query()->forStore($this->user->store_id)->active()
            ->whereColumn('current_stock', '<=', 'minimum_stock')
            ->orderBy('current_stock')->limit(25)->get();

        return ['count' => $products->count(), 'products' => $products->map(fn(Product $p) => $this->productRow($p))->values()->all()];
    }

    private function salesSummary(string $period): array
    {
        $period = in_array($period, ['today', 'this_week', 'this_month', 'this_year'], true) ? $period : 'today';
        $withCosts = $this->user->can('adjustStock', Product::class);
        $data = $this->dashboard->dashboard($this->user->store, $period, $withCosts);

        return array_filter([
            'period' => $period,
            'summary' => $data['summary'],
            'returns_total' => $data['returns']['total'] ?? null,
            'money_collected' => $data['collections'] ?? null,
            'profit' => $data['profit'] ?? null,
            'purchases' => $data['purchases'] ?? null,
        ], fn($v) => $v !== null);
    }

    private function findCustomers(string $query): array
    {
        $query = trim($query);
        $customers = Customer::query()
            ->where('store_id', $this->user->store_id)
            ->where('status', Customer::STATUS_ACTIVE)
            ->withSum('ledgerDebts as balance', 'remaining_amount')
            ->when($query !== '', fn($q) => $q->where(fn($w) => $w->where('name', 'like', '%' . $query . '%')
                ->orWhere('phone', 'like', '%' . preg_replace('/\s+/', '', $query) . '%')))
            ->orderBy('name')->limit(10)->get();

        return ['customers' => $customers->map(fn(Customer $c) => [
            'id' => $c->id,
            'name' => $c->name,
            'phone' => $c->phone,
            'owes' => Money::of($c->balance ?? 0),
        ])->values()->all()];
    }

    private function debtors(): array
    {
        $customers = Customer::query()
            ->where('store_id', $this->user->store_id)
            ->withSum('ledgerDebts as balance', 'remaining_amount')
            ->whereHas('ledgerDebts', fn($q) => $q->where('remaining_amount', '>', 0))
            ->orderByDesc('balance')->limit(20)->get();

        $total = Debt::query()->where('store_id', $this->user->store_id)
            ->where('status', '<>', Debt::STATUS_CANCELLED)->sum('remaining_amount');

        return [
            'total_owed' => Money::of($total),
            'customers' => $customers->map(fn(Customer $c) => [
                'id' => $c->id, 'name' => $c->name, 'phone' => $c->phone, 'owes' => Money::of($c->balance ?? 0),
            ])->values()->all(),
        ];
    }

    private function findSuppliers(string $query): array
    {
        if (!$this->user->can('adjustStock', Product::class)) {
            return ['error' => 'الموردون للمالك والمدير فقط'];
        }
        $query = trim($query);
        $suppliers = Supplier::query()->forStore($this->user->store_id)->withBalance()
            ->when($query !== '', fn($q) => $q->where('name', 'like', '%' . $query . '%'))
            ->orderBy('name')->limit(15)->get();

        return ['suppliers' => $suppliers->map(fn(Supplier $s) => [
            'id' => $s->id, 'name' => $s->name, 'we_owe_them' => $s->balance(),
        ])->values()->all()];
    }

    private function expiring(int $days): array
    {
        $rows = $this->expiry->expiring($this->user->store_id, max(0, min($days, 730)));

        return ['items' => array_map(fn(array $r) => [
            'product_id' => $r['product']->id,
            'name' => $r['product']->name,
            'expiry_date' => $r['batch']->expiry_date->toDateString(),
            'days_left' => $r['days_left'],
            'quantity_left' => Quantity::format($r['remaining'], $r['product']->unit),
        ], array_slice($rows, 0, 30))];
    }

    // ---- changes: proposed, confirmed on the phone ----

    private function proposeSale(array $args): array
    {
        $lines = [];
        $items = [];
        $total = '0.00';
        foreach (array_slice((array) ($args['items'] ?? []), 0, 40) as $item) {
            $product = $this->product((int) ($item['product_id'] ?? 0));
            $quantity = $this->quantity($item['quantity'] ?? null, $product->unit);
            $lineTotal = Money::times($product->selling_price, $quantity);
            $total = Money::add($total, $lineTotal);
            $items[] = ['product_id' => $product->id, 'quantity' => Quantity::format($quantity, $product->unit)];
            $lines[] = $product->name . ' × ' . Quantity::format($quantity, $product->unit) . ' = ' . $lineTotal . ' ₪';
        }
        if ($items === []) {
            throw new AssistantRefusal('لا توجد أصناف للبيع');
        }

        $customer = isset($args['customer_id']) && (int) $args['customer_id'] > 0 ? $this->customer((int) $args['customer_id']) : null;
        if ($customer) {
            $lines[] = 'الزبون: ' . $customer->name;
        }
        $lines[] = 'المجموع: ' . $total . ' ₪';

        return $this->propose('sale', 'فاتورة بيع', $lines, [
            'items' => $items,
            'customer_id' => $customer?->id,
            'customer_name' => $customer?->name,
            'total' => $total,
        ]);
    }

    private function proposeProductUpdate(array $args): array
    {
        $product = $this->product((int) ($args['product_id'] ?? 0));
        $this->authorize('update', $product);

        $changes = [];
        $lines = [$product->name];
        if (!blank($args['name'] ?? null) && trim((string) $args['name']) !== $product->name) {
            $changes['name'] = mb_substr(trim((string) $args['name']), 0, 255);
            $lines[] = 'الاسم: ' . $product->name . ' ← ' . $changes['name'];
        }
        foreach (['selling_price' => 'سعر البيع', 'cost_price' => 'سعر التكلفة'] as $field => $label) {
            if (isset($args[$field]) && is_numeric($args[$field])) {
                $value = $this->money($args[$field], $field === 'selling_price');
                $changes[$field] = $value;
                $lines[] = $label . ': ' . ($product->{$field} === null ? '—' : Money::of($product->{$field})) . ' ← ' . $value . ' ₪';
            }
        }
        if (isset($args['minimum_stock']) && is_numeric($args['minimum_stock'])) {
            $value = $this->quantity($args['minimum_stock'], $product->unit, allowZero: true);
            $changes['minimum_stock'] = Quantity::format($value, $product->unit);
            $lines[] = 'حد التنبيه: ' . Quantity::format($product->minimum_stock, $product->unit) . ' ← ' . $changes['minimum_stock'];
        }
        if (!blank($args['barcode'] ?? null)) {
            $changes['barcode'] = mb_substr(preg_replace('/\s+/', '', (string) $args['barcode']), 0, 64);
            $lines[] = 'الباركود: ' . ($product->barcode ?? '—') . ' ← ' . $changes['barcode'];
        }
        if (!blank($args['generic_name'] ?? null)) {
            $changes['generic_name'] = mb_substr(trim((string) $args['generic_name']), 0, 255);
            $lines[] = 'المادة الفعالة: ' . $changes['generic_name'];
        }
        if ($changes === []) {
            throw new AssistantRefusal('لم يُذكر أي تغيير');
        }

        return $this->propose('update_product', 'تعديل صنف', $lines, ['product_id' => $product->id, 'changes' => $changes]);
    }

    private function proposeStockSet(array $args): array
    {
        $product = $this->product((int) ($args['product_id'] ?? 0));
        $this->authorize('adjustStock', Product::class);
        $target = $this->quantity($args['new_stock'] ?? null, $product->unit, allowZero: true);
        $change = Quantity::sub($target, $product->current_stock);
        if (Quantity::isZero($change)) {
            throw new AssistantRefusal('المخزون أصلًا ' . Quantity::format($target, $product->unit));
        }
        $reason = mb_substr(trim((string) ($args['reason'] ?? '')), 0, 200) ?: 'تصحيح من المساعد';

        return $this->propose('adjust_stock', 'تصحيح مخزون', [
            $product->name,
            'المخزون: ' . Quantity::format($product->current_stock, $product->unit) . ' ← ' . Quantity::format($target, $product->unit),
            'السبب: ' . $reason,
        ], [
            'product_id' => $product->id,
            'quantity' => Quantity::format($change, $product->unit),
            'new_stock' => Quantity::format($target, $product->unit),
            'reason' => $reason,
        ]);
    }

    private function proposeNewProduct(array $args): array
    {
        $this->authorize('create', Product::class);
        $name = mb_substr(trim((string) ($args['name'] ?? '')), 0, 255);
        if ($name === '') {
            throw new AssistantRefusal('اسم الصنف مطلوب');
        }
        $unit = ($args['unit'] ?? 'piece') === 'kg' ? Quantity::UNIT_KG : Quantity::UNIT_PIECE;
        $price = $this->money($args['selling_price'] ?? null, true);
        $cost = isset($args['cost_price']) && is_numeric($args['cost_price']) ? $this->money($args['cost_price'], false) : null;
        $stock = isset($args['stock']) && is_numeric($args['stock']) ? $this->quantity($args['stock'], $unit, allowZero: true) : Quantity::of(0);
        $barcode = blank($args['barcode'] ?? null) ? null : mb_substr(preg_replace('/\s+/', '', (string) $args['barcode']), 0, 64);
        $generic = blank($args['generic_name'] ?? null) ? null : mb_substr(trim((string) $args['generic_name']), 0, 255);

        $lines = [$name, 'سعر البيع: ' . $price . ' ₪' . ($unit === Quantity::UNIT_KG ? ' للكيلو' : '')];
        if ($cost !== null) {
            $lines[] = 'التكلفة: ' . $cost . ' ₪';
        }
        $lines[] = 'الكمية: ' . Quantity::format($stock, $unit);
        if ($barcode) {
            $lines[] = 'الباركود: ' . $barcode;
        }
        if ($generic) {
            $lines[] = 'المادة الفعالة: ' . $generic;
        }

        return $this->propose('add_product', 'صنف جديد', $lines, [
            'name' => $name,
            'unit' => $unit,
            'selling_price' => $price,
            'cost_price' => $cost,
            'current_stock' => Quantity::format($stock, $unit),
            'barcode' => $barcode,
            'generic_name' => $generic,
        ]);
    }

    /**
     * A delivery from a supplier. Nothing is recorded here: the card opens the app's goods screen
     * with these lines, where the shopkeeper checks barcodes and prices and saves it as usual.
     */
    private function proposeGoodsReceipt(array $args): array
    {
        $this->authorize('adjustStock', Product::class);

        $supplierName = mb_substr(trim((string) ($args['supplier_name'] ?? '')), 0, 150);
        $supplier = $supplierName === '' ? null : Supplier::query()->forStore($this->user->store_id)
            ->where('name', $supplierName)->first();

        $lines = [];
        $payload = [];
        $total = '0.00';
        $priced = true;
        foreach (array_slice((array) ($args['items'] ?? []), 0, 40) as $item) {
            $item = (array) $item;
            $product = isset($item['product_id']) && (int) $item['product_id'] > 0 ? $this->product((int) $item['product_id']) : null;
            $name = $product?->name ?? mb_substr(trim((string) ($item['name'] ?? '')), 0, 255);
            if ($name === '') {
                throw new AssistantRefusal('كل صنف يحتاج product_id أو اسمًا');
            }
            $selling = $product ? Money::of($product->selling_price) : $this->money($item['selling_price'] ?? null, true);
            $buy = isset($item['buy_price']) && is_numeric($item['buy_price']) ? $this->money($item['buy_price'], true) : null;
            $weighed = $product ? $product->unit === Quantity::UNIT_KG : (isset($item['kilos']) && !isset($item['cartons']) && !isset($item['pieces']));

            if ($weighed) {
                $kilos = $this->quantity($item['kilos'] ?? null, Quantity::UNIT_KG);
                $line = ['kind' => 'weight', 'kilos' => Quantity::format($kilos, Quantity::UNIT_KG)];
                $text = $name . ': ' . Quantity::format($kilos, Quantity::UNIT_KG) . ' كيلو';
                $lineTotal = $buy === null ? null : Money::times($buy, $kilos);
            } else {
                $cartons = isset($item['cartons']) ? (int) $this->quantity($item['cartons'], Quantity::UNIT_PIECE, allowZero: true) : 0;
                $pieces = isset($item['pieces']) ? (int) $this->quantity($item['pieces'], Quantity::UNIT_PIECE, allowZero: true) : 0;
                $packSize = isset($item['pack_size']) ? (int) $this->quantity($item['pack_size'], Quantity::UNIT_PIECE) : (int) ($product?->pack_size ?? 1);
                if ($cartons === 0) {
                    // By the piece: each piece is a "carton" of one, priced per piece.
                    [$cartons, $pieces, $packSize] = [$pieces, 0, 1];
                }
                if ($cartons === 0 && $pieces === 0) {
                    throw new AssistantRefusal('اذكر عدد الكراتين أو القطع لـ ' . $name);
                }
                $line = ['kind' => 'carton', 'cartons' => $cartons, 'pack_size' => $packSize, 'loose_pieces' => $pieces];
                $text = $name . ': ' . ($packSize > 1
                    ? $cartons . ' كرتونة × ' . $packSize . ($pieces > 0 ? ' + ' . $pieces . ' قطعة' : '')
                    : $cartons . ' قطعة');
                // Loose pieces pay their share of the carton price.
                $lineTotal = $buy === null ? null : Money::of(round((float) $buy * ($cartons + $pieces / $packSize), 2));
            }
            if ($buy !== null) {
                $text .= ' بـ ' . $buy . ' ₪';
                $total = Money::add($total, $lineTotal);
            } else {
                $priced = false;
            }
            $lines[] = $text;
            $payload[] = $line + [
                'product_id' => $product?->id,
                'name' => $name,
                'barcode' => $product?->barcode,
                'selling_price' => $selling,
                'buy_price' => $buy,
                'carton_price' => $product?->hasPack() && $product->pack_size === ($line['pack_size'] ?? null) ? Money::of($product->pack_price) : null,
            ];
        }
        if ($payload === []) {
            throw new AssistantRefusal('لا توجد أصناف');
        }

        array_unshift($lines, 'المورد: ' . ($supplier?->name ?? ($supplierName !== '' ? $supplierName . ' (جديد)' : 'يُختار على الشاشة')));
        $lines[] = $priced ? 'المجموع: ' . $total . ' ₪' : 'الأسعار الناقصة تُكتب على الشاشة';

        return $this->propose('goods_receipt', 'تسجيل بضاعة', $lines, [
            'supplier_name' => $supplier?->name ?? ($supplierName !== '' ? $supplierName : null),
            'lines' => $payload,
        ]);
    }

    private function proposeNewCustomer(array $args): array
    {
        $name = mb_substr(trim((string) ($args['name'] ?? '')), 0, 150);
        $phone = preg_replace('/\D+/', '', (string) ($args['phone'] ?? ''));
        if ($name === '' || !preg_match('/^05\d{8}$/', $phone)) {
            throw new AssistantRefusal('اسم الزبون ورقم جوال صحيح (10 أرقام يبدأ بـ 05) مطلوبان');
        }

        return $this->propose('add_customer', 'زبون جديد', [$name, $phone], ['name' => $name, 'phone' => $phone]);
    }

    private function proposeDebt(array $args): array
    {
        $this->authorize('create', Debt::class);
        $customer = $this->customer((int) ($args['customer_id'] ?? 0));
        $amount = $this->money($args['amount'] ?? null, true);
        $note = mb_substr(trim((string) ($args['note'] ?? '')), 0, 200);

        return $this->propose('add_debt', 'دين قديم على زبون', array_values(array_filter([
            $customer->name,
            'المبلغ: ' . $amount . ' ₪',
            $note !== '' ? 'ملاحظة: ' . $note : null,
        ])), ['customer_id' => $customer->id, 'customer_name' => $customer->name, 'amount' => $amount, 'note' => $note]);
    }

    private function proposePayment(array $args): array
    {
        $customer = $this->customer((int) ($args['customer_id'] ?? 0));
        $amount = $this->money($args['amount'] ?? null, true);

        return $this->propose('record_payment', 'دفعة من زبون', [$customer->name, 'المبلغ: ' . $amount . ' ₪'], [
            'customer_id' => $customer->id,
            'customer_name' => $customer->name,
            'amount' => $amount,
        ]);
    }

    private function proposeExpiryBatch(array $args): array
    {
        $product = $this->product((int) ($args['product_id'] ?? 0));
        $this->authorize('update', $product);
        $date = (string) ($args['expiry_date'] ?? '');
        if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $date) || !checkdate((int) substr($date, 5, 2), (int) substr($date, 8, 2), (int) substr($date, 0, 4))) {
            throw new AssistantRefusal('تاريخ الانتهاء يجب أن يكون بصيغة YYYY-MM-DD');
        }
        $quantity = $this->quantity($args['quantity'] ?? null, $product->unit);

        return $this->propose('add_batch', 'تاريخ انتهاء', [
            $product->name,
            'ينتهي: ' . $date,
            'الكمية: ' . Quantity::format($quantity, $product->unit),
        ], ['product_id' => $product->id, 'expiry_date' => $date, 'quantity' => Quantity::format($quantity, $product->unit)]);
    }

    private function proposeVariants(array $args): array
    {
        $product = $this->product((int) ($args['product_id'] ?? 0));
        $this->authorize('update', $product);
        $clean = fn($list, $max) => array_values(array_unique(array_filter(array_map(
            fn($v) => mb_substr(trim((string) $v), 0, $max), (array) $list), fn($v) => $v !== '')));
        $sizes = array_slice($clean($args['sizes'] ?? [], 16), 0, 30);
        $colors = array_slice($clean($args['colors'] ?? [], 32), 0, 30);
        if ($sizes === [] && $colors === []) {
            throw new AssistantRefusal('اذكر مقاسًا أو لونًا');
        }

        return $this->propose('add_variants', 'مقاسات وألوان', array_values(array_filter([
            $product->name,
            $sizes ? 'المقاسات: ' . implode('، ', $sizes) : null,
            $colors ? 'الألوان: ' . implode('، ', $colors) : null,
        ])), ['product_id' => $product->id, 'sizes' => $sizes, 'colors' => $colors]);
    }

    // ---- helpers ----

    private function propose(string $type, string $title, array $lines, array $payload): array
    {
        $id = (string) Str::uuid();
        $this->actions[] = ['id' => $id, 'type' => $type, 'title' => $title, 'lines' => $lines, 'payload' => $payload];

        return [
            'status' => 'waiting_for_confirmation',
            'note' => 'ظهرت للبائع بطاقة بهذه العملية. لم تُنفذ بعد: تُنفذ فقط إذا ضغط «تأكيد».',
            'card' => $lines,
        ];
    }

    private function productRow(Product $p): array
    {
        return array_filter([
            'id' => $p->id,
            'name' => $p->name,
            'price' => Money::of($p->selling_price) . ($p->unit === Quantity::UNIT_KG ? ' للكيلو' : ''),
            'cost' => $p->cost_price === null || !$this->user->can('adjustStock', Product::class) ? null : Money::of($p->cost_price),
            'stock' => Quantity::format($p->current_stock, $p->unit) . ($p->unit === Quantity::UNIT_KG ? ' كيلو' : ' قطعة'),
            'low' => Quantity::compare($p->current_stock, $p->minimum_stock) <= 0 ? true : null,
            'barcode' => $p->barcode,
            'carton' => $p->hasPack() ? $p->pack_size . ' قطعة بـ ' . Money::of($p->pack_price) : null,
            'generic_name' => $p->generic_name,
            'size' => $p->size,
            'color' => $p->color,
        ], fn($v) => $v !== null);
    }

    private function product(int $id): Product
    {
        $product = Product::query()->forStore($this->user->store_id)->find($id);
        if (!$product) {
            throw new AssistantRefusal('لا يوجد صنف بهذا الرقم في المحل؛ ابحث بـ find_products أولًا');
        }

        return $product;
    }

    private function customer(int $id): Customer
    {
        $customer = Customer::query()->where('store_id', $this->user->store_id)->find($id);
        if (!$customer) {
            throw new AssistantRefusal('لا يوجد زبون بهذا الرقم؛ ابحث بـ find_customers أولًا');
        }

        return $customer;
    }

    private function authorize(string $ability, mixed $subject): void
    {
        if (!$this->user->can($ability, $subject)) {
            throw new AssistantRefusal('هذه العملية للمالك أو المدير فقط، وحساب المستخدم الحالي لا يسمح بها');
        }
    }

    private function money(mixed $value, bool $positive): string
    {
        if (!is_numeric($value) || (float) $value < 0 || (float) $value > (float) Money::MAX || ($positive && (float) $value <= 0)) {
            throw new AssistantRefusal('المبلغ غير صحيح');
        }

        return Money::of(round((float) $value, 2));
    }

    private function quantity(mixed $value, string $unit, bool $allowZero = false): string
    {
        if (!is_numeric($value) || (float) $value < 0 || (!$allowZero && (float) $value <= 0) || (float) $value > (float) Quantity::MAX) {
            throw new AssistantRefusal('الكمية غير صحيحة');
        }
        if ($unit === Quantity::UNIT_PIECE && floor((float) $value) != (float) $value) {
            throw new AssistantRefusal('هذا الصنف يُباع بالقطعة: الكمية عدد صحيح');
        }

        return Quantity::of(round((float) $value, 3));
    }

    private function fn(string $name, string $description, array $properties, array $required = []): array
    {
        $parameters = ['type' => 'object', 'properties' => (object) $properties];
        if ($required !== []) {
            $parameters['required'] = $required;
        }
        if ($properties === []) {
            return ['name' => $name, 'description' => $description];
        }

        return ['name' => $name, 'description' => $description, 'parameters' => $parameters];
    }
}
