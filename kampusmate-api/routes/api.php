<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\MataKuliahController;
use App\Http\Controllers\TugasController;
use App\Http\Controllers\TugasChecklistController;
use App\Http\Controllers\CatatanController;
use App\Http\Controllers\KategoriKeuanganController;
use App\Http\Controllers\TransaksiKeuanganController;
use App\Http\Controllers\AnggaranBulananController;
use App\Http\Controllers\DashboardController;

Route::prefix('auth')->group(function () {
    Route::post('register', [AuthController::class, 'register']);
    Route::post('login', [AuthController::class, 'login']);

    Route::middleware('auth:api')->group(function () {
        Route::get('me', [AuthController::class, 'me']);
        Route::post('logout', [AuthController::class, 'logout']);
        Route::get('refresh', [AuthController::class, 'refresh']);
    });
});

Route::middleware('auth:api')->group(function () {

    Route::apiResource('mata-kuliah', MataKuliahController::class);
    Route::apiResource('tugas', TugasController::class);
    Route::patch('tugas/{id}/status', [TugasController::class, 'updateStatus']);
    Route::get('tugas/{id_tugas}/checklist', [TugasChecklistController::class, 'index']);
    Route::post('tugas/{id_tugas}/checklist', [TugasChecklistController::class, 'store']);
    Route::put('checklist/{id_checklist}', [TugasChecklistController::class, 'update']);
    Route::patch('checklist/{id_checklist}/status', [TugasChecklistController::class, 'updateStatus']);
    Route::delete('checklist/{id_checklist}', [TugasChecklistController::class, 'destroy']);
    Route::apiResource('catatan', CatatanController::class);
    Route::patch('catatan/{id}/favorite', [CatatanController::class, 'toggleFavorite']);
    Route::apiResource('kategori-keuangan', KategoriKeuanganController::class);
    Route::get('transaksi-keuangan/summary', [TransaksiKeuanganController::class, 'summary']);
    Route::apiResource('transaksi-keuangan', TransaksiKeuanganController::class);
    Route::get('anggaran-bulanan/summary', [AnggaranBulananController::class, 'summary']);
    Route::apiResource('anggaran-bulanan', AnggaranBulananController::class);
    Route::get('dashboard', [DashboardController::class, 'index']);
});