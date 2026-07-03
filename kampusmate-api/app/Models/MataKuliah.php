<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class MataKuliah extends Model
{
    protected $primaryKey = 'id_mata_kuliah';

    protected $fillable = [
        'id_user',
        'nama_mata_kuliah',
        'nama_dosen',
        'hari',
        'jam_mulai',
        'jam_selesai',
        'ruangan',
        'warna_label',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user');
    }

    public function tugas()
    {
        return $this->hasMany(Tugas::class, 'id_mata_kuliah');
    }

    public function catatan()
    {
        return $this->hasMany(Catatan::class, 'id_mata_kuliah');
    }
}