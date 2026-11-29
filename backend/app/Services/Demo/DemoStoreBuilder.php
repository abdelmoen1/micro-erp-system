<?php

namespace App\Services\Demo;

use App\Models\Invoice;
use App\Models\Obligation;
use App\Models\PurchaseInvoice;
use App\Models\PurchaseItem;
use App\Models\ReceivingAccount;
use App\Models\StockMovement;
use App\Models\Store;
use App\Models\User;
use App\Services\DebtLedger;
use App\Services\PurchaseReturnService;
use App\Services\ReturnService;
use App\Support\Money;
use App\Support\Quantity;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Random\Engine\Mt19937;
use Random\Randomizer;

/**
 * Fills a guest's sample store with a month of shop life, so the app looks as if it had been in use:
 * every shared-catalog item on the shelf at the prices real stores charge, deliveries from four
 * suppliers (part paid), a month of sales (cash, transfers to the store's accounts, debts on
 * customers with repayments), running costs, and one return each way.
 *
 * The month is simulated in memory and written in bulk (a few dozen queries instead of thousands),
 * because a guest waits for it. The rows obey the same invariants as the services that normally write
 * them: current_stock = Σ stock movements, a debt's remaining = amount − its payments, a supplier's
 * balance = deliveries − payments. The two returns go through the real services, after the history.
 */
class DemoStoreBuilder
{
    /** Days of history before today. */
    public const DAYS = 30;

    private const SUPPLIERS = [
        ['شركة الأمل للتوزيع', '0599111201'],
        ['مؤسسة النور التجارية', '0599111202'],
        ['أبو خالد لتجارة الجملة', '0599111203'],
        ['شركة البيدر للمواد الغذائية', '0599111204'],
    ];

    /** The last supplier stops being paid three weeks ago: «late supplier» in the alerts. */
    private const LATE_SUPPLIER = 3;

    private const CUSTOMERS = [
        ['أبو محمد الشوا', '0599123401', '500.00'],
        ['أم أحمد حلس', '0598234512', null],
        ['محمود الكحلوت', '0597345623', '300.00'],
        ['سامي أبو ندى', '0569456734', null],
        ['خالد الريس', '0592567845', null],
        ['أبو يوسف عياد', '0595678956', '400.00'],
        ['رامي شعت', '0567789067', null],
        ['أم خليل السقا', '0594890178', null],
        ['إياد مهنا', '0593901289', null],
        ['نادر الحلو', '0599012390', null],
    ];

    /** Used only when the shared catalog is empty (a fresh server). */
    private const FALLBACK_ITEMS = [
        ['أرز مصري 1 كغ', 'piece', '6.00'], ['سكر أبيض 1 كغ', 'piece', '5.00'], ['زيت ذرة 1.8 لتر', 'piece', '18.00'],
        ['شاي 250 غ', 'piece', '9.00'], ['معكرونة 400 غ', 'piece', '3.00'], ['حليب بودرة 900 غ', 'piece', '32.00'],
        ['تونة 160 غ', 'piece', '6.00'], ['عدس أحمر', 'kg', '8.00'], ['طحين أبيض', 'kg', '3.00'],
        ['مياه 1.5 لتر', 'piece', '2.00'], ['بسكويت شاي', 'piece', '1.00'], ['صابون جلي 1 لتر', 'piece', '7.00'],
    ];

    private Randomizer $rand;

    private CarbonImmutable $now;

    private CarbonImmutable $today;

    private string $tz;

    /** @var list<array<string, mixed>> */
    private array $products = [];

    /** @var list<int> indexes into $products, sold most of the time */
    private array $popular = [];

    /** @var list<int> popular items left low on purpose (no restock in the last two weeks) */
    private array $keptLow = [];

    /** @var list<array<string, mixed>> */
    private array $purchases = [];

    /** @var list<array<string, mixed>> */
    private array $sales = [];

    /** @var list<array<string, mixed>> repayments of customer debts, one row per debt touched */
    private array $repayments = [];

    /** @var list<array<string, mixed>> */
    private array $supplierPayments = [];

    /** @var array<int, string> what the store owes each supplier, as the month runs */
    private array $supplierOwed = [];

    /** @var array<int, ReceivingAccount> by provider */
    private array $accounts = [];

    public function __construct(
        private readonly Store $store,
        private readonly User $owner,
        ?int $seed = null,
    ) {
        $this->rand = new Randomizer(new Mt19937($seed ?? $store->id));
        $this->tz = $store->timezone ?: Store::DEFAULT_TIMEZONE;
        $this->now = CarbonImmutable::now('UTC');
        $this->today = $this->now->setTimezone($this->tz)->startOfDay();
    }

    public function build(): void
    {
        $this->setUp();
        $this->loadProducts();
        $this->simulate();
        $this->write();
        $this->returns();
    }

    /** The store's transfer accounts and running costs, from the store's first day. */
    private function setUp(): void
    {
        $since = $this->stamp($this->today->subDays(self::DAYS + 1)->setTime(9, 0));
        $made = ['store_id' => $this->store->id, 'created_by' => $this->owner->id, 'created_at' => $since, 'updated_at' => $since];

        foreach ([
            ['jawwal_pay', 'جوال باي - المحل', '0599000111'],
            ['palpay', 'بال باي - المحل', '0599000222'],
            ['bank_of_palestine', 'بنك فلسطين - حساب المحل', '2081234567'],
        ] as [$provider, $name, $identifier]) {
            $account = new ReceivingAccount(['provider' => $provider, 'account_name' => $name, 'account_identifier' => $identifier, 'active' => true]);
            $account->forceFill($made)->save();
            $this->accounts[$provider] = $account;
        }

        foreach ([
            ['إيجار المحل', '450.00', 'monthly'],
            ['اشتراك الكهرباء (المولّد)', '8.00', 'daily'],
            ['إنترنت', '50.00', 'monthly'],
        ] as [$name, $amount, $frequency]) {
            (new Obligation(['name' => $name, 'amount' => $amount, 'frequency' => $frequency, 'active' => true]))->forceFill($made)->save();
        }
    }

    /**
     * Every shared-catalog item, priced at the median of what real stores charge for it (cost and
     * carton too). Guest stores never count: their prices came from here in the first place.
     */
    private function loadProducts(): void
    {
        $offers = DB::table('products')
            ->join('stores', 'stores.id', '=', 'products.store_id')
            ->where('stores.is_demo', false)
            ->whereNotNull('products.catalog_product_id')
            ->get(['products.catalog_product_id', 'products.selling_price', 'products.cost_price', 'products.pack_size', 'products.pack_price'])
            ->groupBy('catalog_product_id');

        $catalog = DB::table('catalog_products')->orderBy('id')->get(['id', 'barcode', 'name', 'unit']);

        foreach ($catalog as $item) {
            $rows = $offers->get($item->id, collect());
            $sell = $this->median($rows->pluck('selling_price')) ?? $this->guessPrice($item->unit);
            $cost = $this->median($rows->pluck('cost_price')->filter(fn($c) => Money::isPositive($c) && Money::compare($c, $sell) < 0));
            $pack = $item->unit === Quantity::UNIT_KG ? null : $this->mode($rows->pluck('pack_size')->filter(fn($p) => (int) $p > 1));
            $packPrice = $pack ? $this->median($rows->where('pack_size', $pack)->pluck('pack_price')) : null;
            $this->products[] = $this->product($item->name, $item->barcode, $item->id, $item->unit, $sell, $cost, $pack, $packPrice);
        }

        if ($this->products === []) {
            foreach (self::FALLBACK_ITEMS as [$name, $unit, $sell]) {
                $this->products[] = $this->product($name, null, null, $unit, $sell, null, null, null);
            }
        }

        $indexes = array_keys($this->products);
        $popular = $this->rand->shuffleArray($indexes);
        $this->popular = array_slice($popular, 0, max(1, min(40, intdiv(count($indexes) * 3, 4) ?: 1)));
        $this->keptLow = array_slice($this->popular, 0, min(5, max(0, count($this->popular) - 3)));
    }

    private function product(string $name, ?string $barcode, ?int $catalogId, ?string $unit, string $sell, ?string $cost, ?int $pack, ?string $packPrice): array
    {
        $unit = $unit === Quantity::UNIT_KG ? Quantity::UNIT_KG : Quantity::UNIT_PIECE;
        $sell = Money::of($sell);
        // Without a real cost: a grocery's usual margin.
        $cost ??= Money::of(bcmul($sell, '0.82', 4));
        $packSize = $pack ?: 1;
        // What a delivery line costs per carton; the product's cost is its share per piece (as PurchaseService).
        $buyPrice = Money::of(bcmul($cost, (string) $packSize, 4));

        return [
            'name' => $name,
            'barcode' => $barcode,
            'catalog_product_id' => $catalogId,
            'unit' => $unit,
            'selling_price' => $sell,
            'cost_price' => Money::of(bcdiv($buyPrice, (string) $packSize, 4)),
            'buy_price' => $buyPrice,
            'pack_size' => $pack,
            'pack_price' => $pack ? ($packPrice ? Money::of($packPrice) : Money::of(bcmul(bcmul($sell, (string) $pack, 4), '0.95', 4))) : null,
            'supplier' => count($this->products) % count(self::SUPPLIERS),
            'stock' => '0.000',
            'first_bought' => null,
            /** @var list<array{at: string, type: string, quantity: string, ref: array{string, int}|null}> */
            'moves' => [],
        ];
    }

    /** The month, day by day: deliveries in the morning, sales through the day, repayments at night. */
    private function simulate(): void
    {
        $customerDebts = array_fill(0, count(self::CUSTOMERS), []);
        $this->supplierOwed = array_fill(0, count(self::SUPPLIERS), '0.00');

        for ($offset = self::DAYS; $offset >= 0; $offset--) {
            $day = $this->today->subDays($offset);

            // The opening stock arrives over the first four days, one supplier a day.
            if ($offset > self::DAYS - count(self::SUPPLIERS)) {
                $supplier = self::DAYS - $offset;
                $this->deliver($supplier, $day->setTime(10, 15), $this->supplierItems($supplier), true);
            }
            if (in_array($offset, [22, 14, 7, 3, 1], true)) {
                $this->restock($day, $offset);
            }
            if ($offset % 6 === 2) {
                $this->paySuppliers($day->setTime(12, 40), $offset);
            }

            foreach ($this->saleTimes($day, $offset) as $at) {
                $this->sell($at, $customerDebts);
            }

            $evening = $day->setTime(20, $this->rand->getInt(0, 50));
            if ($evening->lessThan($this->now->setTimezone($this->tz))) {
                $this->collect($evening, $customerDebts);
            }
        }
    }

    /** @return list<int> the supplier's items, all of them on the first delivery */
    private function supplierItems(int $supplier): array
    {
        return array_keys(array_filter($this->products, fn(array $p) => $p['supplier'] === $supplier));
    }

    /** Popular items running low are ordered again from their supplier, except the few kept low. */
    private function restock(CarbonImmutable $day, int $offset): void
    {
        $bySupplier = [];
        foreach ($this->popular as $i) {
            $product = $this->products[$i];
            if ($offset <= 14 && in_array($i, $this->keptLow, true)) {
                continue;
            }
            if (Quantity::compare($product['stock'], $this->reorderLevel($product)) < 0) {
                $bySupplier[$product['supplier']][] = $i;
            }
        }
        foreach ($bySupplier as $supplier => $items) {
            $this->deliver($supplier, $day->setTime(9, 30 + $supplier * 5), $items, false);
        }
    }

    private function reorderLevel(array $product): string
    {
        return $product['unit'] === Quantity::UNIT_KG ? '10.000' : (string) max(20, ($product['pack_size'] ?? 0) * 2);
    }

    /** One delivery invoice (at most 200 lines, the API's limit), part paid on the spot. */
    private function deliver(int $supplier, CarbonImmutable $local, array $items, bool $opening): void
    {
        foreach (array_chunk($items, 200) as $n => $chunk) {
            $at = $this->stamp($local->addMinutes($n * 3));
            $lines = [];
            foreach ($chunk as $i) {
                $product = &$this->products[$i];
                // The few kept low arrive in small amounts, so they really are low by today.
                $popular = in_array($i, $this->popular, true) && !in_array($i, $this->keptLow, true);
                // Enough that a month of sales leaves the shelf above its minimum: only the few
                // popular items kept low on purpose show under «قارب على النفاد».
                if ($product['unit'] === Quantity::UNIT_KG) {
                    $quantity = Quantity::of((string) $this->rand->getInt($popular ? 20 : 10, $popular ? 35 : 18));
                    $cartons = null;
                    $packSize = null;
                    $total = Money::times($product['buy_price'], $quantity);
                } else {
                    $packSize = $product['pack_size'] ?: 1;
                    $cartons = $product['pack_size']
                        ? max($this->rand->getInt($popular ? 3 : 1, $popular ? 5 : 2), (int) ceil(($popular ? 24 : 12) / $packSize))
                        : $this->rand->getInt($popular ? 36 : 12, $popular ? 60 : 24);
                    $quantity = Quantity::of((string) ($cartons * $packSize));
                    $total = Money::of(bcdiv(bcmul($product['buy_price'], (string) ($cartons * $packSize), 2), (string) $packSize, 6));
                }
                if ($product['first_bought'] === null) {
                    $product['first_bought'] = $at;
                    $product['moves'][] = ['at' => $at, 'type' => StockMovement::TYPE_OPENING, 'quantity' => '0.000', 'ref' => null];
                }
                $product['stock'] = Quantity::add($product['stock'], $quantity);
                $product['moves'][] = ['at' => $at, 'type' => StockMovement::TYPE_PURCHASE, 'quantity' => $quantity, 'ref' => ['purchase', count($this->purchases)]];
                $lines[] = [
                    'product' => $i,
                    'quantity' => $quantity,
                    'cartons' => $cartons,
                    'pack_size' => $packSize,
                    'buy_price' => $product['buy_price'],
                    'line_total' => $total,
                ];
                unset($product);
            }

            $total = Money::sum(array_column($lines, 'line_total'));
            $this->purchases[] = ['supplier' => $supplier, 'at' => $at, 'total' => $total, 'lines' => $lines];
            $this->supplierOwed[$supplier] = Money::add($this->supplierOwed[$supplier], $total);

            // Half of an opening order is paid with it, most of a restock.
            $share = $opening ? '0.5' : '0.8';
            $paid = $this->roundDown(bcmul($total, $share, 2), 10);
            if (Money::isPositive($paid)) {
                $this->payOne($supplier, $paid, $at, count($this->purchases) - 1, 'cash');
            }
        }
    }

    /** Every six days most of what is owed is paid, but never to the late supplier after week one. */
    private function paySuppliers(CarbonImmutable $local, int $offset): void
    {
        foreach ($this->supplierOwed as $supplier => $owed) {
            if ($supplier === self::LATE_SUPPLIER && $offset < self::DAYS - 8) {
                continue;
            }
            $amount = $this->roundDown(bcmul($owed, '0.6', 2), 50);
            if (Money::isPositive($amount)) {
                $method = $this->rand->getInt(1, 3) === 1 ? 'bank_of_palestine' : 'cash';
                $this->payOne($supplier, $amount, $this->stamp($local->addMinutes($supplier * 7)), null, $method);
            }
        }
    }

    private function payOne(int $supplier, string $amount, string $at, ?int $purchase, string $method): void
    {
        $this->supplierPayments[] = ['supplier' => $supplier, 'purchase' => $purchase, 'amount' => $amount, 'method' => $method, 'at' => $at];
        $this->supplierOwed[$supplier] = Money::sub($this->supplierOwed[$supplier], $amount);
    }

    /** @return list<CarbonImmutable> local times of the day's sales, in order (today: up to now) */
    private function saleTimes(CarbonImmutable $day, int $offset): array
    {
        $count = $this->rand->getInt(10, 16) + ($day->isFriday() ? -4 : 0);
        $open = $day->setTime(7, 30);
        $close = $day->setTime(22, 30);
        if ($offset === 0) {
            $close = $this->now->setTimezone($this->tz)->subMinutes(3)->min($close);
            if ($close->lessThanOrEqualTo($open)) {
                return [];
            }
            $count = max(1, (int) round($count * $open->diffInMinutes($close) / 900));
        }
        $span = (int) $open->diffInMinutes($close);
        $minutes = [];
        for ($n = 0; $n < $count; $n++) {
            $minutes[] = $this->rand->getInt(0, $span - 1);
        }
        sort($minutes);

        return array_map(fn(int $m) => $open->addMinutes($m)->addSeconds($this->rand->getInt(0, 59)), $minutes);
    }

    /** One sale at the till; customers buy on credit about one time in six. */
    private function sell(CarbonImmutable $local, array &$customerDebts): void
    {
        $at = $this->stamp($local);
        $lines = [];
        $wanted = [1, 1, 2, 2, 2, 3, 3, 4][$this->rand->getInt(0, 7)];
        for ($tries = 0; count($lines) < $wanted && $tries < $wanted * 4; $tries++) {
            $i = $this->rand->getInt(1, 100) <= 78 || count($this->products) <= count($this->popular)
                ? $this->popular[$this->rand->getInt(0, count($this->popular) - 1)]
                : $this->rand->getInt(0, count($this->products) - 1);
            if (isset($lines[$i])) {
                continue;
            }
            $product = $this->products[$i];
            $quantity = $product['unit'] === Quantity::UNIT_KG
                ? Quantity::of(['0.5', '1', '1', '1.5', '2'][$this->rand->getInt(0, 4)])
                : Quantity::of((string) [1, 1, 1, 2, 2, 3][$this->rand->getInt(0, 5)]);
            if (Quantity::compare($product['stock'], $quantity) < 0) {
                continue;
            }
            $lines[$i] = [
                'product' => $i,
                'item_name' => $product['name'],
                'unit' => $product['unit'],
                'quantity' => $quantity,
                'unit_price' => $product['selling_price'],
                'unit_cost' => $product['cost_price'],
                'total' => Money::times($product['selling_price'], $quantity),
            ];
        }
        if ($lines === []) {
            return;
        }

        $subtotal = Money::sum(array_column($lines, 'total'));
        $roll = $this->rand->getInt(1, 100);
        $kind = $roll <= 66 ? 'cash' : ($roll <= 83 ? 'transfer' : 'credit');

        // A cashier rounds a bigger cash total down now and then.
        $discount = '0.00';
        if ($kind === 'cash' && Money::compare($subtotal, '15') >= 0 && $this->rand->getInt(1, 100) <= 12) {
            $cents = Money::sub($subtotal, bcadd($subtotal, '0', 0));
            $discount = Money::isPositive($cents) ? $cents : '1.00';
        }
        $total = Money::sub($subtotal, $discount);

        $sale = [
            'at' => $at,
            'lines' => array_values($lines),
            'total' => $total,
            'discount' => $discount,
            'paid' => $total,
            'method' => 'cash',
            'account' => null,
            'customer' => null,
            'debt' => null,
        ];

        if ($kind === 'transfer') {
            $sale['method'] = array_keys($this->accounts)[$this->rand->getInt(0, count($this->accounts) - 1)];
            $sale['account'] = $this->accounts[$sale['method']];
        } elseif ($kind === 'credit') {
            $customer = [0, 0, 1, 1, 2, 3, 4, 5, 5, 6, 7, 8, 9][$this->rand->getInt(0, 12)];
            $paid = $this->rand->getInt(1, 2) === 1 ? '0.00' : $this->roundDown(bcmul($total, '0.4', 2), 5);
            $sale['customer'] = $customer;
            $sale['paid'] = $paid;
            $sale['method'] = Money::isPositive($paid) ? 'cash' : null;
            $owed = Money::sub($total, $paid);
            if (Money::isPositive($owed)) {
                $due = $this->rand->getInt(1, 10) <= 4 ? $local->addDays(7)->toDateString() : null;
                $sale['debt'] = ['amount' => $owed, 'paid' => '0.00', 'due_date' => $due];
                $customerDebts[$customer][] = count($this->sales);
            }
        }

        foreach ($sale['lines'] as $line) {
            $this->products[$line['product']]['stock'] = Quantity::sub($this->products[$line['product']]['stock'], $line['quantity']);
            $this->products[$line['product']]['moves'][] = [
                'at' => $at,
                'type' => StockMovement::TYPE_SALE,
                'quantity' => Quantity::negate($line['quantity']),
                'ref' => ['sale', count($this->sales)],
            ];
        }
        $this->sales[] = $sale;
    }

    /** Evening: a few customers pay part of what they owe, oldest debts first (as PaymentService). */
    private function collect(CarbonImmutable $local, array &$customerDebts): void
    {
        $cutoff = $this->stamp($local);
        foreach ($customerDebts as $customer => $debts) {
            // Only debts made before this evening's visit (a sale may still come later tonight).
            $debts = array_values(array_filter($debts, fn(int $s) => $this->sales[$s]['at'] < $cutoff));
            $owed = '0.00';
            foreach ($debts as $s) {
                $owed = Money::add($owed, Money::sub($this->sales[$s]['debt']['amount'], $this->sales[$s]['debt']['paid']));
            }
            if (!Money::isPositive($owed) || $this->rand->getInt(1, 100) > 14) {
                continue;
            }
            $amount = $this->rand->getInt(1, 4) === 1 ? $owed : $this->roundDown(bcmul($owed, '0.5', 2), 10);
            if (!Money::isPositive($amount)) {
                $amount = $owed;
            }
            $method = $this->rand->getInt(1, 10) <= 7 ? 'cash' : 'jawwal_pay';
            $group = (string) Str::uuid();
            $at = $this->stamp($local->addMinutes($customer));
            foreach ($debts as $s) {
                $left = Money::sub($this->sales[$s]['debt']['amount'], $this->sales[$s]['debt']['paid']);
                if (!Money::isPositive($amount) || !Money::isPositive($left)) {
                    continue;
                }
                $share = Money::compare($amount, $left) < 0 ? $amount : $left;
                $this->sales[$s]['debt']['paid'] = Money::add($this->sales[$s]['debt']['paid'], $share);
                $amount = Money::sub($amount, $share);
                $this->repayments[] = ['sale' => $s, 'customer' => $customer, 'amount' => $share, 'method' => $method, 'group' => $group, 'at' => $at];
            }
        }
    }

    /** Rows in the order they happened; ids are read back in that order (one writer per store). */
    private function write(): void
    {
        $storeId = $this->store->id;
        $ownerId = $this->owner->id;
        $since = $this->stamp($this->today->subDays(self::DAYS + 1)->setTime(9, 0));
        $now = $this->now->format('Y-m-d H:i:s');

        $supplierIds = $this->insertAndRead('suppliers', array_map(fn(array $s) => [
            'store_id' => $storeId, 'name' => $s[0], 'phone' => $s[1], 'status' => 'active', 'created_at' => $since, 'updated_at' => $since,
        ], self::SUPPLIERS));

        $customerIds = $this->insertAndRead('customers', array_map(fn(array $c) => [
            'store_id' => $storeId, 'name' => $c[0], 'phone' => $c[1], 'credit_limit' => $c[2], 'status' => 'active', 'created_at' => $since, 'updated_at' => $since,
        ], self::CUSTOMERS));

        $productIds = $this->insertAndRead('products', array_map(fn(array $p) => [
            'store_id' => $storeId,
            'name' => $p['name'],
            'barcode' => $p['barcode'],
            'catalog_product_id' => $p['catalog_product_id'],
            'unit' => $p['unit'],
            'selling_price' => $p['selling_price'],
            'cost_price' => $p['cost_price'],
            'pack_size' => $p['pack_size'],
            'pack_price' => $p['pack_price'],
            'current_stock' => $p['stock'],
            'minimum_stock' => $p['unit'] === Quantity::UNIT_KG ? '3.000' : '5.000',
            'status' => 'active',
            'created_at' => $p['first_bought'] ?? $since,
            'updated_at' => $now,
        ], $this->products));

        $purchaseIds = $this->insertAndRead('purchase_invoices', array_map(fn(array $p) => [
            'store_id' => $storeId, 'supplier_id' => $supplierIds[$p['supplier']], 'total' => $p['total'], 'created_by' => $ownerId, 'created_at' => $p['at'], 'updated_at' => $p['at'],
        ], $this->purchases));

        $items = [];
        foreach ($this->purchases as $n => $purchase) {
            foreach ($purchase['lines'] as $line) {
                $items[] = [
                    'purchase_invoice_id' => $purchaseIds[$n],
                    'product_id' => $productIds[$line['product']],
                    'quantity' => $line['quantity'],
                    'cartons' => $line['cartons'],
                    'pack_size' => $line['pack_size'],
                    'loose_pieces' => 0,
                    'buy_price' => $line['buy_price'],
                    'line_total' => $line['line_total'],
                    'returned_quantity' => '0.000',
                    'created_at' => $purchase['at'],
                    'updated_at' => $purchase['at'],
                ];
            }
        }
        $this->insert('purchase_items', $items);

        $this->insert('supplier_payments', array_map(fn(array $p) => [
            'store_id' => $storeId,
            'supplier_id' => $supplierIds[$p['supplier']],
            'purchase_invoice_id' => $p['purchase'] === null ? null : $purchaseIds[$p['purchase']],
            'product_id' => null,
            'amount' => $p['amount'],
            'method' => $p['method'],
            'created_by' => $ownerId,
            'created_at' => $p['at'],
            'updated_at' => $p['at'],
        ], $this->supplierPayments));

        $invoiceIds = $this->insertAndRead('invoices', array_map(fn(array $s) => [
            'store_id' => $storeId,
            'customer_id' => $s['customer'] === null ? null : $customerIds[$s['customer']],
            'total_amount' => $s['total'],
            'discount_amount' => $s['discount'],
            'paid_amount' => $s['paid'],
            'status' => Invoice::STATUS_ACTIVE,
            'has_debt' => $s['debt'] !== null,
            'source' => 'sale',
            'payment_method' => $s['method'],
            'receiving_account_id' => $s['account']?->id,
            'account_snapshot_name' => $s['account']?->account_name,
            'account_snapshot_identifier' => $s['account']?->account_identifier,
            'created_by' => $ownerId,
            'created_at' => $s['at'],
            'updated_at' => $s['at'],
        ], $this->sales));

        $lines = [];
        foreach ($this->sales as $n => $sale) {
            foreach ($sale['lines'] as $line) {
                $lines[] = [
                    'invoice_id' => $invoiceIds[$n],
                    'product_id' => $productIds[$line['product']],
                    'item_name' => $line['item_name'],
                    'unit' => $line['unit'],
                    'quantity' => $line['quantity'],
                    'pack_size' => null,
                    'returned_quantity' => '0.000',
                    'unit_price' => $line['unit_price'],
                    'unit_cost' => $line['unit_cost'],
                    'total' => $line['total'],
                    'created_at' => $sale['at'],
                    'updated_at' => $sale['at'],
                ];
            }
        }
        $this->insert('invoice_items', $lines);

        $withDebt = array_keys(array_filter($this->sales, fn(array $s) => $s['debt'] !== null));
        $debtIds = $this->insertAndRead('debts', array_map(function (int $n) use ($storeId, $invoiceIds, $customerIds) {
            $sale = $this->sales[$n];
            $remaining = Money::sub($sale['debt']['amount'], $sale['debt']['paid']);

            return [
                'store_id' => $storeId,
                'invoice_id' => $invoiceIds[$n],
                'customer_id' => $customerIds[$sale['customer']],
                'amount' => $sale['debt']['amount'],
                'remaining_amount' => $remaining,
                'return_credit' => '0.00',
                'due_date' => $sale['debt']['due_date'],
                'status' => DebtLedger::status($sale['debt']['amount'], $remaining),
                'created_at' => $sale['at'],
                'updated_at' => $sale['at'],
            ];
        }, $withDebt));
        $debtBySale = array_combine($withDebt, $debtIds);

        $this->insert('payments', array_map(function (array $r) use ($storeId, $ownerId, $debtBySale, $customerIds) {
            $account = $r['method'] === 'cash' ? null : $this->accounts[$r['method']];

            return [
                'store_id' => $storeId,
                'debt_id' => $debtBySale[$r['sale']],
                'customer_id' => $customerIds[$r['customer']],
                'amount' => $r['amount'],
                'method' => $r['method'],
                'receiving_account_id' => $account?->id,
                'account_snapshot_name' => $account?->account_name,
                'account_snapshot_identifier' => $account?->account_identifier,
                'paid_at' => $r['at'],
                'payment_group_id' => $r['group'],
                'created_by' => $ownerId,
                'is_reversed' => false,
                'created_at' => $r['at'],
                'updated_at' => $r['at'],
            ];
        }, $this->repayments));

        $moves = [];
        foreach ($this->products as $i => $product) {
            $balance = '0.000';
            foreach ($product['moves'] as $move) {
                $balance = Quantity::add($balance, $move['quantity']);
                [$kind, $n] = $move['ref'] ?? [null, null];
                $moves[] = [
                    'store_id' => $storeId,
                    'product_id' => $productIds[$i],
                    'type' => $move['type'],
                    'quantity' => $move['quantity'],
                    'balance_after' => $balance,
                    'reason' => $kind === 'purchase' ? "فاتورة مورد #{$purchaseIds[$n]}" : null,
                    'reference_type' => match ($kind) { 'purchase' => 'purchase_invoice', 'sale' => 'invoice', default => null },
                    'reference_id' => match ($kind) { 'purchase' => $purchaseIds[$n], 'sale' => $invoiceIds[$n], default => null },
                    'created_by' => $ownerId,
                    'created_at' => $move['at'],
                ];
            }
        }
        // The history reads in time order, as it would have been written.
        usort($moves, fn(array $a, array $b) => [$a['created_at'], $a['type'] === StockMovement::TYPE_OPENING ? 0 : 1] <=> [$b['created_at'], $b['type'] === StockMovement::TYPE_OPENING ? 0 : 1]);
        $this->insert('stock_movements', $moves);
    }

    /**
     * One return each way, through the real services and dated now: a customer brings back an item
     * from yesterday, and the store sends a damaged piece back to the late supplier.
     */
    private function returns(): void
    {
        $yesterday = $this->today->subDay();
        $invoice = Invoice::query()->forStore($this->store->id)
            ->whereNull('customer_id')
            ->whereBetween('created_at', [$yesterday->utc(), $this->today->utc()])
            ->whereHas('items', fn($q) => $q->where('unit', Quantity::UNIT_PIECE))
            ->with(['items' => fn($q) => $q->where('unit', Quantity::UNIT_PIECE)])
            ->latest('id')
            ->first();
        if ($invoice) {
            app(ReturnService::class)->create($this->owner, $invoice, [
                ['invoice_item_id' => $invoice->items->first()->id, 'quantity' => 1],
            ], 'الزبون رجّع الصنف: العبوة مفتوحة');
        }

        $item = PurchaseItem::query()
            ->whereHas('invoice', fn($q) => $q->where('store_id', $this->store->id)->whereHas('supplier', fn($s) => $s->where('name', self::SUPPLIERS[self::LATE_SUPPLIER][0])))
            ->whereHas('product', fn($q) => $q->where('current_stock', '>=', 2)->where('unit', Quantity::UNIT_PIECE))
            ->latest('id')
            ->first();
        if ($item) {
            app(PurchaseReturnService::class)->create($this->owner, PurchaseInvoice::findOrFail($item->purchase_invoice_id), [
                ['purchase_item_id' => $item->id, 'quantity' => 1, 'from_stock' => true],
            ], 'وصلت تالفة');
        }
    }

    /** @return list<int> the new ids, in the rows' order */
    private function insertAndRead(string $table, array $rows): array
    {
        $this->insert($table, $rows);
        $ids = DB::table($table)->where('store_id', $this->store->id)->orderBy('id')->pluck('id')->all();
        if (count($ids) !== count($rows)) {
            throw new \RuntimeException("Demo store {$this->store->id}: {$table} rows do not match.");
        }

        return $ids;
    }

    private function insert(string $table, array $rows): void
    {
        foreach (array_chunk($rows, 250) as $chunk) {
            DB::table($table)->insert($chunk);
        }
    }

    /** A local time as stored: UTC, to the second. */
    private function stamp(CarbonImmutable $local): string
    {
        return $local->utc()->format('Y-m-d H:i:s');
    }

    private function roundDown(string $amount, int $step): string
    {
        return Money::of((string) (intdiv((int) floor((float) $amount), $step) * $step));
    }

    private function guessPrice(?string $unit): string
    {
        return $unit === Quantity::UNIT_KG ? '8.00' : '5.00';
    }

    /** @param iterable<string|null> $values */
    private function median(iterable $values): ?string
    {
        $list = collect($values)->filter(fn($v) => $v !== null && Money::isPositive($v))->map(fn($v) => Money::of($v))
            ->sort(fn($a, $b) => Money::compare($a, $b))->values();
        if ($list->isEmpty()) {
            return null;
        }
        $mid = intdiv($list->count(), 2);

        return $list->count() % 2 ? $list[$mid] : Money::of(bcdiv(bcadd($list[$mid - 1], $list[$mid], 2), '2', 4));
    }

    private function mode(iterable $values): ?int
    {
        $counts = collect($values)->map(fn($v) => (int) $v)->countBy();

        return $counts->isEmpty() ? null : (int) $counts->sortDesc()->keys()->first();
    }
}
