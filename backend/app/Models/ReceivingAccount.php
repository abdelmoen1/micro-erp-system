<?php

namespace App\Models;

use App\Traits\BelongsToStore;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Validation\ValidationException;

class ReceivingAccount extends Model
{
    use BelongsToStore, SoftDeletes;

    protected $fillable = [
        'store_id', 'provider', 'account_name', 'account_identifier', 'opening_balance',
        'active', 'created_by', 'updated_by',
    ];

    protected function casts(): array
    {
        return [
            'active' => 'boolean',
            'opening_balance' => 'decimal:2',
            'deleted_at' => 'datetime',
        ];
    }

    /**
     * The store's active account a transfer of `$method` went to (a sale or a debt repayment).
     * Cash never names one. A wrong account is refused, except for a sale made offline earlier,
     * which is recorded without it rather than lost.
     */
    public static function forTransfer(int $storeId, ?string $method, ?int $id, bool $lenient = false): ?self
    {
        if ($id === null || $method === null || $method === 'cash') {
            return null;
        }

        $account = self::query()->forStore($storeId)->where('active', true)->find($id);
        if ($account === null || $account->provider !== $method) {
            if ($lenient) {
                return null;
            }
            throw ValidationException::withMessages([
                'receiving_account_id' => ['اختر حسابًا فعّالًا لطريقة الدفع نفسها.'],
            ]);
        }

        return $account;
    }

    public function creator()
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function editor()
    {
        return $this->belongsTo(User::class, 'updated_by');
    }
}
