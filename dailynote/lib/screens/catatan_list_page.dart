import 'package:flutter/material.dart';

import '../models/catatan.dart';
import 'detail_catatan_screen.dart';

/// Warna kartu berdasarkan kategori.
Color warnaKategori(String kategori) {
  switch (kategori) {
    case 'Kuliah':
      return const Color(0xFFECE7FB);
    case 'Tugas':
      return const Color(0xFFFCF1CC);
    case 'Pribadi':
      return const Color(0xFFE1F6E6);
    default:
      return const Color(0xFFE3EEFB);
  }
}

/// Halaman daftar catatan: FutureBuilder + ListView.builder.
class CatatanListPage extends StatelessWidget {
  final Future<List<Catatan>> futureCatatan;
  final Future<void> Function() onRefresh;

  const CatatanListPage({super.key, required this.futureCatatan, required this.onRefresh});

  Future<void> _bukaDetail(BuildContext context, Catatan catatan) async {
    // Navigator.push ke halaman detail; hasil true = data diubah/dihapus.
    final berubah = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => DetailCatatanScreen(id: catatan.id!)),
    );
    if (berubah == true) onRefresh();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Catatan>>(
      future: futureCatatan,
      builder: (context, snapshot) {
        // 1. Indikator loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // 2. Pesan kesalahan koneksi
        if (snapshot.hasError) {
          return _PesanStatus(
            icon: Icons.wifi_off_rounded,
            judul: 'Gagal memuat catatan',
            pesan: snapshot.error.toString().replaceFirst('Exception: ', ''),
            onCobaLagi: onRefresh,
          );
        }

        final data = snapshot.data ?? [];

        // 3. Pesan data kosong
        if (data.isEmpty) {
          return _PesanStatus(
            icon: Icons.note_alt_outlined,
            judul: 'Belum ada catatan',
            pesan: 'Tekan tombol + untuk menambahkan catatan pertama Anda.',
            onCobaLagi: onRefresh,
          );
        }

        // 4. Daftar catatan
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
            itemCount: data.length,
            itemBuilder: (context, index) {
              final c = data[index];
              return Card(
                color: warnaKategori(c.kategori),
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _bukaDetail(context, c),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.judul, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        // Ringkasan isi (maks. 2 baris)
                        Text(c.isi, maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 14, color: Colors.black54),
                            const SizedBox(width: 4),
                            Text(formatTanggalPanjang(c.tanggal), style: const TextStyle(fontSize: 12, color: Colors.black54)),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(c.kategori, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _PesanStatus extends StatelessWidget {
  final IconData icon;
  final String judul;
  final String pesan;
  final VoidCallback onCobaLagi;

  const _PesanStatus({required this.icon, required this.judul, required this.pesan, required this.onCobaLagi});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            Text(judul, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(pesan, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 16),
            OutlinedButton.icon(onPressed: onCobaLagi, icon: const Icon(Icons.refresh), label: const Text('Coba Lagi')),
          ],
        ),
      ),
    );
  }
}
