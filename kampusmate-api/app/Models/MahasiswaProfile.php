<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class MahasiswaProfile extends Model
{
    protected $primaryKey = 'id_profile';

    protected $fillable = [
        'id_user',
        'nama_lengkap',
        'nim',
        'jurusan',
        'semester',
        'kampus',
        'no_hp',
        'foto_profil',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user');
    }
}