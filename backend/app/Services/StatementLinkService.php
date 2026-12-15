<?php

namespace App\Services;

use App\Enums\InvoiceSource;
use App\Models\Customer;
use App\Models\Debt;
use App\Models\InvoiceItem;
use App\Models\User;
use App\Support\BusinessClock;
use App\Support\Money;
use App\Support\PhoneNumber;
use App\Support\Quantity;
use App\Support\Pack;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/**
 * A customer's public debt statement: a link the shop sends by SMS or WhatsApp from its own phone
 * (the owner presses Send; nothing is sent from here) that opens /s/{token} on the website without
 * signing in.
 *
 * The link is permanent: one per customer, and the page is built when it is opened, so every sale on
 * credit, old debt and repayment shows on it at once. Sending again sends the same link (a customer
 * who lost it gets it back). The token is 43 random letters and digits (≈256 bits) and says nothing
 * about the customer. The database finds it by its SHA-256 only; the token itself is stored
 * encrypted so the same link can be sent again. Renewing replaces it (the old link stops at once);
 * stopping removes it.
 *
 * The page shows only what the customer already knows from the counter: the shop's name, their
 * name, what they owe in total, and each open invoice with its lines. No phone numbers, notes,
 * sellers or internal ids other than the invoice number printed on the receipt.
 */
class StatementLinkService
{
    public const TOKEN_LENGTH = 43;

    public function __construct(private readonly AuditService $audit) {}

    /** What the shop's app needs to send the link: the URL, the total and the WhatsApp number. */
    public function link(Customer $customer): array
    {
        $token = $customer->statement_token;
        $local = PhoneNumber::normalize($customer->phone);

        return [
            'active' => $token !== null,
            'url' => $token === null ? null : self::url($token),
            'issued_at' => $customer->statement_link_issued_at?->toISOString(),
            'total_due' => Money::sum($this->openDebts($customer)->pluck('remaining_amount')),
            // International digits for wa.me (059… → 97059…), or null when the saved number is not a mobile.
            'whatsapp_phone' => $local === null ? null : ltrim(PhoneNumber::international($local), '+'),
            // The local mobile number (059…) for an SMS from the shop's phone, or null.
            'sms_phone' => $local,
        ];
    }

    /** The current link, or a new one when there is none or [renew] asks to replace it. */
    public function issue(Customer $customer, User $actor, bool $renew = false): array
    {
        if ($customer->statement_token !== null && !$renew) {
            return $this->link($customer);
        }

        DB::transaction(function () use ($customer, $actor) {
            $renewing = $customer->statement_token !== null;
            $token = Str::random(self::TOKEN_LENGTH);
            $customer->forceFill([
                'statement_token_hash' => self::hash($token),
                'statement_token' => $token,
                'statement_link_issued_at' => now(),
            ])->save();
            $this->audit->record($renewing ? 'customer.statement_link.renewed' : 'customer.statement_link.created', $customer, [], $actor);
        });

        return $this->link($customer);
    }

    /** Stops the link: anyone opening it from now on sees «الرابط غير صالح». */
    public function revoke(Customer $customer, User $actor): array
    {
        if ($customer->statement_token_hash !== null) {
            DB::transaction(function () use ($customer, $actor) {
                $customer->forceFill([
                    'statement_token_hash' => null,
                    'statement_token' => null,
                    'statement_link_issued_at' => null,
                ])->save();
                $this->audit->record('customer.statement_link.revoked', $customer, [], $actor);
            });
        }

        return $this->link($customer);
    }

    /** The customer behind a token, or null: malformed, stopped, renewed, deleted or a suspended shop. */
    public function find(string $token): ?Customer
    {
        if (!preg_match('/^[A-Za-z0-9]{' . self::TOKEN_LENGTH . '}$/', $token)) {
            return null;
        }

        $customer = Customer::query()
            ->where('statement_token_hash', self::hash($token))
            ->with('store')
            ->first();

        if (!$customer || !$customer->store || $customer->store->isSuspended()) {
            return null;
        }

        return $customer;
    }

    /** The public page: the total owed and every invoice with something left on it, newest first. */
    public function statement(Customer $customer): array
    {
        $today = BusinessClock::forStore($customer->store)->now()->toDateString();
        $debts = $this->openDebts($customer)->load(['invoice.items', 'payments']);

        return [
            'store' => ['name' => $customer->store->name],
            'customer' => ['name' => $customer->name],
            'total_due' => Money::sum($debts->pluck('remaining_amount')),
            'currency' => 'ILS',
            'generated_at' => now()->toISOString(),
            'invoices' => $debts->map(fn(Debt $debt) => $this->invoice($debt, $today))->values()->all(),
        ];
    }

    public static function url(string $token): string
    {
        return config('hisbah.web_url') . '/s/' . $token;
    }

    private static function hash(string $token): string
    {
        return hash('sha256', $token);
    }

    /** @return \Illuminate\Database\Eloquent\Collection<int, Debt> */
    private function openDebts(Customer $customer)
    {
        return Debt::query()
            ->where('store_id', $customer->store_id)
            ->where('customer_id', $customer->id)
            ->where('status', '<>', Debt::STATUS_CANCELLED)
            ->where('remaining_amount', '>', 0)
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->get();
    }

    private function invoice(Debt $debt, string $today): array
    {
        $invoice = $debt->invoice;
        $opening = $invoice === null || $invoice->source === InvoiceSource::OPENING_DEBT;
        $total = Money::of($invoice?->total_amount ?? $debt->amount);
        $discount = Money::of($invoice?->discount_amount ?? 0);
        $paidAtSale = Money::of($invoice?->paid_amount ?? 0);
        $paidLater = Money::sum($debt->payments->where('is_reversed', false)->pluck('amount'));
        $due = $debt->due_date?->toDateString();

        return [
            'number' => $invoice?->id,
            'kind' => $opening ? 'opening_debt' : 'sale',
            'date' => ($invoice?->created_at ?? $debt->created_at)?->toISOString(),
            // An old debt from before Hisbah: the day it started, when the shop wrote it down.
            'originated_on' => $debt->originated_on?->toDateString(),
            'due_date' => $due,
            'overdue' => $due !== null && $due < $today,
            'subtotal_amount' => Money::add($total, $discount),
            'discount_amount' => $discount,
            'total_amount' => $total,
            'paid_at_sale' => $paidAtSale,
            'paid_later' => $paidLater,
            'paid_amount' => Money::add($paidAtSale, $paidLater),
            'returned_amount' => Money::of($debt->return_credit),
            'remaining_amount' => Money::of($debt->remaining_amount),
            'items' => $opening ? [] : $invoice->items->map(fn(InvoiceItem $item) => [
                'name' => $item->item_name,
                'unit' => $item->unit,
                'sale_unit' => $item->isPack() ? Pack::SALE_UNIT : $item->unit,
                'pack_size' => $item->pack_size,
                'quantity' => Quantity::format($item->quantity, $item->unit),
                'base_quantity' => Quantity::format($item->baseQuantity((string) $item->quantity), $item->unit),
                'returned_quantity' => Quantity::format($item->returned_quantity, $item->unit),
                'unit_price' => Money::of($item->unit_price),
                'line_total' => Money::of($item->total),
            ])->values()->all(),
        ];
    }
}
