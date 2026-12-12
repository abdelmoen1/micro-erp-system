<?php

namespace App\Http\Resources;

use App\Support\Money;
use App\Support\Quantity;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** US-0601: one return, with how its value was split between the debt and a cash refund. */
class SaleReturnResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'invoice_id' => $this->invoice_id,
            'customer' => $this->whenLoaded('customer', fn() => $this->customer ? ['id' => $this->customer->id, 'name' => $this->customer->name] : null),
            'total_amount' => Money::of($this->total_amount),
            'debt_reduction' => Money::of($this->debt_reduction),
            // Paid by the customer's credit, so it went back to that credit, not out of the till.
            'credit_restored' => Money::of($this->credit_restored),
            'refund_amount' => Money::of($this->refund_amount),
            'reason' => $this->reason,
            'created_by' => $this->whenLoaded('creator', fn() => $this->creator?->name),
            'created_at' => $this->created_at,
            'status' => $this->voided_at ? 'voided' : 'active',
            'voided_at' => $this->voided_at,
            'voided_by_name' => $this->whenLoaded('voider', fn() => $this->voider?->name),
            'void_reason' => $this->void_reason,
            'items' => $this->whenLoaded('items', fn() => $this->items->map(fn($item) => [
                'invoice_item_id' => $item->invoice_item_id,
                'product_id' => $item->product_id,
                'item_name' => $item->invoiceItem?->item_name,
                'unit' => $item->invoiceItem?->unit ?? Quantity::UNIT_PIECE,
                'quantity' => Quantity::format($item->quantity, $item->invoiceItem?->unit),
                'unit_price' => Money::of($item->unit_price),
                'total' => Money::of($item->total),
                'damaged' => (bool) $item->damaged,
            ])->values()),
        ];
    }
}
