<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\CatalogImage;
use Illuminate\Http\Request;

/**
 * GET /public/catalog-images/{id}?v=…: a shared catalog item's photo. No sign-in (a product photo
 * is not store data). The URL changes with the photo (`v`), so it is cached for a year: a phone or
 * browser downloads a photo once, which matters on a slow line.
 */
class CatalogImageController extends Controller
{
    public function __invoke(Request $request, int $catalogProduct)
    {
        $image = CatalogImage::query()->whereKey($catalogProduct)->first(['catalog_product_id', 'mime', 'data', 'updated_at']);
        abort_if($image === null, 404);

        $etag = '"' . $image->catalog_product_id . '-' . $image->updated_at?->getTimestamp() . '"';
        if ($request->header('If-None-Match') === $etag) {
            return response('', 304, ['ETag' => $etag, 'Cache-Control' => 'public, max-age=31536000, immutable']);
        }

        return response(base64_decode($image->data), 200, [
            'Content-Type' => $image->mime,
            'Cache-Control' => 'public, max-age=31536000, immutable',
            'ETag' => $etag,
            'X-Content-Type-Options' => 'nosniff',
        ]);
    }
}
