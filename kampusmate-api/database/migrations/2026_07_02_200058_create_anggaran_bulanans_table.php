<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('anggaran_bulanans', function (Blueprint $table) {
            $table->id('id_anggaran');
            $table->foreignId('id_user')->constrained('users')->cascadeOnDelete();
            $table->integer('bulan');
            $table->integer('tahun');
            $table->decimal('nominal_anggaran', 12, 2);
            $table->timestamps();

            $table->unique(['id_user', 'bulan', 'tahun'], 'unique_anggaran_user_bulan_tahun');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('anggaran_bulanans');
    }
};