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
        Schema::create('tugas_checklists', function (Blueprint $table) {
            $table->id('id_checklist');
            $table->foreignId('id_tugas')
                ->constrained('tugas', 'id_tugas')
                ->cascadeOnDelete();

            $table->string('isi_checklist', 150);
            $table->boolean('status_selesai')->default(false);
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('tugas_checklists');
    }
};