<?php

namespace App\Http\Middleware;

use App\Models\Store;
use App\Support\SubscriptionAccess;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Business routes need a running trial or a valid paid subscription (403 SUBSCRIPTION_EXPIRED).
 * Runs after `store`, so a suspended store gets STORE_SUSPENDED first. Session routes (/me, /logout,
 * /subscription) stay outside it, so an expired store can still sign in and reach the renewal screen.
 *
 * `subscribed:notebook` marks the debt notebook (customers, debts, repayments, statement link): open
 * to every store while config hisbah.free_notebook is on, so the notebook stays free after the trial.
 */
class EnsureStoreSubscription
{
    public const NOTEBOOK = 'notebook';

    public function handle(Request $request, Closure $next, ?string $scope = null): Response
    {
        $store = $request->user()?->store;

        if ($store && !$store->hasAccess() && !($scope === self::NOTEBOOK && Store::freeNotebook())) {
            throw SubscriptionAccess::expired($store);
        }

        return $next($request);
    }
}
