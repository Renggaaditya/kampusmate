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
        Schema::create('transaksi_keuangans', function (Blueprint $table) {
            $table->id('id_transaksi');
            $table->foreignId('id_user')->constrained('users')->cascadeOnDelete();

            $table->foreignId('id_kategori')
                ->constrained('kategori_keuangans', 'id_kategori')
                ->cascadeOnDelete();

            $table->enum('tipe', ['pemasukan', 'pengeluaran']);
            $table->decimal('nominal', 12, 2);
            $table->date('tanggal');
            $table->string('catatan', 255)->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('transaksi_keuangans');
    }
};