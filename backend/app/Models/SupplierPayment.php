<?php

namespace App\Models;

use App\Models\Concerns\Voidable;
use App\Traits\BelongsToStore;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SupplierPayment extends Model
{
    use BelongsToStore;
    use Voidable;

    protected $fillable = ['store_id', 'supplier_id', 'purchase_invoice_id', 'product_id', 'amount', 'method',
        'receiving_account_id', 'account_snapshot_name', 'account_snapshot_identifier', 'created_by'];

    protected function casts(): array
    {
        return ['amount' => 'decimal:2'];
    }

    public function product(): BelongsTo
    {
        return $this->belongsTo(Product::class);
    }

    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function supplier(): BelongsTo
    {
        return $this->belongsTo(Supplier::class);
    }
}
