<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Membuat tabel "catatan" sesuai struktur pada Soal 1.
     */
    public function up(): void
    {
        Schema::create('catatan', function (Blueprint $table) {
            $table->id();                       // bigint, primary key, identity
            $table->string('judul');            // varchar
            $table->text('isi');                // text
            $table->date('tanggal');            // date
            $table->string('kategori', 50);     // varchar
            $table->timestamps();               // created_at & updated_at
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('catatan');
    }
};
