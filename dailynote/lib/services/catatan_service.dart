import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/catatan.dart';

/// Semua komunikasi ke RESTful API Laravel (Vercel) ada di sini.
/// Flutter TIDAK mengakses Supabase secara langsung.
class CatatanService {
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// GET /api/catatan
  static Future<List<Catatan>> getAll() async {
    final response = await _kirim(() => http.get(Uri.parse(ApiConfig.catatan), headers: _headers));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final List data = body['data'];
      return data.map((e) => Catatan.fromJson(e)).toList();
    }
    throw Exception(_pesanError(response, 'Gagal memuat daftar catatan'));
  }

  /// GET /api/catatan/{id}
  static Future<Catatan> getById(int id) async {
    final response = await _kirim(() => http.get(Uri.parse('${ApiConfig.catatan}/$id'), headers: _headers));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return Catatan.fromJson(body['data']);
    }
    throw Exception(_pesanError(response, 'Gagal memuat detail catatan'));
  }

  /// POST /api/catatan
  static Future<Catatan> create(Catatan catatan) async {
    final response = await _kirim(() => http.post(
          Uri.parse(ApiConfig.catatan),
          headers: _headers,
          body: jsonEncode(catatan.toJson()),
        ));
    if (response.statusCode == 201) {
      return Catatan.fromJson(jsonDecode(response.body)['data']);
    }
    throw Exception(_pesanError(response, 'Gagal menyimpan catatan'));
  }

  /// PUT /api/catatan/{id}
  static Future<Catatan> update(int id, Catatan catatan) async {
    final response = await _kirim(() => http.put(
          Uri.parse('${ApiConfig.catatan}/$id'),
          headers: _headers,
          body: jsonEncode(catatan.toJson()),
        ));
    if (response.statusCode == 200) {
      return Catatan.fromJson(jsonDecode(response.body)['data']);
    }
    throw Exception(_pesanError(response, 'Gagal memperbarui catatan'));
  }

  /// DELETE /api/catatan/{id}
  static Future<void> delete(int id) async {
    final response = await _kirim(() => http.delete(Uri.parse('${ApiConfig.catatan}/$id'), headers: _headers));
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception(_pesanError(response, 'Gagal menghapus catatan'));
    }
  }

  /// Menjalankan request dan mengubah error jaringan menjadi pesan yang mudah dipahami.
  static Future<http.Response> _kirim(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(ApiConfig.timeout);
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.');
    } on TimeoutException {
      throw Exception('Server tidak merespons (timeout). Coba lagi.');
    } on http.ClientException {
      throw Exception('Gagal terhubung ke server. Periksa koneksi internet Anda.');
    }
  }

  static String _pesanError(http.Response response, String fallback) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map && body['errors'] is Map) {
        final errors = (body['errors'] as Map).values.expand((e) => e is List ? e : [e]).join('\n');
        return errors;
      }
      if (body is Map && body['message'] != null) return '$fallback: ${body['message']}';
    } catch (_) {}
    return '$fallback (HTTP ${response.statusCode})';
  }
}
