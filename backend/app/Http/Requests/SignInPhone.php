<?php

namespace App\Http\Requests;

use App\Models\User;
use App\Services\AccountDeletionService;
use App\Support\PhoneNumber;
use Closure;

/**
 * The sign-in phone of a new or changed account: normalised to `05XXXXXXXX` before validation,
 * one account per number, with the same Arabic messages on every form. A number held only by a
 * deleted store (in its grace period) or a stopped staff account is free to take: the service
 * that saves the account releases it first (AccountDeletionService::releasePhone).
 */
final class SignInPhone
{
    public const TAKEN = 'هذا الرقم مسجّل لحساب آخر. سجّل الدخول به، أو استعمل «نسيت كلمة المرور».';

    /** The normalised value to merge before validation; the raw text when it is not a number. */
    public static function prepare(mixed $value): mixed
    {
        return is_string($value) && trim($value) !== '' ? (PhoneNumber::normalize($value) ?? $value) : $value;
    }

    public static function rules(bool $required = true, ?int $ignoreUserId = null): array
    {
        return [
            $required ? 'required' : 'nullable',
            'string',
            'regex:' . PhoneNumber::PATTERN,
            function (string $attribute, mixed $value, Closure $fail) use ($ignoreUserId) {
                if (!is_string($value)) {
                    return;
                }
                $taken = User::query()->where('phone', $value)
                    ->when($ignoreUserId !== null, fn($q) => $q->whereKeyNot($ignoreUserId))
                    ->exists();
                if ($taken && app(AccountDeletionService::class)->holderToRelease($value, $ignoreUserId) === null) {
                    $fail(self::TAKEN);
                }
            },
        ];
    }

    /** @return array<string, string> */
    public static function messages(string $field): array
    {
        return [
            "{$field}.required" => 'اكتب رقم الجوال.',
            "{$field}.regex" => 'رقم الجوال غير صحيح. اكتبه هكذا: 0599123456',
            "{$field}.unique" => self::TAKEN,
        ];
    }
}
