<?php

namespace Database\Seeders;

use App\Models\Catatan;
use Illuminate\Database\Seeder;

class CatatanSeeder extends Seeder
{
    /**
     * Minimal lima data catatan (contoh data pada Soal 1).
     */
    public function run(): void
    {
        $data = [
            ['judul' => 'Belajar Flutter', 'isi' => 'Mempelajari RESTful API', 'tanggal' => '2026-11-25', 'kategori' => 'Kuliah'],
            ['judul' => 'Tugas Database', 'isi' => 'Mengerjakan latihan SQL', 'tanggal' => '2026-11-25', 'kategori' => 'Tugas'],
            ['judul' => 'Olahraga Pagi', 'isi' => 'Jogging selama 30 menit', 'tanggal' => '2026-11-26', 'kategori' => 'Pribadi'],
            ['judul' => 'Rapat Kelompok', 'isi' => 'Membahas tugas akhir', 'tanggal' => '2026-11-27', 'kategori' => 'Kuliah'],
            ['judul' => 'Belanja Bulanan', 'isi' => 'Membeli kebutuhan kos', 'tanggal' => '2026-11-28', 'kategori' => 'Pribadi'],
        ];

        foreach ($data as $item) {
            Catatan::create($item);
        }
    }
}
