<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\MahasiswaProfile;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;

class AuthController extends Controller
{
    /**
     * Register akun mahasiswa KampusMate
     */
    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'nama_lengkap' => 'required|string|max:100',
            'email'        => 'required|string|email|max:100|unique:users,email',
            'password'     => 'required|string|min:6',
            'nim'          => 'required|string|max:30|unique:mahasiswa_profiles,nim',
            'jurusan'      => 'nullable|string|max:100',
            'semester'     => 'nullable|integer|min:1|max:14',
            'kampus'       => 'nullable|string|max:100',
            'no_hp'        => 'nullable|string|max:20',
        ], [
            'nama_lengkap.required' => 'Nama lengkap wajib diisi.',
            'email.required'        => 'Email wajib diisi.',
            'email.email'           => 'Format email tidak valid.',
            'email.unique'          => 'Email sudah digunakan.',
            'password.required'     => 'Password wajib diisi.',
            'password.min'          => 'Password minimal 6 karakter.',
            'nim.required'          => 'NIM wajib diisi.',
            'nim.unique'            => 'NIM sudah digunakan.',
            'semester.integer'      => 'Semester harus berupa angka.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status'  => false,
                'message' => 'Validasi gagal.',
                'errors'  => $validator->errors(),
            ], 400);
        }

        DB::beginTransaction();

        try {
            $user = User::create([
                'name'     => $request->nama_lengkap,
                'email'    => $request->email,
                'password' => Hash::make($request->password),
            ]);

            $profile = MahasiswaProfile::create([
                'id_user'       => $user->id,
                'nama_lengkap'  => $request->nama_lengkap,
                'nim'           => $request->nim,
                'jurusan'       => $request->jurusan,
                'semester'      => $request->semester,
                'kampus'        => $request->kampus,
                'no_hp'         => $request->no_hp,
            ]);

            DB::commit();

            $token = auth('api')->login($user);

            return response()->json([
                'status'  => true,
                'message' => 'Register berhasil.',
                'data'    => [
                    'user' => [
                        'id'    => $user->id,
                        'name'  => $user->name,
                        'email' => $user->email,
                    ],
                    'profile' => [
                        'id_profile'    => $profile->id_profile,
                        'nama_lengkap'  => $profile->nama_lengkap,
                        'nim'           => $profile->nim,
                        'jurusan'       => $profile->jurusan,
                        'semester'      => $profile->semester,
                        'kampus'        => $profile->kampus,
                        'no_hp'         => $profile->no_hp,
                    ],
                    'authorization' => [
                        'token' => $token,
                        'type'  => 'bearer',
                    ],
                ],
            ], 201);

        } catch (\Exception $e) {
            DB::rollBack();

            return response()->json([
                'status'  => false,
                'message' => 'Register gagal.',
                'error'   => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Login mahasiswa KampusMate
     */
    public function login(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email'    => 'required|string|email',
            'password' => 'required|string',
        ], [
            'email.required'    => 'Email wajib diisi.',
            'email.email'       => 'Format email tidak valid.',
            'password.required' => 'Password wajib diisi.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status'  => false,
                'message' => 'Validasi gagal.',
                'errors'  => $validator->errors(),
            ], 400);
        }

        $credentials = $request->only('email', 'password');

        if (! $token = auth('api')->attempt($credentials)) {
            return response()->json([
                'status'  => false,
                'message' => 'Email atau password salah.',
            ], 401);
        }

        $user = auth('api')->user();
        $user->load('profile');

        return response()->json([
            'status'  => true,
            'message' => 'Login berhasil.',
            'data'    => [
                'user' => [
                    'id'    => $user->id,
                    'name'  => $user->name,
                    'email' => $user->email,
                ],
                'profile' => $user->profile,
                'authorization' => [
                    'token' => $token,
                    'type'  => 'bearer',
                ],
            ],
        ], 200);
    }

    /**
     * Menampilkan data user yang sedang login
     */
    public function me()
    {
        $user = auth('api')->user();
        $user->load('profile');

        return response()->json([
            'status'  => true,
            'message' => 'Data user berhasil diambil.',
            'data'    => [
                'user' => [
                    'id'    => $user->id,
                    'name'  => $user->name,
                    'email' => $user->email,
                ],
                'profile' => $user->profile,
            ],
        ], 200);
    }

    /**
     * Logout user
     */
    public function logout()
    {
        auth('api')->logout();

        return response()->json([
            'status'  => true,
            'message' => 'Logout berhasil.',
        ], 200);
    }

    /**
     * Refresh token JWT
     */
    public function refresh()
    {
        $token = auth('api')->refresh();

        return response()->json([
            'status'  => true,
            'message' => 'Token berhasil diperbarui.',
            'data'    => [
                'authorization' => [
                    'token' => $token,
                    'type'  => 'bearer',
                ],
            ],
        ], 200);
    }
}