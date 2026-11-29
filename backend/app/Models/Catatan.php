<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Catatan extends Model
{
    /** Nama tabel di Supabase (bukan bentuk jamak bahasa Inggris "catatans"). */
    protected $table = 'catatan';

    /** Kategori yang diperbolehkan. */
    public const KATEGORI = ['Kuliah', 'Tugas', 'Pribadi', 'Lainnya'];

    protected $fillable = [
        'judul',
        'isi',
        'tanggal',
        'kategori',
    ];

    protected function casts(): array
    {
        return [
            'tanggal' => 'date:Y-m-d',
            'created_at' => 'datetime',
            'updated_at' => 'datetime',
        ];
    }
}
