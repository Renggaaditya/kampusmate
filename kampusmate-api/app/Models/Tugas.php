<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Tugas extends Model
{
    protected $table = 'tugas';

    protected $primaryKey = 'id_tugas';

    protected $fillable = [
        'id_user',
        'id_mata_kuliah',
        'judul_tugas',
        'deskripsi',
        'deadline',
        'prioritas',
        'status',
        'reminder_at',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user');
    }

    public function mataKuliah()
    {
        return $this->belongsTo(MataKuliah::class, 'id_mata_kuliah');
    }

    public function checklists()
    {
        return $this->hasMany(TugasChecklist::class, 'id_tugas');
    }
}