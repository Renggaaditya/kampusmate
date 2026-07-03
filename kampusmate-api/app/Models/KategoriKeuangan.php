<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class KategoriKeuangan extends Model
{
    protected $primaryKey = 'id_kategori';

    protected $fillable = [
        'id_user',
        'nama_kategori',
        'tipe',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user');
    }

    public function transaksi()
{
    return $this->hasMany(TransaksiKeuangan::class, 'id_kategori');
}
}