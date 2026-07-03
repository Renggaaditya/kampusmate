<?php

namespace App\Http\Controllers;

use App\Models\KategoriKeuangan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class KategoriKeuanganController extends Controller
{
    /**
     * Menampilkan semua kategori keuangan milik user login.
     */
    public function index()
    {
        $user = auth('api')->user();

        $kategori = KategoriKeuangan::where('id_user', $user->id)
            ->orderBy('tipe', 'asc')
            ->orderBy('nama_kategori', 'asc')
            ->get();

        return response()->json([
            'status' => true,
            'message' => 'Data kategori keuangan berhasil diambil.',
            'data' => $kategori,
        ], 200);
    }

    /**
     * Menyimpan kategori keuangan baru.
     */
    public function store(Request $request)
    {
        $user = auth('api')->user();

        $validator = Validator::make($request->all(), [
            'nama_kategori' => 'required|string|max:100',
            'tipe'          => 'required|in:pemasukan,pengeluaran',
        ], [
            'nama_kategori.required' => 'Nama kategori wajib diisi.',
            'tipe.required'          => 'Tipe kategori wajib diisi.',
            'tipe.in'                => 'Tipe harus pemasukan atau pengeluaran.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors(),
            ], 400);
        }

        $kategori = KategoriKeuangan::create([
            'id_user'       => $user->id,
            'nama_kategori' => $request->nama_kategori,
            'tipe'          => $request->tipe,
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Kategori keuangan berhasil ditambahkan.',
            'data' => $kategori,
        ], 201);
    }

    /**
     * Menampilkan detail kategori keuangan.
     */
    public function show(string $id)
    {
        $user = auth('api')->user();

        $kategori = KategoriKeuangan::where('id_user', $user->id)
            ->where('id_kategori', $id)
            ->first();

        if (!$kategori) {
            return response()->json([
                'status' => false,
                'message' => 'Kategori keuangan tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'status' => true,
            'message' => 'Detail kategori keuangan berhasil diambil.',
            'data' => $kategori,
        ], 200);
    }

    /**
     * Mengubah kategori keuangan.
     */
    public function update(Request $request, string $id)
    {
        $user = auth('api')->user();

        $kategori = KategoriKeuangan::where('id_user', $user->id)
            ->where('id_kategori', $id)
            ->first();

        if (!$kategori) {
            return response()->json([
                'status' => false,
                'message' => 'Kategori keuangan tidak ditemukan.',
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'nama_kategori' => 'required|string|max:100',
            'tipe'          => 'required|in:pemasukan,pengeluaran',
        ], [
            'nama_kategori.required' => 'Nama kategori wajib diisi.',
            'tipe.required'          => 'Tipe kategori wajib diisi.',
            'tipe.in'                => 'Tipe harus pemasukan atau pengeluaran.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors(),
            ], 400);
        }

        $kategori->update([
            'nama_kategori' => $request->nama_kategori,
            'tipe'          => $request->tipe,
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Kategori keuangan berhasil diperbarui.',
            'data' => $kategori,
        ], 200);
    }

    /**
     * Menghapus kategori keuangan.
     */
    public function destroy(string $id)
    {
        $user = auth('api')->user();

        $kategori = KategoriKeuangan::where('id_user', $user->id)
            ->where('id_kategori', $id)
            ->first();

        if (!$kategori) {
            return response()->json([
                'status' => false,
                'message' => 'Kategori keuangan tidak ditemukan.',
            ], 404);
        }

        $kategori->delete();

        return response()->json([
            'status' => true,
            'message' => 'Kategori keuangan berhasil dihapus.',
        ], 200);
    }
}