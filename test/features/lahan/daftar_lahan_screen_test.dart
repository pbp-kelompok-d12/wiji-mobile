import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/features/lahan/screens/daftar_lahan_screen.dart';
import 'package:wiji_mobile/features/lahan/screens/detail_lahan_screen.dart';
import 'package:wiji_mobile/features/lahan/screens/tambah_lahan_screen.dart';

import 'server_palsu_lahan.dart';

void main() {
  ServerPalsuLahan serverContoh() => ServerPalsuLahan(
    lahan: [
      lahanContoh(),
      lahanContoh(
        id: 'b3f1c2d4-0000-4000-8000-000000000002',
        nama: 'Pekarangan Dramaga',
        alamat: 'Bogor',
        penggunaan: 'pekarangan',
        penggunaanLabel: 'Pekarangan',
        luasM2: 450,
        status: 'draft',
        tujuan: const [
          {'id': 2, 'nama': 'Konsumsi rumah'},
        ],
      ),
      lahanContoh(
        id: 'b3f1c2d4-0000-4000-8000-000000000003',
        nama: 'Lahan Arsip',
        alamat: 'Cibinong',
        diarsipkan: true,
        status: 'archived',
      ),
    ],
  );

  Future<ServerPalsuLahan> bukaLayar(
    WidgetTester tester, {
    ServerPalsuLahan? server,
  }) async {
    final data = server ?? serverContoh();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: WijiTheme.light,
        home: DaftarLahanScreen(service: data.service),
      ),
    );
    await tester.pumpAndSettle();
    return data;
  }

  testWidgets('menampilkan lahan aktif dari API', (tester) async {
    final server = await bukaLayar(tester);

    expect(find.text('Aktif · 2'), findsOneWidget);
    expect(find.text('Kebun Lereng Cibodas'), findsOneWidget);
    expect(find.text('Pekarangan Dramaga'), findsOneWidget);
    expect(find.text('Aktif'), findsOneWidget);
    expect(find.text('Draf'), findsOneWidget);
    expect(find.text('Lahan Arsip'), findsNothing);
    expect(server.terakhir('lahan/')!.url.queryParameters, isEmpty);
  });

  testWidgets('tab arsip memuat lahan yang diarsipkan', (tester) async {
    final server = await bukaLayar(tester);

    await tester.tap(find.text('Arsip'));
    await tester.pumpAndSettle();

    expect(find.text('Arsip · 1'), findsOneWidget);
    expect(find.text('Lahan Arsip'), findsOneWidget);
    expect(find.text('Diarsipkan'), findsOneWidget);
    expect(server.terakhir('lahan/')!.url.queryParameters['arsip'], '1');
  });

  testWidgets('pencarian mengirim q ke server', (tester) async {
    final server = await bukaLayar(tester);

    await tester.enterText(find.byType(TextField), 'dramaga');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.text('Pekarangan Dramaga'), findsOneWidget);
    expect(find.text('Kebun Lereng Cibodas'), findsNothing);
    expect(server.terakhir('lahan/')!.url.queryParameters['q'], 'dramaga');
  });

  testWidgets('pencarian kosong menampilkan ajakan hapus pencarian', (
    tester,
  ) async {
    await bukaLayar(tester);

    await tester.enterText(find.byType(TextField), 'tidak ada');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.text('Lahan nggak ditemukan'), findsOneWidget);
    expect(find.text('Hapus pencarian'), findsOneWidget);

    await tester.tap(find.text('Hapus pencarian'));
    await tester.pumpAndSettle();
    expect(find.text('Kebun Lereng Cibodas'), findsOneWidget);
  });

  testWidgets('gagal memuat bisa dicoba lagi', (tester) async {
    final server = ServerPalsuLahan(lahan: [lahanContoh()])..error = true;
    await bukaLayar(tester, server: server);

    expect(find.text('Gagal ngambil data'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);

    server.error = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Kebun Lereng Cibodas'), findsOneWidget);
  });

  testWidgets('daftar kosong menampilkan ajakan tambah lahan', (tester) async {
    final server = ServerPalsuLahan(lahan: []);
    await bukaLayar(tester, server: server);

    expect(find.text('Belum ada lahan'), findsOneWidget);
    expect(find.text('Tambah lahan'), findsOneWidget);
  });

  testWidgets('baris lahan membuka detail dari API', (tester) async {
    final server = await bukaLayar(tester);

    await tester.tap(find.text('Kebun Lereng Cibodas'));
    await tester.pumpAndSettle();

    expect(find.byType(DetailLahanScreen), findsOneWidget);
    expect(find.text('Pacet, Cianjur'), findsOneWidget);
    expect(find.text('-6,780000, 107,050000'), findsOneWidget);
    expect(find.text('Kebun'), findsOneWidget);
    expect(find.text('Tanah subur'), findsOneWidget);
    expect(find.text('Pangan keluarga'), findsOneWidget);
    expect(
      server.requests.last.url.path,
      '/api/v1/lahan/b3f1c2d4-0000-4000-8000-000000000001/',
    );
  });

  testWidgets('tombol plus membuka halaman tambah', (tester) async {
    await bukaLayar(tester);

    await tester.tap(find.byTooltip('Tambah lahan'));
    await tester.pumpAndSettle();

    expect(find.byType(TambahLahanScreen), findsOneWidget);
    expect(find.text('Tambah Lahan'), findsOneWidget);
  });
}
