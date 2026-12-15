<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ProductResource;
use App\Models\Product;
use App\Rules\BarcodeAvailable;
use App\Services\ProductService;
use App\Support\Barcode;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

/**
 * Extra barcodes of a product: the flavours or colours a shop sells as one product (one price, one
 * stock, one line on the supplier's invoice). Owner or manager, like editing the product.
 */
class ProductBarcodeController extends Controller
{
    /** Enough for every flavour of an item; more is a sign two products got mixed. */
    public const MAX_EXTRA = 50;

    public function __construct(private ProductService $products)
    {
    }

    /** POST /products/{product}/barcodes {barcode} */
    public function store(Request $request, Product $product)
    {
        $this->authorize('update', $product);
        $request->merge(['barcode' => is_string($request->barcode) ? Barcode::normalize($request->barcode) : $request->barcode]);
        $data = $request->validate([
            'barcode' => ['required', 'string', 'max:64', new BarcodeAvailable($request->user()->store_id, null)],
        ], [
            'barcode.required' => 'امسح الباركود أو اكتبه.',
            'barcode.max' => 'الباركود يجب ألا يزيد عن 64 حرفًا',
        ]);

        if ($product->barcodes()->count() >= self::MAX_EXTRA) {
            throw ValidationException::withMessages(['barcode' => ['هذا الصنف عليه باركودات كثيرة.']]);
        }

        $product = $this->products->addBarcode($request->user(), $product, $data['barcode']);

        return response()->json([
            'message' => 'صار هذا الباركود يُسجَّل «' . $product->name . '».',
            'product' => new ProductResource($product),
        ], 201);
    }

    /** DELETE /products/{product}/barcodes/{barcode} */
    public function destroy(Request $request, Product $product, string $barcode)
    {
        $this->authorize('update', $product);
        $product = $this->products->removeBarcode($request->user(), $product, Barcode::normalize($barcode) ?? $barcode);

        return response()->json([
            'message' => 'تم حذف الباركود من الصنف.',
            'product' => new ProductResource($product),
        ]);
    }
}
