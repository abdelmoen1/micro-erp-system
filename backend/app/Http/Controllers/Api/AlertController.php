<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Product;
use App\Services\AlertService;
use Illuminate\Http\Request;

/** GET /alerts: what the phone's notifications and its «التنبيهات» screen say right now. */
class AlertController extends Controller
{
    public function __construct(private readonly AlertService $alerts) {}

    public function index(Request $request)
    {
        $user = $request->user();

        return response()->json([
            // Debts, sales, suppliers and the subscription stay off staff phones, like the dashboard's costs.
            'data' => $this->alerts->alerts($user->store, $user->can('adjustStock', Product::class)),
        ]);
    }
}
