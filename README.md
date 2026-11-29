# DailyNote – Tugas Akhir Praktikum Pemrograman Mobile

Arsitektur: **Flutter (Android) → Laravel RESTful API (Vercel) → Supabase PostgreSQL**

```
TA_MODUL10/
├── backend/                       # Laravel 13 (RESTful API)
│   ├── api/index.php              # entry point untuk Vercel
│   ├── vercel.json                # konfigurasi runtime vercel-php@0.7.4 (PHP 8.3)
│   ├── app/Models/Catatan.php
│   ├── app/Http/Controllers/Api/CatatanController.php
│   ├── routes/api.php             # Route::apiResource('catatan', ...)
│   ├── database/supabase_catatan.sql
│   ├── database/migrations/..._create_catatan_table.php
│   ├── database/seeders/CatatanSeeder.php
│   ├── postman/DailyNote_API.postman_collection.json
│   └── tests/Feature/CatatanApiTest.php
└── dailynote/                     # Flutter
    └── lib/
        ├── main.dart              # ThemeData
        ├── config/api_config.dart # URL API Vercel  <-- GANTI
        ├── models/catatan.dart
        ├── services/catatan_service.dart   # http GET/POST/PUT/DELETE
        └── screens/ (splash, home, list, detail, form, profil)
```

## Endpoint

| Method | Endpoint | Status |
|---|---|---|
| GET | `/api/catatan` | 200 |
| GET | `/api/catatan/{id}` | 200 / 404 |
| POST | `/api/catatan` | 201 / 422 |
| PUT | `/api/catatan/{id}` | 200 / 404 / 422 |
| DELETE | `/api/catatan/{id}` | 204 (tanpa konten) / 404 |

Body POST/PUT (semua wajib): `judul`, `isi`, `tanggal` (YYYY-MM-DD), `kategori` (Kuliah | Tugas | Pribadi | Lainnya).

---

## Langkah 1 – Supabase

1. Buat project di <https://supabase.com> (simpan password database).
2. **SQL Editor → New query**, tempel isi `backend/database/supabase_catatan.sql`, lalu **Run**.
   Tabel `catatan` + 5 data contoh terbentuk, RLS aktif (tabel tidak terbuka ke publik).
   *(Alternatif: isi `.env` lalu `php artisan migrate --path=database/migrations/2026_11_29_150713_create_catatan_table.php` dan `php artisan db:seed`. Pilih salah satu saja.)*
3. Klik **Connect** (atas dashboard) → **Transaction pooler**. Catat host, port (6543), user (`postgres.xxxxx`).
   Gunakan pooler, bukan *Direct connection*, karena direct connection hanya IPv6 dan tidak bisa diakses dari Vercel.

## Langkah 2 – Laravel lokal

```bash
cd backend
composer install
# .env sudah ada; isi DB_HOST, DB_USERNAME, DB_PASSWORD dari Supabase
php artisan serve
# buka http://127.0.0.1:8000/api/catatan
php artisan test          # 8 test endpoint (memakai SQLite in-memory)
```

## Langkah 3 – GitHub + Vercel

1. Push folder project ke GitHub. File `.env` sudah ada di `.gitignore` – **jangan di-commit**.
2. Di Vercel: **Add New → Project → Import** repo tersebut.
   - **Root Directory:** `backend` (jika repo berisi kedua folder)
   - **Framework Preset:** Other
3. **Settings → Environment Variables**, tambahkan:

   | Key | Value |
   |---|---|
   | `APP_KEY` | salin dari `backend/.env` (`base64:...`) |
   | `APP_URL` | `https://<nama-project>.vercel.app` |
   | `DB_CONNECTION` | `pgsql` |
   | `DB_HOST` | `aws-0-<region>.pooler.supabase.com` |
   | `DB_PORT` | `6543` |
   | `DB_DATABASE` | `postgres` |
   | `DB_USERNAME` | `postgres.<project-ref>` |
   | `DB_PASSWORD` | password database Supabase |
   | `DB_SSLMODE` | `require` |

4. Deploy (atau **Redeploy** setelah mengisi env). Cek `https://<nama-project>.vercel.app/api/catatan`.
5. Uji dengan Postman: import `backend/postman/DailyNote_API.postman_collection.json`, ubah variabel `base_url`.

Indikator keberhasilan: matikan `php artisan serve` — URL Vercel tetap berfungsi.

## Langkah 4 – Flutter

1. Ubah `defaultValue` di `dailynote/lib/config/api_config.dart` menjadi `https://<nama-project>.vercel.app/api`.
2. Ubah nama, NIM, dan kelas di `dailynote/lib/screens/profil_page.dart`.
3. Jalankan:

```bash
cd dailynote
flutter pub get
flutter run
```

## Checklist pengujian (bagian F)

1. Buka aplikasi → daftar dari Supabase tampil.
2. Tambah catatan (FAB +) → cek baris baru di Supabase Table Editor.
3. Tap catatan → detail lengkap.
4. Edit → data di Supabase berubah.
5. Hapus → AlertDialog (Batal/Hapus) → data hilang dari Supabase.
6. Tutup & buka ulang aplikasi → data tetap ada.
7. Matikan server Laravel lokal → aplikasi tetap berfungsi (pakai Vercel).
8. Matikan internet → muncul pesan "Tidak ada koneksi internet" + tombol Coba Lagi.
