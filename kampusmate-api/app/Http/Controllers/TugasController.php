<?php

namespace App\Http\Controllers;

use App\Models\Tugas;
use App\Models\MataKuliah;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class TugasController extends Controller
{
    /**
     * Menampilkan semua tugas milik user yang sedang login.
     */
    public function index()
    {
        $user = auth('api')->user();

        $tugas = Tugas::with('mataKuliah')
            ->where('id_user', $user->id)
            ->orderBy('deadline', 'asc')
            ->get();

        return response()->json([
            'status' => true,
            'message' => 'Data tugas berhasil diambil.',
            'data' => $tugas,
        ], 200);
    }

    /**
     * Menyimpan tugas baru.
     */
    public function store(Request $request)
    {
        $user = auth('api')->user();

        $validator = Validator::make($request->all(), [
            'id_mata_kuliah' => 'required|integer|exists:mata_kuliahs,id_mata_kuliah',
            'judul_tugas'    => 'required|string|max:150',
            'deskripsi'      => 'nullable|string',
            'deadline'       => 'nullable|date',
            'prioritas'      => 'nullable|in:rendah,sedang,tinggi',
            'status'         => 'nullable|in:belum,proses,selesai,terlambat',
            'reminder_at'    => 'nullable|date',
        ], [
            'id_mata_kuliah.required' => 'Mata kuliah wajib dipilih.',
            'id_mata_kuliah.exists'   => 'Mata kuliah tidak ditemukan.',
            'judul_tugas.required'    => 'Judul tugas wajib diisi.',
            'prioritas.in'            => 'Prioritas harus rendah, sedang, atau tinggi.',
            'status.in'               => 'Status harus belum, proses, selesai, atau terlambat.',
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

        $tugas = Tugas::create([
            'id_user'          => $user->id,
            'id_mata_kuliah'   => $request->id_mata_kuliah,
            'judul_tugas'      => $request->judul_tugas,
            'deskripsi'        => $request->deskripsi,
            'deadline'         => $request->deadline,
            'prioritas'        => $request->prioritas ?? 'sedang',
            'status'           => $request->status ?? 'belum',
            'reminder_at'      => $request->reminder_at,
        ]);

        $tugas->load('mataKuliah');

        return response()->json([
            'status' => true,
            'message' => 'Tugas berhasil ditambahkan.',
            'data' => $tugas,
        ], 201);
    }

    /**
     * Menampilkan detail tugas.
     */
    public function show(string $id)
    {
        $user = auth('api')->user();

        $tugas = Tugas::with('mataKuliah')
            ->where('id_user', $user->id)
            ->where('id_tugas', $id)
            ->first();

        if (!$tugas) {
            return response()->json([
                'status' => false,
                'message' => 'Tugas tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'status' => true,
            'message' => 'Detail tugas berhasil diambil.',
            'data' => $tugas,
        ], 200);
    }

    /**
     * Mengubah tugas.
     */
    public function update(Request $request, string $id)
    {
        $user = auth('api')->user();

        $tugas = Tugas::where('id_user', $user->id)
            ->where('id_tugas', $id)
            ->first();

        if (!$tugas) {
            return response()->json([
                'status' => false,
                'message' => 'Tugas tidak ditemukan.',
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'id_mata_kuliah' => 'required|integer|exists:mata_kuliahs,id_mata_kuliah',
            'judul_tugas'    => 'required|string|max:150',
            'deskripsi'      => 'nullable|string',
            'deadline'       => 'nullable|date',
            'prioritas'      => 'nullable|in:rendah,sedang,tinggi',
            'status'         => 'nullable|in:belum,proses,selesai,terlambat',
            'reminder_at'    => 'nullable|date',
        ], [
            'id_mata_kuliah.required' => 'Mata kuliah wajib dipilih.',
            'id_mata_kuliah.exists'   => 'Mata kuliah tidak ditemukan.',
            'judul_tugas.required'    => 'Judul tugas wajib diisi.',
            'prioritas.in'            => 'Prioritas harus rendah, sedang, atau tinggi.',
            'status.in'               => 'Status harus belum, proses, selesai, atau terlambat.',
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

        $tugas->update([
            'id_mata_kuliah'   => $request->id_mata_kuliah,
            'judul_tugas'      => $request->judul_tugas,
            'deskripsi'        => $request->deskripsi,
            'deadline'         => $request->deadline,
            'prioritas'        => $request->prioritas ?? $tugas->prioritas,
            'status'           => $request->status ?? $tugas->status,
            'reminder_at'      => $request->reminder_at,
        ]);

        $tugas->load('mataKuliah');

        return response()->json([
            'status' => true,
            'message' => 'Tugas berhasil diperbarui.',
            'data' => $tugas,
        ], 200);
    }

    /**
     * Menghapus tugas.
     */
    public function destroy(string $id)
    {
        $user = auth('api')->user();

        $tugas = Tugas::where('id_user', $user->id)
            ->where('id_tugas', $id)
            ->first();

        if (!$tugas) {
            return response()->json([
                'status' => false,
                'message' => 'Tugas tidak ditemukan.',
            ], 404);
        }

        $tugas->delete();

        return response()->json([
            'status' => true,
            'message' => 'Tugas berhasil dihapus.',
        ], 200);
    }

    /**
     * Mengubah status tugas saja.
     */
    public function updateStatus(Request $request, string $id)
    {
        $user = auth('api')->user();

        $validator = Validator::make($request->all(), [
            'status' => 'required|in:belum,proses,selesai,terlambat',
        ], [
            'status.required' => 'Status wajib diisi.',
            'status.in'       => 'Status harus belum, proses, selesai, atau terlambat.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors(),
            ], 400);
        }

        $tugas = Tugas::where('id_user', $user->id)
            ->where('id_tugas', $id)
            ->first();

        if (!$tugas) {
            return response()->json([
                'status' => false,
                'message' => 'Tugas tidak ditemukan.',
            ], 404);
        }

        $tugas->update([
            'status' => $request->status,
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Status tugas berhasil diperbarui.',
            'data' => $tugas,
        ], 200);
    }
}