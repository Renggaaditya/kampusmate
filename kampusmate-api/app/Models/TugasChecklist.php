<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class TugasChecklist extends Model
{
    protected $primaryKey = 'id_checklist';

    protected $fillable = [
        'id_tugas',
        'isi_checklist',
        'status_selesai',
    ];

    public function tugas()
    {
        return $this->belongsTo(Tugas::class, 'id_tugas');
    }
}