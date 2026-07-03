<?php

namespace App\Http\Controllers;

use App\Models\MataKuliah;
use App\Models\Tugas;
use App\Models\Catatan;
use App\Models\TransaksiKeuangan;
use App\Models\AnggaranBulanan;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    /**
     * Menampilkan ringkasan dashboard KampusMate.
     */
    public function index(Request $request)
    {
        $user = auth('api')->user();

        $bulan = $request->bulan ?? now()->month;
        $tahun = $request->tahun ?? now()->year;

        // Ringkasan akademik
        $jumlahMataKuliah = MataKuliah::where('id_user', $user->id)->count();

        $jumlahCatatan = Catatan::where('id_user', $user->id)->count();

        $totalTugas = Tugas::where('id_user', $user->id)->count();

        $tugasBelumSelesai = Tugas::where('id_user', $user->id)
            ->whereIn('status', ['belum', 'proses', 'terlambat'])
            ->count();

        $tugasSelesai = Tugas::where('id_user', $user->id)
            ->where('status', 'selesai')
            ->count();

        $tugasTerlambat = Tugas::where('id_user', $user->id)
            ->where('status', 'terlambat')
            ->count();

        $deadlineTerdekat = Tugas::with('mataKuliah')
            ->where('id_user', $user->id)
            ->whereIn('status', ['belum', 'proses'])
            ->whereNotNull('deadline')
            ->where('deadline', '>=', now())
            ->orderBy('deadline', 'asc')
            ->first();

        $catatanTerbaru = Catatan::with('mataKuliah')
            ->where('id_user', $user->id)
            ->orderBy('updated_at', 'desc')
            ->limit(5)
            ->get();

        // Ringkasan keuangan
        $totalPemasukan = TransaksiKeuangan::where('id_user', $user->id)
            ->where('tipe', 'pemasukan')
            ->whereMonth('tanggal', $bulan)
            ->whereYear('tanggal', $tahun)
            ->sum('nominal');

        $totalPengeluaran = TransaksiKeuangan::where('id_user', $user->id)
            ->where('tipe', 'pengeluaran')
            ->whereMonth('tanggal', $bulan)
            ->whereYear('tanggal', $tahun)
            ->sum('nominal');

        $saldo = $totalPemasukan - $totalPengeluaran;

        $anggaran = AnggaranBulanan::where('id_user', $user->id)
            ->where('bulan', $bulan)
            ->where('tahun', $tahun)
            ->first();

        $nominalAnggaran = $anggaran ? $anggaran->nominal_anggaran : 0;
        $sisaAnggaran = $nominalAnggaran - $totalPengeluaran;

        $persentaseTerpakai = 0;

        if ($nominalAnggaran > 0) {
            $persentaseTerpakai = ($totalPengeluaran / $nominalAnggaran) * 100;
        }

        return response()->json([
            'status' => true,
            'message' => 'Data dashboard berhasil diambil.',
            'data' => [
                'periode' => [
                    'bulan' => (int) $bulan,
                    'tahun' => (int) $tahun,
                ],

                'akademik' => [
                    'jumlah_mata_kuliah' => $jumlahMataKuliah,
                    'jumlah_catatan' => $jumlahCatatan,
                    'total_tugas' => $totalTugas,
                    'tugas_belum_selesai' => $tugasBelumSelesai,
                    'tugas_selesai' => $tugasSelesai,
                    'tugas_terlambat' => $tugasTerlambat,
                    'deadline_terdekat' => $deadlineTerdekat,
                    'catatan_terbaru' => $catatanTerbaru,
                ],

                'keuangan' => [
                    'total_pemasukan' => (float) $totalPemasukan,
                    'total_pengeluaran' => (float) $totalPengeluaran,
                    'saldo' => (float) $saldo,
                    'nominal_anggaran' => (float) $nominalAnggaran,
                    'sisa_anggaran' => (float) $sisaAnggaran,
                    'persentase_terpakai' => round($persentaseTerpakai, 2),
                    'status_anggaran' => $this->getStatusAnggaran($persentaseTerpakai),
                ],
            ],
        ], 200);
    }

    /**
     * Menentukan status anggaran.
     */
    private function getStatusAnggaran(float $persentase): string
    {
        if ($persentase >= 100) {
            return 'habis';
        }

        if ($persentase >= 80) {
            return 'hampir_habis';
        }

        return 'aman';
    }
}