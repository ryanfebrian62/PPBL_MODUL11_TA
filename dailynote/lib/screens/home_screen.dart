import 'package:flutter/material.dart';

import '../models/catatan.dart';
import '../services/catatan_service.dart';
import 'catatan_list_page.dart';
import 'form_catatan_screen.dart';
import 'profil_page.dart';

/// Halaman utama: AppBar "DailyNote" + BottomNavigationBar (Catatan & Profil).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  late Future<List<Catatan>> _futureCatatan;

  @override
  void initState() {
    super.initState();
    _futureCatatan = CatatanService.getAll();
  }

  /// Mengambil ulang data dari API (dipakai setelah tambah/edit/hapus).
  Future<void> _muatUlang() async {
    final future = CatatanService.getAll();
    setState(() => _futureCatatan = future);
    try {
      await future;
    } catch (_) {
      // Error sudah ditampilkan oleh FutureBuilder.
    }
  }

  Future<void> _bukaTambahCatatan() async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const FormCatatanScreen()),
    );
    if (berhasil == true) _muatUlang();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DailyNote')),
      body: IndexedStack(
        index: _index,
        children: [
          CatatanListPage(futureCatatan: _futureCatatan, onRefresh: _muatUlang),
          const ProfilPage(),
        ],
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton(
              tooltip: 'Tambah Catatan',
              onPressed: _bukaTambahCatatan,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.sticky_note_2_outlined), activeIcon: Icon(Icons.sticky_note_2), label: 'Catatan'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
