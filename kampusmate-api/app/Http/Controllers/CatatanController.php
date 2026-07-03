<?php

namespace App\Http\Controllers;

use App\Models\Catatan;
use App\Models\MataKuliah;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class CatatanController extends Controller
{
    /**
     * Menampilkan semua catatan milik user yang sedang login.
     */
    public function index()
    {
        $user = auth('api')->user();

        $catatan = Catatan::with('mataKuliah')
            ->where('id_user', $user->id)
            ->orderBy('updated_at', 'desc')
            ->get();

        return response()->json([
            'status' => true,
            'message' => 'Data catatan berhasil diambil.',
            'data' => $catatan,
        ], 200);
    }

    /**
     * Menyimpan catatan baru.
     */
    public function store(Request $request)
    {
        $user = auth('api')->user();

        $validator = Validator::make($request->all(), [
            'id_mata_kuliah' => 'required|integer|exists:mata_kuliahs,id_mata_kuliah',
            'judul_catatan'  => 'required|string|max:150',
            'isi_catatan'    => 'nullable|string',
            'is_favorite'    => 'nullable|boolean',
        ], [
            'id_mata_kuliah.required' => 'Mata kuliah wajib dipilih.',
            'id_mata_kuliah.exists'   => 'Mata kuliah tidak ditemukan.',
            'judul_catatan.required'  => 'Judul catatan wajib diisi.',
            'is_favorite.boolean'     => 'Favorite harus bernilai true atau false.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors(),
            ], 400);
        }

        $mataKuliah = MataKuliah::where('id_user', $user->id)
            ->where('id_mata_kuliah', $request->id_mata_kuliah)
            ->first();

        if (!$mataKuliah) {
            return response()->json([
                'status' => false,
                'message' => 'Mata kuliah tidak valid untuk user ini.',
            ], 403);
        }

        $catatan = Catatan::create([
            'id_user'         => $user->id,
            'id_mata_kuliah'  => $request->id_mata_kuliah,
            'judul_catatan'   => $request->judul_catatan,
            'isi_catatan'     => $request->isi_catatan,
            'is_favorite'     => $request->is_favorite ?? false,
        ]);

        $catatan->load('mataKuliah');

        return response()->json([
            'status' => true,
            'message' => 'Catatan berhasil ditambahkan.',
            'data' => $catatan,
        ], 201);
    }

    /**
     * Menampilkan detail catatan.
     */
    public function show(string $id)
    {
        $user = auth('api')->user();

        $catatan = Catatan::with('mataKuliah')
            ->where('id_user', $user->id)
            ->where('id_catatan', $id)
            ->first();

        if (!$catatan) {
            return response()->json([
                'status' => false,
                'message' => 'Catatan tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'status' => true,
            'message' => 'Detail catatan berhasil diambil.',
            'data' => $catatan,
        ], 200);
    }

    /**
     * Mengubah catatan.
     */
    public function update(Request $request, string $id)
    {
        $user = auth('api')->user();

        $catatan = Catatan::where('id_user', $user->id)
            ->where('id_catatan', $id)
            ->first();

        if (!$catatan) {
            return response()->json([
                'status' => false,
                'message' => 'Catatan tidak ditemukan.',
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'id_mata_kuliah' => 'required|integer|exists:mata_kuliahs,id_mata_kuliah',
            'judul_catatan'  => 'required|string|max:150',
            'isi_catatan'    => 'nullable|string',
            'is_favorite'    => 'nullable|boolean',
        ], [
            'id_mata_kuliah.required' => 'Mata kuliah wajib dipilih.',
            'id_mata_kuliah.exists'   => 'Mata kuliah tidak ditemukan.',
            'judul_catatan.required'  => 'Judul catatan wajib diisi.',
            'is_favorite.boolean'     => 'Favorite harus bernilai true atau false.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors(),
            ], 400);
        }

        $mataKuliah = MataKuliah::where('id_user', $user->id)
            ->where('id_mata_kuliah', $request->id_mata_kuliah)
            ->first();

        if (!$mataKuliah) {
            return response()->json([
                'status' => false,
                'message' => 'Mata kuliah tidak valid untuk user ini.',
            ], 403);
        }

        $catatan->update([
            'id_mata_kuliah' => $request->id_mata_kuliah,
            'judul_catatan'  => $request->judul_catatan,
            'isi_catatan'    => $request->isi_catatan,
            'is_favorite'    => $request->is_favorite ?? $catatan->is_favorite,
        ]);

        $catatan->load('mataKuliah');

        return response()->json([
            'status' => true,
            'message' => 'Catatan berhasil diperbarui.',
            'data' => $catatan,
        ], 200);
    }

    /**
     * Menghapus catatan.
     */
    public function destroy(string $id)
    {
        $user = auth('api')->user();

        $catatan = Catatan::where('id_user', $user->id)
            ->where('id_catatan', $id)
            ->first();

        if (!$catatan) {
            return response()->json([
                'status' => false,
                'message' => 'Catatan tidak ditemukan.',
            ], 404);
        }

        $catatan->delete();

        return response()->json([
            'status' => true,
            'message' => 'Catatan berhasil dihapus.',
        ], 200);
    }

    /**
     * Mengubah status favorite catatan.
     */
    public function toggleFavorite(string $id)
    {
        $user = auth('api')->user();

        $catatan = Catatan::where('id_user', $user->id)
            ->where('id_catatan', $id)
            ->first();

        if (!$catatan) {
            return response()->json([
                'status' => false,
                'message' => 'Catatan tidak ditemukan.',
            ], 404);
        }

        $catatan->update([
            'is_favorite' => !$catatan->is_favorite,
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Status favorite catatan berhasil diperbarui.',
            'data' => $catatan,
        ], 200);
    }
}