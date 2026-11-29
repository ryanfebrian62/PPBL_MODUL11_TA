import 'package:flutter/material.dart';

import '../main.dart';
import '../models/catatan.dart';
import '../services/catatan_service.dart';
import 'form_catatan_screen.dart';

/// Halaman detail: mengambil data berdasarkan ID melalui RESTful API,
/// serta menyediakan tombol Edit dan Hapus.
class DetailCatatanScreen extends StatefulWidget {
  final int id;

  const DetailCatatanScreen({super.key, required this.id});

  @override
  State<DetailCatatanScreen> createState() => _DetailCatatanScreenState();
}

class _DetailCatatanScreenState extends State<DetailCatatanScreen> {
  late Future<Catatan> _futureDetail;
  bool _berubah = false; // true jika catatan diedit, agar daftar ikut diperbarui
  bool _menghapus = false;

  @override
  void initState() {
    super.initState();
    _futureDetail = CatatanService.getById(widget.id);
  }

  void _muatUlang() {
    setState(() => _futureDetail = CatatanService.getById(widget.id));
  }

  Future<void> _edit(Catatan catatan) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormCatatanScreen(catatan: catatan)),
    );
    if (berhasil == true) {
      _berubah = true;
      _muatUlang();
    }
  }

  Future<void> _konfirmasiHapus() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 32),
        title: const Text('Hapus Catatan?'),
        content: const Text('Apakah Anda yakin ingin menghapus catatan ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    setState(() => _menghapus = true);
    try {
      await CatatanService.delete(widget.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catatan berhasil dihapus'), backgroundColor: Colors.green),
      );
      Navigator.pop(context, true); // kembali & minta daftar diperbarui
    } catch (e) {
      if (!mounted) return;
      setState(() => _menghapus = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', '')), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _berubah); // Navigator.pop() untuk kembali
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Detail Catatan')),
        body: FutureBuilder<Catatan>(
          future: _futureDetail,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 56, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text(snapshot.error.toString().replaceFirst('Exception: ', ''), textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(onPressed: _muatUlang, icon: const Icon(Icons.refresh), label: const Text('Coba Lagi')),
                    ],
                  ),
                ),
              );
            }

            final c = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(c.judul, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(
                  '${formatTanggalPanjang(c.tanggal)} · ${c.kategori}',
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                ),
                const Divider(height: 32),
                Text(c.isi, style: const TextStyle(fontSize: 16, height: 1.5)),
                const SizedBox(height: 24),
                _InfoBaris(label: 'ID', nilai: '${c.id}'),
                _InfoBaris(label: 'Kategori', nilai: c.kategori),
                _InfoBaris(label: 'Tanggal', nilai: formatTanggalPanjang(c.tanggal)),
                if (c.createdAt != null) _InfoBaris(label: 'Dibuat', nilai: formatWaktu(c.createdAt!)),
                if (c.updatedAt != null) _InfoBaris(label: 'Diperbarui', nilai: formatWaktu(c.updatedAt!)),
                const SizedBox(height: 28),
                ElevatedButton.icon(
                  onPressed: _menghapus ? null : () => _edit(c),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _menghapus ? null : _konfirmasiHapus,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD32F2F)),
                  icon: _menghapus
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.delete),
                  label: const Text('Hapus'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _InfoBaris extends StatelessWidget {
  final String label;
  final String nilai;

  const _InfoBaris({required this.label, required this.nilai});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(color: Colors.black54))),
          Expanded(child: Text(nilai, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
