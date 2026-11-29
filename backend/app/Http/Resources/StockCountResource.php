<?php

namespace App\Http\Resources;

use App\Models\StockCountLine;
use App\Support\Money;
use App\Support\Quantity;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** A full shop count; money is a 2-decimal string, quantities are in each product's unit. */
class StockCountResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'kind' => $this->kind,
            'status' => $this->status,
            'gap_since' => $this->gap_since?->format('Y-m-d'),
            'goods_done' => $this->goods_done_at !== null,
            'debts_done' => $this->debts_done_at !== null,
            'settlement' => $this->settlement,
            'sales_date' => $this->sales_date?->format('Y-m-d'),
            'invoice_id' => $this->invoice_id,
            'sold_value' => $this->sold_value === null ? null : Money::of($this->sold_value),
            'created_by' => $this->created_by,
            'created_at' => $this->created_at,
            'closed_at' => $this->closed_at,
        ];
    }

    /** One counted product: the stock before, what was on the shelf, the change and its value. */
    public static function line(StockCountLine $line): array
    {
        $product = $line->product;
        $unit = $product?->unit;
        $moved = Quantity::isNegative($line->difference) ? Quantity::negate($line->difference) : $line->difference;

        return [
            'product_id' => $line->product_id,
            'name' => $product?->name,
            'unit' => $unit,
            'stock_before' => Quantity::format($line->stock_before, $unit),
            'counted' => Quantity::format($line->counted, $unit),
            'difference' => Quantity::format($line->difference, $unit),
            // At today's selling price (the gap's sale uses the same price).
            'value' => $product ? Money::times($product->selling_price, $moved) : '0.00',
            'treatment' => $line->treatment,
            'counted_at' => $line->updated_at,
        ];
    }
}
