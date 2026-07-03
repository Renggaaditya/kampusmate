<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Catatan extends Model
{
    protected $table = 'catatan';

    protected $primaryKey = 'id_catatan';

    protected $fillable = [
        'id_user',
        'id_mata_kuliah',
        'judul_catatan',
        'isi_catatan',
        'is_favorite',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user');
    }

    public function mataKuliah()
    {
        return $this->belongsTo(MataKuliah::class, 'id_mata_kuliah');
    }
}