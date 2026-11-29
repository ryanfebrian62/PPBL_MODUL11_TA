<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Catatan;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Validation\Rule;

class CatatanController extends Controller
{
    /**
     * GET /api/catatan — mengambil semua catatan (200 OK).
     */
    public function index(): JsonResponse
    {
        $catatan = Catatan::orderByDesc('tanggal')->orderByDesc('id')->get();

        return response()->json([
            'success' => true,
            'message' => 'Daftar catatan berhasil diambil',
            'data' => $catatan,
        ], 200);
    }

    /**
     * POST /api/catatan — menambahkan catatan (201 Created / 422 jika validasi gagal).
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate($this->rules(), $this->messages());

        $catatan = Catatan::create($validated);

        return response()->json([
            'success' => true,
            'message' => 'Catatan berhasil ditambahkan',
            'data' => $catatan,
        ], 201);
    }

    /**
     * GET /api/catatan/{id} — mengambil detail catatan (200 OK / 404 Not Found).
     */
    public function show(string $id): JsonResponse
    {
        $catatan = Catatan::find($id);

        if (! $catatan) {
            return $this->notFound();
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail catatan berhasil diambil',
            'data' => $catatan,
        ], 200);
    }

    /**
     * PUT /api/catatan/{id} — memperbarui catatan (200 OK / 404 / 422).
     */
    public function update(Request $request, string $id): JsonResponse
    {
        $catatan = Catatan::find($id);

        if (! $catatan) {
            return $this->notFound();
        }

        $validated = $request->validate($this->rules(), $this->messages());

        $catatan->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Catatan berhasil diperbarui',
            'data' => $catatan->fresh(),
        ], 200);
    }

    /**
     * DELETE /api/catatan/{id} — menghapus catatan (204 No Content / 404).
     */
    public function destroy(string $id): JsonResponse|Response
    {
        $catatan = Catatan::find($id);

        if (! $catatan) {
            return $this->notFound();
        }

        $catatan->delete();

        return response()->noContent(); // 204, tanpa body
    }

    /** Aturan validasi input: seluruh field wajib diisi. */
    private function rules(): array
    {
        return [
            'judul' => ['required', 'string', 'max:255'],
            'isi' => ['required', 'string'],
            'tanggal' => ['required', 'date_format:Y-m-d'],
            'kategori' => ['required', 'string', Rule::in(Catatan::KATEGORI)],
        ];
    }

    private function messages(): array
    {
        return [
            'required' => ':attribute wajib diisi.',
            'max' => ':attribute maksimal :max karakter.',
            'tanggal.date_format' => 'Format tanggal harus YYYY-MM-DD.',
            'kategori.in' => 'Kategori harus salah satu dari: '.implode(', ', Catatan::KATEGORI).'.',
        ];
    }

    private function notFound(): JsonResponse
    {
        return response()->json([
            'success' => false,
            'message' => 'Catatan tidak ditemukan',
        ], 404);
    }
}
