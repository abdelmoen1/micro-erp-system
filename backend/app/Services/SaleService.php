<?php

namespace App\Services;

use App\Enums\InvoiceSource;
use App\Enums\UserRole;
use App\Exceptions\ApiException;
use App\Models\Customer;
use App\Models\Debt;
use App\Models\Invoice;
use App\Models\Payment;
use App\Models\Product;
use App\Models\ReceivingAccount;
use App\Models\StockMovement;
use App\Models\User;
use App\Support\BusinessClock;
use App\Support\Money;
use App\Support\OfflineSale;
use App\Support\Pack;
use App\Support\Quantity;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * The one sale path (US-0501, US-0502) and its only correction, the void (US-0503).
 *
 * A sale is one transaction: invoice, product-linked lines priced from the database, `sale` stock
 * movements, the debt for any unpaid remainder, and the audit entry. Rows are locked in a fixed
 * order (customer, then products by id) so concurrent sales cannot deadlock or overspend a
 * credit limit.
 */
class SaleService
{
    public const FLAG_NEGATIVE_STOCK = 'NEGATIVE_STOCK';

    // Offline sales only (doc 16 §4): recorded, then reviewed by a manager.
    public const FLAG_CREDIT_LIMIT_EXCEEDED = 'CREDIT_LIMIT_EXCEEDED';

    public const FLAG_PRICE_CHANGED = 'PRICE_CHANGED';

    public const FLAG_PRODUCT_INACTIVE = 'PRODUCT_INACTIVE';

    public const FLAG_CUSTOMER_INACTIVE = 'CUSTOMER_INACTIVE';

    public function __construct(
        private readonly StockService $stock,
        private readonly AuditService $audit,
        private readonly CustomerCreditService $credits,
    ) {}

    /**
     * @param array{customer_id?: ?int, items: list<array{product_id: int, quantity: int|float|string}>,
     *     paid_amount: int|float|string, payment_method?: ?string, due_date?: ?string, notes?: ?string,
     *     confirm_over_limit?: bool} $data validated input; a line's `unit_price` is the price the
     *     cashier set for this sale, otherwise the product's price is used
     * @return array{invoice: Invoice, warnings: list<array<string, mixed>>}
     */
    public function create(User $actor, array $data, ?OfflineSale $offline = null, ?array $reservedLines = null): array
    {
        return DB::transaction(function () use ($actor, $data, $offline, $reservedLines) {
            // Offline (doc 16 §4): what no longer matches the server is a review flag, not a refusal.
            $warnings = [];

            $customer = $this->lockCustomer($actor, $data['customer_id'] ?? null, $offline !== null, $warnings);
            $reservedProducts = $reservedLines === null
                ? []
                : array_values(array_unique(array_map(
                    fn(array $line) => (int) $line['product_id'],
                    $reservedLines,
                )));
            $products = $this->lockProducts($actor, $data['items'], $offline !== null, $warnings, $reservedProducts);

            $priceEdits = [];
            $lines = $this->priceLines($data['items'], $products, $offline, $warnings, $priceEdits, $reservedLines);
            $subtotal = Money::sum(array_column($lines, 'total'));
            $discount = Money::of($data['discount_amount'] ?? 0);

            // The discount rounds a total down; it never takes the whole sale.
            if (Money::isPositive($discount) && Money::compare($discount, $subtotal) >= 0) {
                throw ValidationException::withMessages(['discount_amount' => ["الخصم يجب أن يكون أقل من مجموع الفاتورة ({$subtotal})."]]);
            }

            $total = Money::sub($subtotal, $discount);
            $paid = Money::of($data['paid_amount']);
            $debtAmount = Money::sub($total, $paid);

            $this->validatePayment($actor, $data, $customer, $total, $paid, $debtAmount, $offline);

            $override = Money::isPositive($debtAmount)
                ? $this->creditLimit($actor, $customer, $debtAmount, (bool) ($data['confirm_over_limit'] ?? false), $offline, $warnings)
                : null;

            // The store's account a transfer went to (the app requires it; older apps send none).
            $account = Money::isPositive($paid)
                ? ReceivingAccount::forTransfer(
                    $actor->store_id,
                    $data['payment_method'] ?? null,
                    isset($data['receiving_account_id']) ? (int) $data['receiving_account_id'] : null,
                    lenient: $offline !== null,
                )
                : null;

            $invoice = new Invoice([
                'store_id' => $actor->store_id,
                'customer_id' => $customer?->id,
                'total_amount' => $total,
                'discount_amount' => $discount,
                'paid_amount' => $paid,
                'status' => Invoice::STATUS_ACTIVE,
                'has_debt' => Money::isPositive($debtAmount),
                'payment_method' => Money::isPositive($paid) ? $data['payment_method'] : null,
                'receiving_account_id' => $account?->id,
                'account_snapshot_name' => $account?->account_name,
                'account_snapshot_identifier' => $account?->account_identifier,
                'source' => InvoiceSource::SALE,
                'notes' => $data['notes'] ?? null,
                'created_by' => $actor->id,
                'synced_at' => $offline ? now() : null,
                'device_id' => $offline?->deviceId,
            ]);

            // BR-08: an offline sale counts on the day it happened, not the day it arrived.
            if ($offline) {
                $invoice->created_at = $offline->occurredAt;
            }

            $invoice->save();

            foreach ($lines as $line) {
                $product = $line['product'];

                $invoice->items()->create([
                    'product_id' => $product->id,
                    'item_name' => $line['item_name'],
                    'unit' => $line['unit'],
                    'quantity' => $line['quantity'],
                    // Snapshot: this line's quantity and unit price are per carton of this size.
                    'pack_size' => $line['pack_size'],
                    'unit_price' => $line['unit_price'],
                    // Cost per piece (or kg) when sold, so the day's profit keeps today's cost.
                    'unit_cost' => $product->cost_price === null ? null : Money::of($product->cost_price),
                    'total' => $line['total'],
                ]);

                // D-27: a shortfall does not block the sale; it is flagged for the manager's review.
                // Stock is in pieces: a carton line takes quantity × pack_size of them.
                $movement = $this->stock->move(
                    $product,
                    StockMovement::TYPE_SALE,
                    Quantity::negate($line['base_quantity']),
                    $actor,
                    referenceType: 'invoice',
                    referenceId: $invoice->id,
                    allowNegative: true,
                    reservationId: $line['reservation_id'],
                );

                if (Quantity::isNegative($movement->balance_after)) {
                    $warnings[] = [
                        'code' => self::FLAG_NEGATIVE_STOCK,
                        'product_id' => $product->id,
                        'name' => $product->name,
                        'balance_after' => Quantity::format($movement->balance_after, $product->unit),
                    ];
                }
            }

            $debt = null;

            if (Money::isPositive($debtAmount)) {
                $debt = Debt::create([
                    'store_id' => $actor->store_id,
                    'invoice_id' => $invoice->id,
                    'customer_id' => $customer->id,
                    'amount' => $debtAmount,
                    'remaining_amount' => $debtAmount,
                    'status' => 'unpaid',
                    'due_date' => $data['due_date'] ?? null,
                ]);
                // Credit the customer left with the shop pays the new debt first.
                $this->credits->apply($actor, $actor->store_id, $customer->id);
            }

            $this->audit->record('sale.created', $invoice, [
                'customer_id' => $customer?->id,
                'total_amount' => $total,
                'discount_amount' => $discount,
                'paid_amount' => $paid,
                'debt_id' => $debt?->id,
                'debt_amount' => $debt ? $debtAmount : '0.00',
                'flags' => array_values(array_unique(array_column($warnings, 'code'))),
                'negative_stock_products' => array_column(
                    array_filter($warnings, fn(array $w) => $w['code'] === self::FLAG_NEGATIVE_STOCK),
                    'product_id',
                ),
            ] + ($priceEdits !== [] ? ['price_edits' => $priceEdits] : []) + ($offline ? [
                'offline' => true,
                'device_id' => $offline->deviceId,
                'occurred_at' => $offline->occurredAt->toIso8601String(),
            ] : []), $actor);

            if ($override !== null) {
                $this->audit->record('sale.credit_limit_overridden', $invoice, $override + [
                    'customer_id' => $customer->id,
                ] + ($offline ? ['offline' => true] : []), $actor);
            }

            return [
                'invoice' => $invoice->load(['customer', 'items', 'debt.payments', 'creator', 'voider']),
                'warnings' => $warnings,
            ];
        });
    }

    /**
     * US-0503 (D-06): Owner / Manager void with a reason. Restores exactly the stock the sale took
     * (its `sale` movements), cancels the debt, keeps every row, and audits. A second void of the
     * same invoice is a 409, so stock and debt are reversed once.
     */
    public function void(User $actor, Invoice $invoice, string $reason): Invoice
    {
        return DB::transaction(function () use ($actor, $invoice, $reason) {
            $locked = Invoice::query()
                ->forStore($actor->store_id)
                ->whereKey($invoice->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($locked->isVoided()) {
                throw ApiException::conflict('INVOICE_ALREADY_VOIDED', 'هذه الفاتورة ملغاة مسبقًا.');
            }

            if ($locked->source !== InvoiceSource::SALE) {
                throw ApiException::conflict('INVOICE_NOT_VOIDABLE', 'هذا السجل دين افتتاحي وليس عملية بيع، ولا يمكن إلغاؤه.');
            }

            $debt = Debt::query()->where('invoice_id', $locked->id)->lockForUpdate()->first();

            if ($debt && $debt->payments()->where('is_reversed', false)->where('method', '<>', Payment::METHOD_CREDIT)->exists()) {
                throw ApiException::conflict(
                    'INVOICE_HAS_PAYMENTS',
                    'لا يمكن إلغاء الفاتورة لأن على دينها دفعات قائمة. اعكس الدفعات أولًا.'
                );
            }

            if ($locked->items()->where('returned_quantity', '>', 0)->exists()) {
                throw ApiException::conflict('INVOICE_HAS_RETURNS', 'لا يمكن إلغاء الفاتورة لأن عليها مرتجعات.');
            }

            $restored = $this->restoreStock($actor, $locked);

            if ($debt) {
                // What the customer's credit paid on this debt goes back to their credit.
                $this->credits->release($actor, $debt, 'إلغاء الفاتورة: رجع لرصيد الزبون');
                $debt->update([
                    'status' => Debt::STATUS_CANCELLED,
                    'remaining_amount' => '0.00',
                ]);
                // Credit given back pays any other open debt of the customer.
                $this->credits->apply($actor, $debt->store_id, $debt->customer_id);
            }

            $locked->update([
                'status' => Invoice::STATUS_VOIDED,
                'voided_at' => now(),
                'voided_by' => $actor->id,
                'void_reason' => $reason,
            ]);

            $this->audit->record('sale.voided', $locked, [
                'reason' => $reason,
                'total_amount' => Money::of($locked->total_amount),
                'paid_amount' => Money::of($locked->paid_amount),
                'debt_id' => $debt?->id,
                'debt_amount_cancelled' => $debt ? Money::of($debt->amount) : '0.00',
                'stock_restored' => $restored,
            ], $actor);

            return $locked->load(['customer', 'items', 'debt.payments', 'creator', 'voider']);
        });
    }

    private function lockCustomer(User $actor, ?int $customerId, bool $offline, array &$warnings): ?Customer
    {
        if ($customerId === null) {
            return null;
        }

        // The request already checked the customer belongs to the store; the lock serializes
        // credit sales of one customer so two tills cannot both pass the limit check.
        $customer = Customer::query()
            ->where('store_id', $actor->store_id)
            ->whereKey($customerId)
            ->lockForUpdate()
            ->firstOrFail();

        // US-0301 AC4: an inactive customer is never offered for a new sale. Offline, the phone did
        // not know yet: the sale happened, so it is recorded and flagged.
        if (!$customer->isActive() && $offline) {
            $warnings[] = ['code' => self::FLAG_CUSTOMER_INACTIVE, 'customer_id' => $customer->id, 'name' => $customer->name];
        } elseif (!$customer->isActive()) {
            throw ValidationException::withMessages(['customer_id' => ['هذا العميل موقوف ولا يمكن البيع له. أعد تفعيله أولًا.']]);
        }

        return $customer;
    }

    /** @return Collection<int, Product> keyed by id, locked in id order */
    private function lockProducts(
        User $actor,
        array $items,
        bool $offline,
        array &$warnings,
        array $reservedProducts = [],
    ): Collection
    {
        $ids = collect($items)->pluck('product_id')->map(fn($id) => (int) $id)->unique()->sort()->values();

        $products = Product::query()
            ->forStore($actor->store_id)
            ->whereIn('id', $ids)
            ->orderBy('id')
            ->lockForUpdate()
            ->get()
            ->keyBy('id');

        $errors = [];

        foreach ($items as $index => $item) {
            $product = $products->get((int) $item['product_id']);

            if (!$product) {
                // Another store's product is reported exactly like an unknown one (05 §2: no leak).
                $errors["items.{$index}.product_id"] = ['المنتج غير موجود في متجرك.'];
            } elseif (!$product->isActive() && $offline) {
                $warnings[] = ['code' => self::FLAG_PRODUCT_INACTIVE, 'product_id' => $product->id, 'name' => $product->name];
            } elseif (!$product->isActive() && !in_array($product->id, $reservedProducts, true)) {
                $errors["items.{$index}.product_id"] = ['هذا المنتج موقوف ولا يمكن بيعه.'];
            }
        }

        if ($errors !== []) {
            throw ValidationException::withMessages($errors);
        }

        return $products;
    }

    /**
     * Prices come from products.selling_price (US-0501 AC1) unless the cashier set a line's price for
     * this sale (`unit_price`); line total is rounded half-up. An offline sale without a set price
     * keeps the price the cashier charged (doc 16 decision A) and flags a difference.
     *
     * @param list<array<string, mixed>> $priceEdits filled with each line whose price was set by hand
     */
    private function priceLines(
        array $items,
        Collection $products,
        ?OfflineSale $offline,
        array &$warnings,
        array &$priceEdits,
        ?array $reservedLines = null,
    ): array {
        $lines = [];
        $errors = [];

        foreach ($items as $index => $item) {
            $product = $products->get((int) $item['product_id']);
            $reservedLine = $reservedLines[$index] ?? null;
            $quantity = Quantity::of((string) $item['quantity']);
            $byPack = ($item['sale_unit'] ?? null) === Pack::SALE_UNIT;

            if ($byPack && !$product->hasPack() && $reservedLine === null) {
                $errors["items.{$index}.sale_unit"] = ['هذا المنتج لا يُباع بالكرتونة.'];

                continue;
            }

            // A carton line counts whole cartons; otherwise the product's own unit decides.
            $unit = $reservedLine['unit'] ?? $product->unit;
            if (!Quantity::fitsUnit($quantity, $byPack ? Quantity::UNIT_PIECE : $unit)) {
                $errors["items.{$index}.quantity"] = [$byPack ? 'الكرتونة تُباع كاملة؛ أدخل عددًا صحيحًا من الكراتين.' : 'هذا المنتج يباع بالقطعة؛ أدخل عددًا صحيحًا.'];

                continue;
            }

            // The price of the unit actually sold: per carton for a carton line, never per piece.
            $unitPrice = Money::of($byPack ? $product->pack_price : $product->selling_price);
            $packSize = $reservedLine !== null
                ? $reservedLine['pack_size']
                : ($byPack ? (int) $product->pack_size : null);
            $setPrice = isset($item['unit_price']) ? Money::of((string) $item['unit_price']) : null;
            $charged = $setPrice === null ? $offline?->chargedPrice($product->id, $item['sale_unit'] ?? null) : null;

            if ($setPrice !== null) {
                // Changed at the till on purpose: charged as set, never a review flag.
                if ($reservedLine === null && Money::compare($setPrice, $unitPrice) !== 0) {
                    $priceEdits[] = [
                        'product_id' => $product->id,
                        'sale_unit' => $byPack ? Pack::SALE_UNIT : null,
                        'list_price' => $unitPrice,
                        'charged' => $setPrice,
                    ];
                }
                $unitPrice = $setPrice;
            } elseif ($charged !== null && Money::compare($charged, $unitPrice) !== 0) {
                $warnings[] = [
                    'code' => self::FLAG_PRICE_CHANGED,
                    'product_id' => $product->id,
                    'name' => $product->name,
                    'charged' => $charged,
                    'current' => $unitPrice,
                ];
                $unitPrice = $charged;
            }

            $lines[] = [
                'product' => $product,
                'item_name' => $reservedLine['item_name'] ?? $product->name,
                'unit' => $unit,
                'quantity' => $quantity,
                'pack_size' => $packSize,
                'base_quantity' => $reservedLine['base_quantity'] ?? Pack::baseQuantity($quantity, $packSize),
                'reservation_id' => $reservedLine['reservation_id'] ?? null,
                'unit_price' => $unitPrice,
                'total' => Money::times($unitPrice, $quantity),
            ];
        }

        if ($errors !== []) {
            throw ValidationException::withMessages($errors);
        }

        return $lines;
    }

    private function validatePayment(
        User $actor,
        array $data,
        ?Customer $customer,
        string $total,
        string $paid,
        string $debtAmount,
        ?OfflineSale $offline,
    ): void {
        $errors = [];

        if (Money::compare($paid, $total) > 0) {
            $errors['paid_amount'] = ["المبلغ المدفوع أكبر من إجمالي الفاتورة ({$total})."];
        }

        if (Money::isPositive($paid) && empty($data['payment_method'])) {
            $errors['payment_method'] = ['يجب تحديد طريقة الدفع.'];
        }

        if (Money::isPositive($debtAmount)) {
            // D-07: only a fully paid sale may be a walk-in sale.
            if (!$customer) {
                $errors['customer_id'] = ['يجب اختيار العميل عند البيع بالدين أو الدفع الجزئي.'];
            }

            $dueDate = $data['due_date'] ?? null;
            // An offline due date was chosen on the day of the sale, not the day it synced.
            $clock = BusinessClock::forStore($actor->store);
            $today = $offline
                ? $offline->occurredAt->setTimezone($clock->timezone())->toDateString()
                : $clock->now()->toDateString();

            if ($dueDate !== null && $dueDate < $today) {
                $errors['due_date'] = ['تاريخ الاستحقاق لا يمكن أن يكون في الماضي.'];
            }
        } elseif (($data['due_date'] ?? null) !== null) {
            $errors['due_date'] = ['تاريخ الاستحقاق يُحدد فقط عندما يبقى دين على الفاتورة.'];
        }

        if ($errors !== []) {
            throw ValidationException::withMessages($errors);
        }
    }

    /**
     * Offline (D-03): the sale already happened, so a limit the phone could not see is a review
     * flag. An owner / manager override confirmed on the phone is audited exactly as online.
     *
     * @return array<string, mixed>|null
     */
    private function creditLimit(User $actor, Customer $customer, string $debtAmount, bool $confirmed, ?OfflineSale $offline, array &$warnings): ?array
    {
        if (!$offline) {
            return $this->checkCreditLimit($actor, $customer, $debtAmount, $confirmed);
        }

        try {
            return $this->checkCreditLimit($actor, $customer, $debtAmount, $confirmed);
        } catch (ApiException $e) {
            $details = $e->details;
            unset($details['can_override']);
            $warnings[] = ['code' => self::FLAG_CREDIT_LIMIT_EXCEEDED, 'customer_id' => $customer->id, 'name' => $customer->name] + $details;

            return null;
        }
    }

    /**
     * D-26 as approved: over the limit, an Employee is refused; an Owner / Manager must confirm
     * (`confirm_over_limit=true`), and the override is audited with the sale.
     *
     * @return array<string, mixed>|null the confirmed override's facts, or null when within the limit
     */
    private function checkCreditLimit(User $actor, Customer $customer, string $debtAmount, bool $confirmed): ?array
    {
        if ($customer->credit_limit === null) {
            return null;
        }

        $outstanding = Money::sum(
            Debt::query()
                ->where('store_id', $actor->store_id)
                ->where('customer_id', $customer->id)
                ->where('remaining_amount', '>', 0)
                ->pluck('remaining_amount')
        );
        $after = Money::add($outstanding, $debtAmount);

        if (Money::compare($after, $customer->credit_limit) <= 0) {
            return null;
        }

        $details = [
            'credit_limit' => Money::of($customer->credit_limit),
            'outstanding' => $outstanding,
            'new_debt' => $debtAmount,
            'balance_after' => $after,
            'can_override' => $actor->hasRole(UserRole::OWNER, UserRole::MANAGER),
        ];
        $message = "تتجاوز هذه العملية سقف دين العميل ({$details['credit_limit']}): الرصيد الحالي {$outstanding} والدين الجديد {$debtAmount}.";

        if (!$details['can_override']) {
            throw ApiException::businessRule('CREDIT_LIMIT_EXCEEDED', $message, ['customer_id' => [$message]], $details);
        }

        if (!$confirmed) {
            throw ApiException::businessRule(
                'CREDIT_LIMIT_CONFIRMATION_REQUIRED',
                $message . ' أكّد التجاوز للمتابعة.',
                ['confirm_over_limit' => [$message]],
                $details,
            );
        }

        unset($details['can_override']);

        return $details;
    }

    /** @return list<array{product_id: int, quantity: string}> what was put back on the shelf */
    private function restoreStock(User $actor, Invoice $invoice): array
    {
        $taken = StockMovement::query()
            ->where('store_id', $actor->store_id)
            ->where('reference_type', 'invoice')
            ->where('reference_id', $invoice->id)
            ->where('type', StockMovement::TYPE_SALE)
            ->orderBy('product_id')
            ->get()
            ->groupBy('product_id');

        $restored = [];

        foreach ($taken as $productId => $movements) {
            $quantity = Quantity::negate(
                $movements->reduce(fn(string $sum, StockMovement $m) => Quantity::add($sum, $m->quantity), '0')
            );
            $product = Product::query()->forStore($actor->store_id)->findOrFail($productId);

            $this->stock->move(
                $product,
                StockMovement::TYPE_SALE_VOID,
                $quantity,
                $actor,
                referenceType: 'invoice',
                referenceId: $invoice->id,
            );

            $restored[] = ['product_id' => (int) $productId, 'quantity' => Quantity::format($quantity, $product->unit)];
        }

        return $restored;
    }
}
