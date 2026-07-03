<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class TransaksiKeuangan extends Model
{
    protected $primaryKey = 'id_transaksi';

    protected $fillable = [
        'id_user',
        'id_kategori',
        'tipe',
        'nominal',
        'tanggal',
        'catatan',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user');
    }

    public function kategori()
    {
        return $this->belongsTo(KategoriKeuangan::class, 'id_kategori');
    }
}