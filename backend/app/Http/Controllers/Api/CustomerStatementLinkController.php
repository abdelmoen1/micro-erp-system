<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Customer;
use App\Services\StatementLinkService;
use Illuminate\Http\Request;

/**
 * The customer's public statement link, for the «إرسال على واتساب» button. Other stores' customers
 * resolve to 404 through BelongsToStore route binding. Guest stores get 403 GUEST_MODE (route
 * middleware): their sample customers' numbers may belong to real people.
 */
class CustomerStatementLinkController extends Controller
{
    public function __construct(private readonly StatementLinkService $links) {}

    /** GET /customers/{id}/statement-link: the current link (or none), the total and the WhatsApp number. */
    public function show(Customer $customer)
    {
        return response()->json(['data' => $this->links->link($customer)]);
    }

    /**
     * POST /customers/{id}/statement-link: the current link, created on first use, so sending again
     * sends the same link. `renew: true` replaces it (Owner / Manager); the old link stops at once.
     */
    public function store(Request $request, Customer $customer)
    {
        $request->validate(['renew' => ['sometimes', 'boolean']]);
        $renew = $request->boolean('renew');
        if ($renew) {
            $this->authorize('manageStatementLink', $customer);
        }

        return response()->json(['data' => $this->links->issue($customer, $request->user(), $renew)]);
    }

    /** DELETE /customers/{id}/statement-link: stops the link (Owner / Manager). */
    public function destroy(Request $request, Customer $customer)
    {
        $this->authorize('manageStatementLink', $customer);

        return response()->json([
            'message' => 'تم إيقاف رابط كشف الحساب.',
            'data' => $this->links->revoke($customer, $request->user()),
        ]);
    }
}
