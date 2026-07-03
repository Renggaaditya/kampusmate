<?php

namespace App\Http\Controllers;

use App\Models\AnggaranBulanan;
use App\Models\TransaksiKeuangan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class AnggaranBulananController extends Controller
{
    /**
     * Menampilkan semua anggaran bulanan milik user login.
     */
    public function index()
    {
        $user = auth('api')->user();

        $anggaran = AnggaranBulanan::where('id_user', $user->id)
            ->orderBy('tahun', 'desc')
            ->orderBy('bulan', 'desc')
            ->get();

        return response()->json([
            'status' => true,
            'message' => 'Data anggaran bulanan berhasil diambil.',
            'data' => $anggaran,
        ], 200);
    }

    /**
     * Menyimpan atau memperbarui anggaran bulanan.
     * Jika anggaran bulan dan tahun tersebut sudah ada, maka akan di-update.
     * Jika belum ada, maka akan dibuat baru.
     */
    public function store(Request $request)
    {
        $user = auth('api')->user();

        $validator = Validator::make($request->all(), [
            'bulan'             => 'required|integer|min:1|max:12',
            'tahun'             => 'required|integer|min:2000|max:2100',
            'nominal_anggaran'  => 'required|numeric|min:1',
        ], [
            'bulan.required'            => 'Bulan wajib diisi.',
            'bulan.integer'             => 'Bulan harus berupa angka.',
            'bulan.min'                 => 'Bulan minimal 1.',
            'bulan.max'                 => 'Bulan maksimal 12.',
            'tahun.required'            => 'Tahun wajib diisi.',
            'tahun.integer'             => 'Tahun harus berupa angka.',
            'tahun.min'                 => 'Tahun minimal 2000.',
            'tahun.max'                 => 'Tahun maksimal 2100.',
            'nominal_anggaran.required' => 'Nominal anggaran wajib diisi.',
            'nominal_anggaran.numeric'  => 'Nominal anggaran harus berupa angka.',
            'nominal_anggaran.min'      => 'Nominal anggaran minimal 1.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors(),
            ], 422);
        }

        $anggaran = AnggaranBulanan::updateOrCreate(
            [
                'id_user' => $user->id,
                'bulan'   => $request->bulan,
                'tahun'   => $request->tahun,
            ],
            [
                'nominal_anggaran' => $request->nominal_anggaran,
            ]
        );

        return response()->json([
            'status' => true,
            'message' => 'Anggaran bulanan berhasil disimpan.',
            'data' => $anggaran,
        ], 200);
    }

    /**
     * Menampilkan detail anggaran.
     */
    public function show(string $id)
    {
        $user = auth('api')->user();

        $anggaran = AnggaranBulanan::where('id_user', $user->id)
            ->where('id_anggaran', $id)
            ->first();

        if (!$anggaran) {
            return response()->json([
                'status' => false,
                'message' => 'Anggaran bulanan tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'status' => true,
            'message' => 'Detail anggaran bulanan berhasil diambil.',
            'data' => $anggaran,
        ], 200);
    }

    /**
     * Mengubah anggaran bulanan berdasarkan id_anggaran.
     */
    public function update(Request $request, string $id)
    {
        $user = auth('api')->user();

        $anggaran = AnggaranBulanan::where('id_user', $user->id)
            ->where('id_anggaran', $id)
            ->first();

        if (!$anggaran) {
            return response()->json([
                'status' => false,
                'message' => 'Anggaran bulanan tidak ditemukan.',
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'bulan'             => 'required|integer|min:1|max:12',
            'tahun'             => 'required|integer|min:2000|max:2100',
            'nominal_anggaran'  => 'required|numeric|min:1',
        ], [
            'bulan.required'            => 'Bulan wajib diisi.',
            'bulan.integer'             => 'Bulan harus berupa angka.',
            'bulan.min'                 => 'Bulan minimal 1.',
            'bulan.max'                 => 'Bulan maksimal 12.',
            'tahun.required'            => 'Tahun wajib diisi.',
            'tahun.integer'             => 'Tahun harus berupa angka.',
            'tahun.min'                 => 'Tahun minimal 2000.',
            'tahun.max'                 => 'Tahun maksimal 2100.',
            'nominal_anggaran.required' => 'Nominal anggaran wajib diisi.',
            'nominal_anggaran.numeric'  => 'Nominal anggaran harus berupa angka.',
            'nominal_anggaran.min'      => 'Nominal anggaran minimal 1.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors(),
            ], 422);
        }

        $cekAnggaran = AnggaranBulanan::where('id_user', $user->id)
            ->where('bulan', $request->bulan)
            ->where('tahun', $request->tahun)
            ->where('id_anggaran', '!=', $id)
            ->first();

        if ($cekAnggaran) {
            return response()->json([
                'status' => false,
                'message' => 'Anggaran untuk bulan dan tahun ini sudah ada.',
            ], 400);
        }

        $anggaran->update([
            'bulan'             => $request->bulan,
            'tahun'             => $request->tahun,
            'nominal_anggaran'  => $request->nominal_anggaran,
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Anggaran bulanan berhasil diperbarui.',
            'data' => $anggaran,
        ], 200);
    }

    /**
     * Menghapus anggaran bulanan.
     */
    public function destroy(string $id)
    {
        $user = auth('api')->user();

        $anggaran = AnggaranBulanan::where('id_user', $user->id)
            ->where('id_anggaran', $id)
            ->first();

        if (!$anggaran) {
            return response()->json([
                'status' => false,
                'message' => 'Anggaran bulanan tidak ditemukan.',
            ], 404);
        }

        $anggaran->delete();

        return response()->json([
            'status' => true,
            'message' => 'Anggaran bulanan berhasil dihapus.',
        ], 200);
    }

    /**
     * Ringkasan penggunaan anggaran berdasarkan bulan dan tahun.
     */
    public function summary(Request $request)
    {
        $user = auth('api')->user();

        $bulan = $request->bulan ?? now()->month;
        $tahun = $request->tahun ?? now()->year;

        $anggaran = AnggaranBulanan::where('id_user', $user->id)
            ->where('bulan', $bulan)
            ->where('tahun', $tahun)
            ->first();

        $totalPengeluaran = TransaksiKeuangan::where('id_user', $user->id)
            ->where('tipe', 'pengeluaran')
            ->whereMonth('tanggal', $bulan)
            ->whereYear('tanggal', $tahun)
            ->sum('nominal');

        $nominalAnggaran = $anggaran ? $anggaran->nominal_anggaran : 0;
        $sisaAnggaran = $nominalAnggaran - $totalPengeluaran;

        $persentaseTerpakai = 0;

        if ($nominalAnggaran > 0) {
            $persentaseTerpakai = ($totalPengeluaran / $nominalAnggaran) * 100;
        }

        $persentaseTerpakai = round($persentaseTerpakai, 2);

        $statusAnggaran = $this->getStatusAnggaran(
            (float) $nominalAnggaran,
            (float) $persentaseTerpakai
        );

        return response()->json([
            'status' => true,
            'message' => 'Ringkasan anggaran bulanan berhasil diambil.',
            'data' => [
                'id_anggaran' => $anggaran ? $anggaran->id_anggaran : null,
                'bulan' => (int) $bulan,
                'tahun' => (int) $tahun,
                'nominal_anggaran' => (float) $nominalAnggaran,
                'total_pengeluaran' => (float) $totalPengeluaran,
                'sisa_anggaran' => (float) $sisaAnggaran,

                // Untuk kompatibel dengan Flutter yang sudah kita buat
                'persentase_anggaran' => $persentaseTerpakai,

                // Untuk nama lama yang sebelumnya sudah ada
                'persentase_terpakai' => $persentaseTerpakai,

                'status_anggaran' => $statusAnggaran,
            ],
        ], 200);
    }

    /**
     * Menentukan status anggaran.
     */
    private function getStatusAnggaran(float $nominalAnggaran, float $persentase): string
    {
        if ($nominalAnggaran <= 0) {
            return 'belum';
        }

        if ($persentase >= 100) {
            return 'habis';
        }

        if ($persentase >= 80) {
            return 'hampir_habis';
        }

        return 'aman';
    }
}