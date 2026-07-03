<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Tymon\JWTAuth\Contracts\JWTSubject;

#[Fillable(['name', 'email', 'password'])]
#[Hidden(['password', 'remember_token'])]
class User extends Authenticatable implements JWTSubject
{
    /** @use HasFactory<UserFactory> */
    use HasFactory, Notifiable;

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
        ];
    }

    /**
     * Relasi ke tabel mahasiswa_profiles.
     * Satu user memiliki satu profil mahasiswa.
     */
    public function profile()
    {
        return $this->hasOne(MahasiswaProfile::class, 'id_user');
    }

    public function mataKuliahs()
    {
        return $this->hasMany(MataKuliah::class, 'id_user');
    }

    public function tugas()
{
    return $this->hasMany(Tugas::class, 'id_user');
}

public function catatan()
{
    return $this->hasMany(Catatan::class, 'id_user');
}

public function kategoriKeuangans()
{
    return $this->hasMany(KategoriKeuangan::class, 'id_user');
}

public function transaksiKeuangans()
{
    return $this->hasMany(TransaksiKeuangan::class, 'id_user');
}

public function anggaranBulanans()
{
    return $this->hasMany(AnggaranBulanan::class, 'id_user');
}
    /**
     * Get the identifier that will be stored in the JWT subject claim.
     */
    public function getJWTIdentifier(): mixed
    {
        return $this->getKey();
    }

    /**
     * Return a key value array containing any custom claims to be added to the JWT.
     */
    public function getJWTCustomClaims(): array
    {
        return [];
    }
}