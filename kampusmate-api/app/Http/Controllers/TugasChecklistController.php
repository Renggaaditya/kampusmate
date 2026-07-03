<?php

namespace App\Http\Controllers;

use App\Models\Tugas;
use App\Models\TugasChecklist;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class TugasChecklistController extends Controller
{
    /**
     * Menampilkan semua checklist berdasarkan tugas.
     */
    public function index(string $id_tugas)
    {
        $user = auth('api')->user();

        $tugas = Tugas::where('id_user', $user->id)
            ->where('id_tugas', $id_tugas)
            ->first();

        if (!$tugas) {
            return response()->json([
                'status' => false,
                'message' => 'Tugas tidak ditemukan.',
            ], 404);
        }

        $checklists = TugasChecklist::where('id_tugas', $id_tugas)
            ->orderBy('created_at', 'asc')
            ->get();

        return response()->json([
            'status' => true,
            'message' => 'Data checklist berhasil diambil.',
            'data' => $checklists,
        ], 200);
    }

    /**
     * Menambahkan checklist ke tugas.
     */
    public function store(Request $request, string $id_tugas)
    {
        $user = auth('api')->user();

        $tugas = Tugas::where('id_user', $user->id)
            ->where('id_tugas', $id_tugas)
            ->first();

        if (!$tugas) {
            return response()->json([
                'status' => false,
                'message' => 'Tugas tidak ditemukan.',
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'isi_checklist' => 'required|string|max:150',
        ], [
            'isi_checklist.required' => 'Isi checklist wajib diisi.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors(),
            ], 400);
        }

        $checklist = TugasChecklist::create([
            'id_tugas' => $id_tugas,
            'isi_checklist' => $request->isi_checklist,
            'status_selesai' => false,
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Checklist berhasil ditambahkan.',
            'data' => $checklist,
        ], 201);
    }

    /**
     * Mengubah checklist.
     */
    public function update(Request $request, string $id_checklist)
    {
        $user = auth('api')->user();

        $checklist = TugasChecklist::with('tugas')
            ->where('id_checklist', $id_checklist)
            ->first();

        if (!$checklist || $checklist->tugas->id_user !== $user->id) {
            return response()->json([
                'status' => false,
                'message' => 'Checklist tidak ditemukan.',
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'isi_checklist' => 'required|string|max:150',
        ], [
            'isi_checklist.required' => 'Isi checklist wajib diisi.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors(),
            ], 400);
        }

        $checklist->update([
            'isi_checklist' => $request->isi_checklist,
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Checklist berhasil diperbarui.',
            'data' => $checklist,
        ], 200);
    }

    /**
     * Mengubah status checklist selesai/belum.
     */
    public function updateStatus(Request $request, string $id_checklist)
    {
        $user = auth('api')->user();

        $checklist = TugasChecklist::with('tugas')
            ->where('id_checklist', $id_checklist)
            ->first();

        if (!$checklist || $checklist->tugas->id_user !== $user->id) {
            return response()->json([
                'status' => false,
                'message' => 'Checklist tidak ditemukan.',
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'status_selesai' => 'required|boolean',
        ], [
            'status_selesai.required' => 'Status checklist wajib diisi.',
            'status_selesai.boolean' => 'Status checklist harus true atau false.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal.',
                'errors' => $validator->errors(),
            ], 400);
        }

        $checklist->update([
            'status_selesai' => $request->status_selesai,
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Status checklist berhasil diperbarui.',
            'data' => $checklist,
        ], 200);
    }

    /**
     * Menghapus checklist.
     */
    public function destroy(string $id_checklist)
    {
        $user = auth('api')->user();

        $checklist = TugasChecklist::with('tugas')
            ->where('id_checklist', $id_checklist)
            ->first();

        if (!$checklist || $checklist->tugas->id_user !== $user->id) {
            return response()->json([
                'status' => false,
                'message' => 'Checklist tidak ditemukan.',
            ], 404);
        }

        $checklist->delete();

        return response()->json([
            'status' => true,
            'message' => 'Checklist berhasil dihapus.',
        ], 200);
    }
}