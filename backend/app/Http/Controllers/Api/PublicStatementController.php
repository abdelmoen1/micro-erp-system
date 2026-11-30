<?php

namespace App\Http\Controllers\Api;

use App\Exceptions\ApiException;
use App\Http\Controllers\Controller;
use App\Services\StatementLinkService;

/**
 * GET /public/statements/{token}: the page a customer opens from the shop's WhatsApp message, with
 * no sign-in. Read only. A wrong, stopped or renewed token answers the same 404, so nothing tells a
 * guesser whether a link ever existed. Never cached or indexed, and no referrer leaves with the token.
 */
class PublicStatementController extends Controller
{
    public function __construct(private readonly StatementLinkService $links) {}

    public function __invoke(string $token)
    {
        $customer = $this->links->find($token);
        if (!$customer) {
            throw new ApiException(404, 'STATEMENT_LINK_INVALID', 'هذا الرابط غير صالح أو أوقفه المحل. اطلب من المحل رابطاً جديداً.', headers: self::HEADERS);
        }

        return response()->json(['data' => $this->links->statement($customer)], 200, self::HEADERS);
    }

    private const HEADERS = [
        'Cache-Control' => 'no-store, private',
        'X-Robots-Tag' => 'noindex, nofollow',
        'Referrer-Policy' => 'no-referrer',
    ];
}
