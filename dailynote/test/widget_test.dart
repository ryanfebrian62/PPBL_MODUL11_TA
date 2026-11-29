import 'package:dailynote/main.dart';
import 'package:dailynote/models/catatan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Catatan.fromJson & toJson sesuai format API Laravel', () {
    final c = Catatan.fromJson({
      'id': 1,
      'judul': 'Belajar Flutter',
      'isi': 'Mempelajari RESTful API',
      'tanggal': '2026-11-25',
      'kategori': 'Kuliah',
      'created_at': '2026-11-25T08:00:00.000000Z',
      'updated_at': '2026-11-25T08:00:00.000000Z',
    });

    expect(c.id, 1);
    expect(formatTanggalPanjang(c.tanggal), '25 November 2026');
    expect(c.toJson(), {
      'judul': 'Belajar Flutter',
      'isi': 'Mempelajari RESTful API',
      'tanggal': '2026-11-25',
      'kategori': 'Kuliah',
    });
  });

  testWidgets('Splash screen menampilkan nama aplikasi', (tester) async {
    await tester.pumpWidget(const DailyNoteApp());
    expect(find.text('DailyNote'), findsOneWidget);
    expect(find.text('Catat setiap harimu.'), findsOneWidget);
    // Lewati timer splash agar tidak ada timer yang tertunda.
    await tester.pump(const Duration(seconds: 3));
  });
}
