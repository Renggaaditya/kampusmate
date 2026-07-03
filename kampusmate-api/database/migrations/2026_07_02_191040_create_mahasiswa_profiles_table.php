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
        Schema::create('mahasiswa_profiles', function (Blueprint $table) {
            $table->id('id_profile');
            $table->foreignId('id_user')->constrained('users')->cascadeOnDelete();
            $table->string('nama_lengkap', 100);
            $table->string('nim', 30)->unique();
            $table->string('jurusan', 100)->nullable();
            $table->integer('semester')->nullable();
            $table->string('kampus', 100)->nullable();
            $table->string('no_hp', 20)->nullable();
            $table->string('foto_profil')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('mahasiswa_profiles');
    }
};