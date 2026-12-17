<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\CatalogProductResource;
use App\Models\CatalogProduct;
use App\Services\CatalogFlavourService;
use App\Support\Barcode;
use Illuminate\Http\Request;

/**
 * Platform admin: groups the flavours of one item under a main catalog item, so every shop sells
 * them as one product (one price, one stock). See App\Services\CatalogFlavourService.
 */
class CatalogFlavourController extends Controller
{
    public function __construct(private CatalogFlavourService $flavours)
    {
    }

    /** POST /admin/catalog-products/{catalogProduct}/flavours {barcode} */
    public function store(Request $request, CatalogProduct $catalogProduct)
    {
        $request->merge(['barcode' => is_string($request->barcode) ? Barcode::normalize($request->barcode) : $request->barcode]);
        $barcode = $request->validate([
            'barcode' => ['required', 'string', 'max:64'],
        ], [
            'barcode.required' => 'امسح الباركود أو اكتبه.',
            'barcode.max' => 'الباركود يجب ألا يزيد عن 64 حرفًا',
        ])['barcode'];

        if (!Barcode::isGlobal($barcode)) {
            return response()->json([
                'message' => 'هذا باركود محلي (من المحل)، مش باركود مصنع.',
                'errors' => ['barcode' => ['هذا باركود محلي (من المحل)، مش باركود مصنع.']],
            ], 422);
        }

        $result = $this->flavours->add($catalogProduct, $barcode, $request->user());
        $n = $result['products_updated'];

        return response()->json([
            'message' => $n > 0 ? "انضاف الطعم، وصار يُسجَّل مع المنتج في {$n} متجر." : 'انضاف الطعم.',
            'data' => new CatalogProductResource($result['flavour']),
            'products_updated' => $n,
        ], 201);
    }

    /** DELETE /admin/catalog-products/{catalogProduct}/flavours/{flavour} */
    public function destroy(Request $request, CatalogProduct $catalogProduct, CatalogProduct $flavour)
    {
        $n = $this->flavours->remove($catalogProduct, $flavour, $request->user());

        return response()->json([
            'message' => 'انفصل الطعم وصار منتج لحاله.',
            'products_updated' => $n,
        ]);
    }
}
