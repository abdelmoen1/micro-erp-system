<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;

/**
 * GET /public/plans: the prices on the website's landing page, with no sign-in. The same plans a
 * store can order (active and priced by the platform admin, SubscriptionPlanController), plus the
 * free trial a new store gets. Nothing about any store. Never served to the Android app's screens.
 */
class PublicPlanController extends Controller
{
    public function __invoke()
    {
        return response()->json([
            'data' => SubscriptionController::orderablePlans(),
            'meta' => [
                'trial_days' => (int) config('hisbah.trial_days'),
                'features' => config('hisbah.features'),
            ],
        ], 200, [
            // A price change in /admin shows on the page within a few minutes.
            'Cache-Control' => 'public, max-age=300',
        ]);
    }
}
