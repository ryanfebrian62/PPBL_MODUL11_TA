<?php

namespace Tests\Feature;

use App\Models\Catatan;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CatatanApiTest extends TestCase
{
    use RefreshDatabase;

    private array $payload = [
        'judul' => 'Belajar Flutter',
        'isi' => 'Mempelajari RESTful API',
        'tanggal' => '2026-11-25',
        'kategori' => 'Kuliah',
    ];

    public function test_index_mengembalikan_semua_catatan(): void
    {
        $this->seed();

        $this->getJson('/api/catatan')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(5, 'data')
            ->assertJsonStructure(['data' => [['id', 'judul', 'isi', 'tanggal', 'kategori', 'created_at', 'updated_at']]]);
    }

    public function test_store_menambahkan_catatan(): void
    {
        $this->postJson('/api/catatan', $this->payload)
            ->assertCreated()
            ->assertJsonPath('data.judul', 'Belajar Flutter')
            ->assertJsonPath('data.tanggal', '2026-11-25');

        $this->assertDatabaseHas('catatan', ['judul' => 'Belajar Flutter']);
    }

    public function test_store_validasi_input_wajib(): void
    {
        $this->postJson('/api/catatan', [])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['judul', 'isi', 'tanggal', 'kategori']);

        $this->postJson('/api/catatan', [...$this->payload, 'kategori' => 'Hobi'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['kategori']);
    }

    public function test_show_detail_dan_404(): void
    {
        $catatan = Catatan::create($this->payload);

        $this->getJson("/api/catatan/{$catatan->id}")
            ->assertOk()
            ->assertJsonPath('data.id', $catatan->id);

        $this->getJson('/api/catatan/9999')
            ->assertNotFound()
            ->assertJsonPath('success', false);
    }

    public function test_update_memperbarui_catatan(): void
    {
        $catatan = Catatan::create($this->payload);

        $this->putJson("/api/catatan/{$catatan->id}", [...$this->payload, 'judul' => 'Belajar REST API'])
            ->assertOk()
            ->assertJsonPath('data.judul', 'Belajar REST API');

        $this->assertDatabaseHas('catatan', ['id' => $catatan->id, 'judul' => 'Belajar REST API']);
    }

    public function test_destroy_menghapus_catatan(): void
    {
        $catatan = Catatan::create($this->payload);

        $this->deleteJson("/api/catatan/{$catatan->id}")->assertNoContent();
        $this->assertDatabaseMissing('catatan', ['id' => $catatan->id]);

        $this->deleteJson("/api/catatan/{$catatan->id}")->assertNotFound();
    }
}
