import 'package:flutter/material.dart';

import '../main.dart';

/// Halaman Profil: nama, NIM, dan kelas mahasiswa.
/// GANTI data di bawah dengan identitas Anda.
class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  static const String nama = 'M.Ryan Febrian';
  static const String nim = '707012400120';
  static const String kelas = 'D4SIKC4805';

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 12),
        const Center(
          child: CircleAvatar(
            radius: 52,
            backgroundColor: AppColors.primary,
            child: Icon(Icons.person, size: 60, color: Colors.white),
          ),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(nama, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 4),
        const Center(child: Text('Mahasiswa', style: TextStyle(color: Colors.black54))),
        const SizedBox(height: 28),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: const Column(
            children: [
              ListTile(leading: Icon(Icons.badge_outlined, color: AppColors.primary), title: Text('Nama'), subtitle: Text(nama)),
              Divider(height: 1),
              ListTile(leading: Icon(Icons.numbers, color: AppColors.primary), title: Text('NIM'), subtitle: Text(nim)),
              Divider(height: 1),
              ListTile(leading: Icon(Icons.class_outlined, color: AppColors.primary), title: Text('Kelas'), subtitle: Text(kelas)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text('DailyNote v1.0 · Tugas Akhir Praktikum Pemrograman Mobile',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black45)),
        ),
      ],
    );
  }
}
