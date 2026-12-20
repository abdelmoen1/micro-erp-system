<?php

namespace App\Console\Commands;

use App\Enums\UserRole;
use App\Models\Customer;
use App\Models\Product;
use App\Models\Store;
use App\Models\User;
use App\Services\AuthService;
use App\Services\ClothingService;
use App\Services\ProductService;
use App\Services\ProductVariantService;
use App\Services\PurchaseService;
use App\Services\SaleService;
use App\Support\Money;
use Carbon\CarbonImmutable;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Random\Engine\Mt19937;
use Random\Randomizer;

/**
 * A clothing shop to try 2.0's clothing features on a local or test server (never production):
 * ten models with sizes and colours, deliveries over three months, six weeks of sales at the till,
 * one model on sale, and the three situations the clothing report is for (models that stopped
 * selling, sizes sold out on a model that sells, best sellers). Everything goes through the real
 * services; only the timestamps are moved back afterwards so the history looks lived in.
 *
 * php artisan hisbah:clothing-trial            (owner 0590000777, employee 0590000778)
 * php artisan hisbah:clothing-trial --fresh    (deletes the previous trial shop first)
 */
class ClothingTrialStore extends Command
{
    protected $signature = 'hisbah:clothing-trial
        {--phone=0590000777 : the owner\'s phone (the employee gets the next number)}
        {--password=Hisbah2026 : test password for both accounts}
        {--fresh : delete an earlier trial shop with this owner phone first}';

    protected $description = 'Creates a sample clothing shop with models, sizes, deliveries and sales (local/test only).';

    private const STORE_NAME = 'بوتيك التجربة للملابس';

    /**
     * [name, category, season, selling price, cost, sizes, colours, pieces per size×colour, kind]
     * kind: top = sells most, sells = sells, slow = arrived long ago and stopped selling.
     */
    private const MODELS = [
        ['بنطلون جينز سليم', 'رجالي', 'كل المواسم', '120', '75', ['30', '32', '34', '36'], ['أزرق', 'أسود'], 5, 'top'],
        ['تيشيرت قطن بيسك', 'رجالي', 'صيفي', '35', '18', ['S', 'M', 'L', 'XL', 'XXL'], ['أبيض', 'أسود', 'رمادي'], 6, 'top'],
        ['قميص كتان', 'رجالي', 'صيفي', '90', '55', ['S', 'M', 'L', 'XL'], ['أبيض', 'بيج'], 4, 'sells'],
        ['بلوزة شيفون', 'نسائي', 'صيفي', '75', '42', ['S', 'M', 'L'], ['وردي', 'أسود'], 4, 'sells'],
        ['عباية مطرزة', 'نسائي', 'كل المواسم', '180', '110', ['52', '54', '56', '58'], ['أسود'], 3, 'sells'],
        ['بيجامة أطفال قطن', 'أطفال', 'كل المواسم', '45', '25', ['2', '4', '6', '8'], ['أزرق', 'وردي'], 4, 'sells'],
        ['كندرة رياضية', 'أحذية', 'كل المواسم', '140', '90', ['40', '41', '42', '43', '44'], ['أبيض', 'أسود'], 3, 'sells'],
        ['جاكيت جلد', 'رجالي', 'شتوي', '250', '160', ['M', 'L', 'XL'], ['أسود', 'بني'], 2, 'slow'],
        ['فستان سهرة', 'نسائي', 'صيفي', '220', '140', ['S', 'M', 'L'], ['أحمر', 'كحلي'], 2, 'slow'],
        ['شال صوف', 'إكسسوارات', 'شتوي', '35', '18', [], ['رمادي', 'كحلي'], 6, 'slow'],
    ];

    private const SUPPLIERS = ['مؤسسة الأناقة للألبسة', 'أبو رامي لتجارة الجملة', 'معرض الخليل للأحذية'];

    private Randomizer $rand;

    private CarbonImmutable $now;

    public function handle(
        AuthService $auth,
        ProductService $products,
        ProductVariantService $variants,
        PurchaseService $purchases,
        SaleService $sales,
        ClothingService $clothing,
    ): int {
        if (app()->environment('production')) {
            $this->error('Not on production.');

            return self::FAILURE;
        }

        $phone = (string) $this->option('phone');
        $staffPhone = substr($phone, 0, -1) . (((int) substr($phone, -1)) + 1) % 10;
        $password = (string) $this->option('password');

        $existing = User::query()->where('phone', $phone)->first();
        if ($existing) {
            if (!$this->option('fresh')) {
                $this->error("{$phone} already has a shop (#{$existing->store_id}). Use --fresh to replace it.");

                return self::FAILURE;
            }
            app(\App\Services\StoreDeletionService::class)->delete($existing->store, null);
            User::query()->where('phone', $staffPhone)->delete();
        }

        $this->rand = new Randomizer(new Mt19937(20261220));
        $this->now = CarbonImmutable::now();

        $owner = $auth->registerStore([
            'store_name' => self::STORE_NAME,
            'business_type' => Store::BUSINESS_CLOTHING,
            'owner_name' => 'أبو سامي',
            'owner_phone' => $phone,
            'password' => $password,
            'phone_verified' => true,
            'address' => 'غزة - الرمال، شارع الوحدة',
            'area' => 'غزة',
        ]);
        $store = $owner->store;
        $store->forceFill(['created_at' => $this->now->subDays(95)])->save();
        // The services audit who did what: the owner, or the employee at the till.
        \Illuminate\Support\Facades\Auth::setUser($owner);

        $staff = new User(['name' => 'سامي', 'phone' => $staffPhone, 'password' => $password]);
        $staff->store_id = $store->id;
        $staff->role = UserRole::EMPLOYEE;
        $staff->phone_verified_at = now();
        $staff->save();

        // ---- models, each size × colour its own row with the shop's own barcode ----
        $models = [];
        foreach (self::MODELS as $i => [$name, $category, $season, $sell, $cost, $sizes, $colors, $per, $kind]) {
            $root = $products->create($owner, [
                'name' => $name,
                'unit' => 'piece',
                'selling_price' => $sell,
                'cost_price' => $cost,
                'minimum_stock' => 1,
                'current_stock' => 0,
                'category' => $category,
                'season' => $season,
            ]);
            $rows = $variants->add($owner, $root, $sizes, $colors);
            $models[] = ['root' => $root, 'rows' => $rows->values()->all(), 'per' => $per, 'kind' => $kind, 'cost' => $cost, 'supplier' => self::SUPPLIERS[$category === 'أحذية' ? 2 : $i % 2]];
        }

        // ---- deliveries: the slow models came 80 days ago, the rest 60, the best sellers again 20 ----
        foreach ($models as $m) {
            $at = $this->now->subDays($m['kind'] === 'slow' ? 80 : 60)->setTime(11, 0);
            $this->deliver($purchases, $owner, $m, $at, fn(Product $p, int $n) => $m['per']);
        }
        foreach ($models as $mi => $m) {
            if ($m['kind'] !== 'top') {
                continue;
            }
            // The jeans' 32 blue is not re-ordered: it sells out (a size gap in the report).
            $this->deliver($purchases, $owner, $m, $this->now->subDays(20)->setTime(10, 30), fn(Product $p, int $n) => $mi === 0 && $p->size === '32' && $p->color === 'أزرق' ? 0 : 3);
        }

        // ---- six weeks of sales at the till (cash, a few on transfer, one on debt) ----
        $customers = [];
        foreach ([['أم محمد الشوا', '0599123401'], ['محمود الكحلوت', '0597345623'], ['رامي شعت', '0567789067']] as [$cname, $cphone]) {
            $customer = new Customer(['name' => $cname, 'phone' => $cphone, 'credit_limit' => '500.00']);
            $customer->forceFill(['store_id' => $store->id])->save();
            $customers[] = $customer;
        }

        $sellable = [];
        foreach ($models as $m) {
            if ($m['kind'] === 'slow') {
                continue;
            }
            foreach ($m['rows'] as $row) {
                // The best sellers come up three times as often; the jeans' 32 blue most of all.
                $weight = $m['kind'] === 'top' ? 3 : 1;
                if ($row->size === '32' && $row->color === 'أزرق') {
                    $weight = 8;
                }
                for ($w = 0; $w < $weight; $w++) {
                    $sellable[] = $row->id;
                }
            }
        }

        $count = 0;
        $debtDone = false;
        for ($day = 42; $day >= 1; $day--) {
            $date = $this->now->subDays($day);
            $todays = $this->rand->getInt(1, 4);
            for ($s = 0; $s < $todays; $s++) {
                $items = [];
                foreach (range(1, $this->rand->getInt(1, 2)) as $_) {
                    $id = $sellable[$this->rand->getInt(0, count($sellable) - 1)];
                    $product = Product::query()->find($id);
                    if ($product === null || Money::compare($product->current_stock, '1') < 0 || isset($items[$id])) {
                        continue;
                    }
                    $items[$id] = ['product_id' => $id, 'quantity' => '1'];
                }
                if ($items === []) {
                    continue;
                }
                $total = Money::sum(array_map(fn($line) => Product::query()->find($line['product_id'])->selling_price, $items));
                $onDebt = !$debtDone && $day === 9;
                $data = [
                    'items' => array_values($items),
                    'paid_amount' => $onDebt ? '0' : $total,
                    'payment_method' => $onDebt ? null : 'cash',
                    'customer_id' => $onDebt ? $customers[0]->id : null,
                ];
                $seller = $this->rand->getInt(0, 3) === 0 ? $staff : $owner;
                \Illuminate\Support\Facades\Auth::setUser($seller);
                $result = $sales->create($seller, $data);
                \Illuminate\Support\Facades\Auth::setUser($owner);
                $debtDone = $debtDone || $onDebt;
                $this->backdate('invoice', $result['invoice']->id, 'invoices', $date->setTime($this->rand->getInt(10, 21), $this->rand->getInt(0, 59)));
                $count++;
            }
        }

        // ---- the linen shirt is on a 20% sale ----
        $shirt = $models[2];
        $clothing->markdown($owner, 20, array_map(fn(Product $p) => $p->id, $shirt['rows']));

        $this->info("Clothing trial shop #{$store->id} «" . self::STORE_NAME . '» ready.');
        $this->line('  models: ' . count($models) . ', rows: ' . Product::query()->forStore($store->id)->count() . ", sales: {$count}");
        $this->line("  owner: {$phone}   employee: {$staffPhone}   password: the --password option (default in this command)");

        return self::SUCCESS;
    }

    /** One delivery of a model from its supplier, [pieces] per row, dated [at]. */
    private function deliver(PurchaseService $purchases, User $owner, array $m, CarbonImmutable $at, \Closure $pieces): void
    {
        $lines = [];
        foreach ($m['rows'] as $n => $row) {
            $qty = $pieces($row, $n);
            if ($qty > 0) {
                $lines[] = ['product_id' => $row->id, 'cartons' => $qty, 'pack_size' => 1, 'buy_price' => $m['cost']];
            }
        }
        if ($lines === []) {
            return;
        }
        $total = '0';
        foreach ($lines as $line) {
            $total = bcadd($total, bcmul($line['buy_price'], (string) $line['cartons'], 2), 2);
        }
        $invoice = $purchases->record($owner, [
            'supplier_name' => $m['supplier'],
            'lines' => $lines,
            // Most of it paid on the spot; the rest stays on the supplier's account.
            'paid_amount' => bcmul($total, '0.7', 2),
        ], $at);
        $this->backdate('purchase_invoice', $invoice->id, 'purchase_invoices', $at);
        // A model is added to the shop when its first delivery comes in.
        $stamp = $at->utc()->format('Y-m-d H:i:s');
        DB::table('products')->whereIn('id', array_column($lines, 'product_id'))->where('created_at', '>', $stamp)
            ->update(['created_at' => $stamp]);
    }

    /** Moves a document, its stock movements and (for a sale) its lines and debt back to [at]. */
    private function backdate(string $reference, int $id, string $table, CarbonImmutable $at): void
    {
        $stamp = $at->utc()->format('Y-m-d H:i:s');
        DB::table($table)->where('id', $id)->update(['created_at' => $stamp, 'updated_at' => $stamp]);
        DB::table('stock_movements')->where('reference_type', $reference)->where('reference_id', $id)->update(['created_at' => $stamp]);
        if ($reference === 'invoice') {
            DB::table('invoice_items')->where('invoice_id', $id)->update(['created_at' => $stamp, 'updated_at' => $stamp]);
            DB::table('debts')->where('invoice_id', $id)->update(['created_at' => $stamp, 'updated_at' => $stamp]);
        }
    }
}
