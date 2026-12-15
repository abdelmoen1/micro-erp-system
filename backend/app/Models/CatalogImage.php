<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** The photo of a shared catalog item (base64 in `data`), served by CatalogImageController. */
class CatalogImage extends Model
{
    protected $primaryKey = 'catalog_product_id';

    public $incrementing = false;

    protected $fillable = [
        'catalog_product_id',
        'mime',
        'data',
        'uploaded_by',
    ];

    protected $hidden = ['data'];
}
