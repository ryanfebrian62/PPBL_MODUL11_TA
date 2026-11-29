/// Model data Catatan, sesuai kolom tabel "catatan" di Supabase.
class Catatan {
  final int? id;
  final String judul;
  final String isi;
  final DateTime tanggal;
  final String kategori;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  static const List<String> daftarKategori = ['Kuliah', 'Tugas', 'Pribadi', 'Lainnya'];

  Catatan({
    this.id,
    required this.judul,
    required this.isi,
    required this.tanggal,
    required this.kategori,
    this.createdAt,
    this.updatedAt,
  });

  /// Membuat objek Catatan dari JSON respons Laravel.
  factory Catatan.fromJson(Map<String, dynamic> json) {
    return Catatan(
      id: int.tryParse(json['id'].toString()),
      judul: json['judul'] ?? '',
      isi: json['isi'] ?? '',
      tanggal: DateTime.parse(json['tanggal'].toString().substring(0, 10)),
      kategori: json['kategori'] ?? 'Lainnya',
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString())?.toLocal() : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString())?.toLocal() : null,
    );
  }

  /// Data yang dikirim ke Laravel (POST / PUT).
  Map<String, dynamic> toJson() {
    return {
      'judul': judul,
      'isi': isi,
      'tanggal': formatTanggalApi(tanggal),
      'kategori': kategori,
    };
  }
}

const _namaBulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String _dua(int n) => n.toString().padLeft(2, '0');

/// 2026-11-25 (format yang diterima API).
String formatTanggalApi(DateTime d) => '${d.year}-${_dua(d.month)}-${_dua(d.day)}';

/// 25 November 2026.
String formatTanggalPanjang(DateTime d) => '${d.day} ${_namaBulan[d.month - 1]} ${d.year}';

/// 25/11/2026.
String formatTanggalPendek(DateTime d) => '${_dua(d.day)}/${_dua(d.month)}/${d.year}';

/// 25 November 2026, 14:30.
String formatWaktu(DateTime d) => '${formatTanggalPanjang(d)}, ${_dua(d.hour)}:${_dua(d.minute)}';
