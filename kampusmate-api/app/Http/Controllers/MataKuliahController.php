<?php

namespace App\Http\Controllers;

use App\Models\MataKuliah;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class MataKuliahController extends Controller
{
    /**
     * Menampilkan semua mata kuliah milik user yang sedang login.
     */
    public function index()
    {
        $user = auth('api')->user();

        $mataKuliah = MataKuliah::where('id_user', $user->id)
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json([
            'status' => true,
            'message' => 'Data mata kuliah berhasil diambil.',
            'data' => $mataKuliah,
        ], 200);
    }

    /**
     * Menyimpan mata kuliah baru.
     */
    public function store(Request $request)
    {
        $user = auth('api')->user();

        $validator = Validator::make($request->all(), [
            'nama_mata_kuliah' => 'required|string|max:100',
            'nama_dosen'       => 'nullable|string|max:100',
            'hari'             => 'nullable|string|max:20',
            'jam_mulai'        => 'nullable|date_format:H:i',
            'jam_selesai'      => 'nullable|date_format:H:i',
            'ruangan'          => 'nullable|string|max:50',
            'warna_label'      => 'nullable|string|max:20',
        ], [
            'nama_mata_kuliah.required' => 'Nama mata kuliah wajib diisi.',
            'jam_mulai.date_format'     => 'Format jam mulai harus HH:MM.',
            'jam_selesai.date_format'   => 'Format jam selesai harus HH:MM.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors(),
            ], 400);
        }

        $mataKuliah = MataKuliah::create([
            'id_user'           => $user->id,
            'nama_mata_kuliah'  => $request->nama_mata_kuliah,
            'nama_dosen'        => $request->nama_dosen,
            'hari'              => $request->hari,
            'jam_mulai'         => $request->jam_mulai,
            'jam_selesai'       => $request->jam_selesai,
            'ruangan'           => $request->ruangan,
            'warna_label'       => $request->warna_label,
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Mata kuliah berhasil ditambahkan.',
            'data' => $mataKuliah,
        ], 201);
    }

    /**
     * Menampilkan detail mata kuliah.
     */
    public function show(string $id)
    {
        $user = auth('api')->user();

        $mataKuliah = MataKuliah::where('id_user', $user->id)
            ->where('id_mata_kuliah', $id)
            ->first();

        if (!$mataKuliah) {
            return response()->json([
                'status' => false,
                'message' => 'Mata kuliah tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'status' => true,
            'message' => 'Detail mata kuliah berhasil diambil.',
            'data' => $mataKuliah,
        ], 200);
    }

    /**
     * Mengubah mata kuliah.
     */
    public function update(Request $request, string $id)
    {
        $user = auth('api')->user();

        $mataKuliah = MataKuliah::where('id_user', $user->id)
            ->where('id_mata_kuliah', $id)
            ->first();

        if (!$mataKuliah) {
            return response()->json([
                'status' => false,
                'message' => 'Mata kuliah tidak ditemukan.',
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'nama_mata_kuliah' => 'required|string|max:100',
            'nama_dosen'       => 'nullable|string|max:100',
            'hari'             => 'nullable|string|max:20',
            'jam_mulai'        => 'nullable|date_format:H:i',
            'jam_selesai'      => 'nullable|date_format:H:i',
            'ruangan'          => 'nullable|string|max:50',
            'warna_label'      => 'nullable|string|max:20',
        ], [
            'nama_mata_kuliah.required' => 'Nama mata kuliah wajib diisi.',
            'jam_mulai.date_format'     => 'Format jam mulai harus HH:MM.',
            'jam_selesai.date_format'   => 'Format jam selesai harus HH:MM.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors(),
            ], 400);
        }

        $mataKuliah->update([
            'nama_mata_kuliah'  => $request->nama_mata_kuliah,
            'nama_dosen'        => $request->nama_dosen,
            'hari'              => $request->hari,
            'jam_mulai'         => $request->jam_mulai,
            'jam_selesai'       => $request->jam_selesai,
            'ruangan'           => $request->ruangan,
            'warna_label'       => $request->warna_label,
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Mata kuliah berhasil diperbarui.',
            'data' => $mataKuliah,
        ], 200);
    }

    /**
     * Menghapus mata kuliah.
     */
    public function destroy(string $id)
    {
        $user = auth('api')->user();

        $mataKuliah = MataKuliah::where('id_user', $user->id)
            ->where('id_mata_kuliah', $id)
            ->first();

        if (!$mataKuliah) {
            return response()->json([
                'status' => false,
                'message' => 'Mata kuliah tidak ditemukan.',
            ], 404);
        }

        $mataKuliah->delete();

        return response()->json([
            'status' => true,
            'message' => 'Mata kuliah berhasil dihapus.',
        ], 200);
    }
}