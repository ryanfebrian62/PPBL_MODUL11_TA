import 'package:flutter/material.dart';

import '../models/catatan.dart';
import '../services/catatan_service.dart';

/// Form Tambah Catatan (POST) dan Edit Catatan (PUT).
/// Jika [catatan] diisi, form berjalan dalam mode edit dan sudah terisi data sebelumnya.
class FormCatatanScreen extends StatefulWidget {
  final Catatan? catatan;

  const FormCatatanScreen({super.key, this.catatan});

  @override
  State<FormCatatanScreen> createState() => _FormCatatanScreenState();
}

class _FormCatatanScreenState extends State<FormCatatanScreen> {
  final _judulController = TextEditingController();
  final _isiController = TextEditingController();
  DateTime? _tanggal;
  String? _kategori;
  bool _menyimpan = false;

  bool get _modeEdit => widget.catatan != null;

  @override
  void initState() {
    super.initState();
    final c = widget.catatan;
    if (c != null) {
      _judulController.text = c.judul;
      _isiController.text = c.isi;
      _tanggal = c.tanggal;
      _kategori = Catatan.daftarKategori.contains(c.kategori) ? c.kategori : 'Lainnya';
    }
  }

  @override
  void dispose() {
    _judulController.dispose();
    _isiController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal catatan',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (dipilih != null) setState(() => _tanggal = dipilih);
  }

  void _snackBar(String pesan, {bool sukses = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), backgroundColor: sukses ? Colors.green : Colors.red),
    );
  }

  Future<void> _simpan() async {
    final judul = _judulController.text.trim();
    final isi = _isiController.text.trim();

    // Seluruh input wajib diisi
    if (judul.isEmpty || isi.isEmpty || _tanggal == null || _kategori == null) {
      _snackBar('Semua input wajib diisi (judul, isi, tanggal, dan kategori).');
      return;
    }

    final data = Catatan(judul: judul, isi: isi, tanggal: _tanggal!, kategori: _kategori!);

    setState(() => _menyimpan = true);
    try {
      if (_modeEdit) {
        await CatatanService.update(widget.catatan!.id!, data); // HTTP PUT
      } else {
        await CatatanService.create(data); // HTTP POST
      }
      if (!mounted) return;
      _snackBar(_modeEdit ? 'Catatan berhasil diperbarui' : 'Catatan berhasil disimpan', sukses: true);
      Navigator.pop(context, true); // beri tahu halaman sebelumnya untuk memuat ulang data
    } catch (e) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      _snackBar(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_modeEdit ? 'Edit Catatan' : 'Tambah Catatan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // TextField: judul
          TextField(
            controller: _judulController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Judul', hintText: 'Judul catatan'),
          ),
          const SizedBox(height: 14),

          // TextField multiline: isi catatan
          TextField(
            controller: _isiController,
            maxLines: 6,
            minLines: 4,
            keyboardType: TextInputType.multiline,
            decoration: const InputDecoration(
              labelText: 'Isi',
              hintText: 'Isi catatan harian',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 14),

          // DatePicker: tanggal
          InkWell(
            onTap: _pilihTanggal,
            borderRadius: BorderRadius.circular(10),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Tanggal',
                suffixIcon: Icon(Icons.calendar_month),
              ),
              child: Text(
                _tanggal == null ? 'Pilih tanggal' : formatTanggalPendek(_tanggal!),
                style: TextStyle(color: _tanggal == null ? Colors.black45 : Colors.black87, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // DropdownButton: kategori
          InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Kategori',
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _kategori,
                isExpanded: true,
                hint: const Text('Pilih kategori'),
                items: Catatan.daftarKategori
                    .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                    .toList(),
                onChanged: (v) => setState(() => _kategori = v),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ElevatedButton: simpan
          ElevatedButton(
            onPressed: _menyimpan ? null : _simpan,
            child: _menyimpan
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                : Text(_modeEdit ? 'Simpan Perubahan' : 'Simpan'),
          ),
        ],
      ),
    );
  }
}
