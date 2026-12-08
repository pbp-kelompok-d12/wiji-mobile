import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/features/lahan/models/lahan.dart';
import 'package:wiji_mobile/features/lahan/screens/daftar_lahan_screen.dart';
import 'package:wiji_mobile/features/lahan/screens/detail_lahan_screen.dart';
import 'package:wiji_mobile/features/lahan/screens/tambah_lahan_screen.dart';

void main() {
  Future<void> bukaLayar(
    WidgetTester tester, {
    List<Lahan> daftarLahan = daftarLahanContoh,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: WijiTheme.light,
        home: DaftarLahanScreen(daftarLahan: daftarLahan),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan status tiap lahan dan memasukkan draf ke aktif', (
    tester,
  ) async {
    await bukaLayar(tester);

    expect(find.text('Aktif · 4'), findsOneWidget);
    expect(find.text('Dipesan'), findsOneWidget);
    expect(find.text('Siap dipesan'), findsOneWidget);
    expect(find.text('Perlu titik'), findsOneWidget);
    expect(find.text('Draf'), findsOneWidget);

    await tester.tap(find.text('Arsip'));
    await tester.pumpAndSettle();
    expect(find.text('Arsip masih kosong'), findsOneWidget);
  });

  testWidgets('mengelompokkan lahan arsip ke tab arsip', (tester) async {
    const arsip = Lahan(
      id: 'arsip-1',
      nama: 'Lahan Arsip',
      lokasi: 'Bogor',
      luas: '300 m²',
      status: StatusLahan.draf,
      diarsipkan: true,
    );
    await bukaLayar(tester, daftarLahan: [...daftarLahanContoh, arsip]);

    expect(find.text('Aktif · 4'), findsOneWidget);
    expect(find.text('Lahan Arsip'), findsNothing);

    await tester.tap(find.text('Arsip'));
    await tester.pumpAndSettle();
    expect(find.text('Lahan Arsip'), findsOneWidget);
    expect(find.text('Draf'), findsOneWidget);
  });

  testWidgets('tab aktif dan arsip bisa diganti dengan swipe', (tester) async {
    await bukaLayar(tester);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Arsip masih kosong'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Kebun Lereng Cibodas'), findsOneWidget);
  });

  testWidgets('baris lahan membuka detail dan tombol plus membuka tambah', (
    tester,
  ) async {
    await bukaLayar(tester);

    await tester.tap(find.text('Kebun Lereng Cibodas'));
    await tester.pumpAndSettle();
    expect(find.byType(DetailLahanScreen), findsOneWidget);
    expect(find.text('Cianjur'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tambah lahan'));
    await tester.pumpAndSettle();
    expect(find.byType(TambahLahanScreen), findsOneWidget);
    expect(find.text('Tambah Lahan'), findsOneWidget);
  });
}
