/// Konfigurasi URL RESTful API Laravel yang sudah di-deploy di Vercel.
///
/// GANTI nilai default di bawah dengan URL deployment Vercel Anda sendiri,
/// contoh: https://ppbl-modul-11-ta.vercel.app/api
///
/// Bisa juga di-override saat menjalankan aplikasi:
/// flutter run --dart-define=API_BASE_URL=https://xxx.vercel.app/api
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://ppbl-modul-11-ta.vercel.app/api',
  );

  static const String catatan = '$baseUrl/catatan';

  /// Vercel bisa mengalami "cold start", jadi beri batas waktu yang cukup.
  static const Duration timeout = Duration(seconds: 20);
}
