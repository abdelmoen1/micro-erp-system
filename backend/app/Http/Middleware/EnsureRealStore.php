<?php

namespace App\Http\Middleware;

use App\Exceptions\ApiException;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Guest mode: what only makes sense for a real shop (staff, the sign-in number and password,
 * subscription orders, closing the account, support tickets) waits until the guest creates one.
 */
class EnsureRealStore
{
    public function handle(Request $request, Closure $next): Response
    {
        if ($request->user()?->store?->isDemo()) {
            throw new ApiException(403, 'GUEST_MODE', 'هذه الميزة متاحة بعد إنشاء متجرك الحقيقي.');
        }

        return $next($request);
    }
}
