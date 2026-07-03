<?php

namespace App\Http\Controllers;

use App\Models\KategoriKeuangan;
use App\Models\TransaksiKeuangan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class TransaksiKeuanganController extends Controller
{
    /**
     * Menampilkan semua transaksi keuangan milik user login.
     */
    public function index(Request $request)
    {
        $user = auth('api')->user();

        $query = TransaksiKeuangan::with('kategori')
            ->where('id_user', $user->id);

        if ($request->filled('tipe')) {
            $query->where('tipe', $request->tipe);
        }

        if ($request->filled('bulan')) {
            $query->whereMonth('tanggal', $request->bulan);
        }

        if ($request->filled('tahun')) {
            $query->whereYear('tanggal', $request->tahun);
        }

        $transaksi = $query->orderBy('tanggal', 'desc')
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json([
            'status' => true,
            'message' => 'Data transaksi keuangan berhasil diambil.',
            'data' => $transaksi,
        ], 200);
    }

    /**
     * Menyimpan transaksi baru.
     */
    public function store(Request $request)
    {
        $user = auth('api')->user();

        $validator = Validator::make($request->all(), [
            'id_kategori' => 'required|integer|exists:kategori_keuangans,id_kategori',
            'tipe'        => 'required|in:pemasukan,pengeluaran',
            'nominal'     => 'required|numeric|min:1',
            'tanggal'     => 'required|date',
            'catatan'     => 'nullable|string|max:255',
        ], [
            'id_kategori.required' => 'Kategori wajib dipilih.',
            'id_kategori.exists'   => 'Kategori tidak ditemukan.',
            'tipe.required'        => 'Tipe transaksi wajib diisi.',
            'tipe.in'              => 'Tipe harus pemasukan atau pengeluaran.',
            'nominal.required'     => 'Nominal wajib diisi.',
            'nominal.numeric'      => 'Nominal harus berupa angka.',
            'nominal.min'          => 'Nominal minimal 1.',
            'tanggal.required'     => 'Tanggal wajib diisi.',
            'tanggal.date'         => 'Format tanggal tidak valid.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors(),
            ], 400);
        }

        $kategori = KategoriKeuangan::where('id_user', $user->id)
            ->where('id_kategori', $request->id_kategori)
            ->first();

        if (!$kategori) {
            return response()->json([
                'status' => false,
                'message' => 'Kategori tidak valid untuk user ini.',
            ], 403);
        }

        if ($kategori->tipe !== $request->tipe) {
            return response()->json([
                'status' => false,
                'message' => 'Tipe transaksi tidak sesuai dengan tipe kategori.',
            ], 400);
        }

        $transaksi = TransaksiKeuangan::create([
            'id_user'     => $user->id,
            'id_kategori' => $request->id_kategori,
            'tipe'        => $request->tipe,
            'nominal'     => $request->nominal,
            'tanggal'     => $request->tanggal,
            'catatan'     => $request->catatan,
        ]);

        $transaksi->load('kategori');

        return response()->json([
            'status' => true,
            'message' => 'Transaksi keuangan berhasil ditambahkan.',
            'data' => $transaksi,
        ], 201);
    }

    /**
     * Menampilkan detail transaksi.
     */
    public function show(string $id)
    {
        $user = auth('api')->user();

        $transaksi = TransaksiKeuangan::with('kategori')
            ->where('id_user', $user->id)
            ->where('id_transaksi', $id)
            ->first();

        if (!$transaksi) {
            return response()->json([
                'status' => false,
                'message' => 'Transaksi keuangan tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'status' => true,
            'message' => 'Detail transaksi keuangan berhasil diambil.',
            'data' => $transaksi,
        ], 200);
    }

    /**
     * Mengubah transaksi.
     */
    public function update(Request $request, string $id)
    {
        $user = auth('api')->user();

        $transaksi = TransaksiKeuangan::where('id_user', $user->id)
            ->where('id_transaksi', $id)
            ->first();

        if (!$transaksi) {
            return response()->json([
                'status' => false,
                'message' => 'Transaksi keuangan tidak ditemukan.',
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'id_kategori' => 'required|integer|exists:kategori_keuangans,id_kategori',
            'tipe'        => 'required|in:pemasukan,pengeluaran',
            'nominal'     => 'required|numeric|min:1',
            'tanggal'     => 'required|date',
            'catatan'     => 'nullable|string|max:255',
        ], [
            'id_kategori.required' => 'Kategori wajib dipilih.',
            'id_kategori.exists'   => 'Kategori tidak ditemukan.',
            'tipe.required'        => 'Tipe transaksi wajib diisi.',
            'tipe.in'              => 'Tipe harus pemasukan atau pengeluaran.',
            'nominal.required'     => 'Nominal wajib diisi.',
            'nominal.numeric'      => 'Nominal harus berupa angka.',
            'nominal.min'          => 'Nominal minimal 1.',
            'tanggal.required'     => 'Tanggal wajib diisi.',
            'tanggal.date'         => 'Format tanggal tidak valid.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors(),
            ], 400);
        }

        $kategori = KategoriKeuangan::where('id_user', $user->id)
            ->where('id_kategori', $request->id_kategori)
            ->first();

        if (!$kategori) {
            return response()->json([
                'status' => false,
                'message' => 'Kategori tidak valid untuk user ini.',
            ], 403);
        }

        if ($kategori->tipe !== $request->tipe) {
            return response()->json([
                'status' => false,
                'message' => 'Tipe transaksi tidak sesuai dengan tipe kategori.',
            ], 400);
        }

        $transaksi->update([
            'id_kategori' => $request->id_kategori,
            'tipe'        => $request->tipe,
            'nominal'     => $request->nominal,
            'tanggal'     => $request->tanggal,
            'catatan'     => $request->catatan,
        ]);

        $transaksi->load('kategori');

        return response()->json([
            'status' => true,
            'message' => 'Transaksi keuangan berhasil diperbarui.',
            'data' => $transaksi,
        ], 200);
    }

    /**
     * Menghapus transaksi.
     */
    public function destroy(string $id)
    {
        $user = auth('api')->user();

        $transaksi = TransaksiKeuangan::where('id_user', $user->id)
            ->where('id_transaksi', $id)
            ->first();

        if (!$transaksi) {
            return response()->json([
                'status' => false,
                'message' => 'Transaksi keuangan tidak ditemukan.',
            ], 404);
        }

        $transaksi->delete();

        return response()->json([
            'status' => true,
            'message' => 'Transaksi keuangan berhasil dihapus.',
        ], 200);
    }

    /**
     * Ringkasan keuangan user.
     */
    public function summary(Request $request)
    {
        $user = auth('api')->user();

        $bulan = $request->bulan ?? now()->month;
        $tahun = $request->tahun ?? now()->year;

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

        return response()->json([
            'status' => true,
            'message' => 'Ringkasan keuangan berhasil diambil.',
            'data' => [
                'bulan' => (int) $bulan,
                'tahun' => (int) $tahun,
                'total_pemasukan' => (float) $totalPemasukan,
                'total_pengeluaran' => (float) $totalPengeluaran,
                'saldo' => (float) $saldo,
            ],
        ], 200);
    }
}