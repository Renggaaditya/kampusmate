<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AnggaranBulanan extends Model
{
    protected $primaryKey = 'id_anggaran';

    protected $fillable = [
        'id_user',
        'bulan',
        'tahun',
        'nominal_anggaran',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user');
    }
}