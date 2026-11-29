<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\AuthService;
use App\Services\Demo\DemoStoreService;

/** POST /guest: «جرّب كضيف» from the sign-in screen — a sample store and a session in it. */
class GuestController extends Controller
{
    public function __invoke(DemoStoreService $demo, AuthService $auth)
    {
        $user = $demo->create();

        return response()->json([
            'message' => 'أهلاً بك في متجر التجربة',
            'user' => $user,
            'token' => $auth->issueToken($user),
        ], 201);
    }
}
