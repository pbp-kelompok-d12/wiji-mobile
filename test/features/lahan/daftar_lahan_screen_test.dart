import 'dart:convert';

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

  Future<void> geserForm(WidgetTester tester, double jarak) async {
    final scrollable = find
        .descendant(
          of: find.byType(TambahLahanScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final batas = tester.getRect(scrollable);
    await tester.dragFrom(
      Offset(batas.left + 16, batas.bottom - 20),
      Offset(0, jarak),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan lahan aktif dari API', (tester) async {
    final server = await bukaLayar(tester);

    expect(find.text('Aktif · 2'), findsOneWidget);
    expect(find.text('Kebun Lereng Cibodas'), findsOneWidget);
    expect(find.text('Pekarangan Dramaga'), findsOneWidget);
    expect(find.text('Aktif'), findsOneWidget);
    expect(find.text('Draf'), findsOneWidget);
    expect(find.text('Lahan Arsip'), findsNothing);
    expect(server.terakhir('lahan/')!.url.queryParameters, {
      'status': 'active',
    });
  });

  testWidgets('tab arsip memuat lahan yang diarsipkan', (tester) async {
    final server = await bukaLayar(tester);

    await tester.tap(find.text('Arsip'));
    await tester.pumpAndSettle();

    expect(find.text('Arsip · 1'), findsOneWidget);
    expect(find.text('Lahan Arsip'), findsOneWidget);
    expect(find.text('Diarsipkan'), findsOneWidget);
    expect(
      server.terakhir('lahan/')!.url.queryParameters['status'],
      'archived',
    );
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
    expect(find.textContaining('PACET, CIANJUR'), findsOneWidget);
    expect(find.text('Cuaca terkini · Open-Meteo'), findsOneWidget);
    expect(find.text('Suhu: 28,5 °C'), findsOneWidget);
    expect(find.text('Iklim historis · NASA POWER'), findsOneWidget);
    expect(find.text('Curah hujan 30 hari: 120 mm'), findsOneWidget);
    expect(find.text('Curah hujan 365 hari: 1400 mm'), findsOneWidget);
    final requestCuaca = server.requests.lastWhere(
      (request) => request.url.path == '/api/v1/lokasi/cuaca-iklim/',
    );
    expect(requestCuaca.url.queryParameters, {
      'lat': '-6.780000',
      'lon': '107.050000',
    });
    await tester.tap(find.text('Peta'));
    await tester.pumpAndSettle();
    expect(find.text('Lokasi lahan'), findsOneWidget);
    expect(find.byKey(const Key('peta-detail-lahan')), findsOneWidget);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    expect(find.text('Pacet, Cianjur'), findsOneWidget);
    expect(find.text('-6,780000, 107,050000'), findsOneWidget);
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('Kebun'), findsOneWidget);
    expect(find.text('Tanah subur'), findsOneWidget);
    expect(find.text('Pangan keluarga'), findsOneWidget);
    expect(find.text('Cuaca dan iklim'), findsOneWidget);
    expect(find.text('TENTANG LAHAN'), findsOneWidget);
    expect(find.text('Arsipkan'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(
      server.requests
          .lastWhere((request) => request.url.path.startsWith('/api/v1/lahan/'))
          .url
          .path,
      '/api/v1/lahan/b3f1c2d4-0000-4000-8000-000000000001/',
    );
  });

  testWidgets('arsipkan perlu konfirmasi lalu memindahkan lahan ke arsip', (
    tester,
  ) async {
    final server = await bukaLayar(tester);

    await tester.tap(find.text('Kebun Lereng Cibodas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arsipkan'));
    await tester.pumpAndSettle();

    expect(find.text('Arsipkan Kebun Lereng Cibodas?'), findsOneWidget);
    expect(find.text('Nggak jadi'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Arsipkan'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Arsipkan'));
    await tester.pumpAndSettle();

    expect(find.byType(DetailLahanScreen), findsNothing);
    expect(find.text('Aktif · 1'), findsOneWidget);
    expect(
      server
          .terakhir('lahan/b3f1c2d4-0000-4000-8000-000000000001/arsip/')!
          .url
          .path,
      '/api/v1/lahan/b3f1c2d4-0000-4000-8000-000000000001/arsip/',
    );

    await tester.tap(find.text('Arsip · 2'));
    await tester.pumpAndSettle();
    expect(find.text('Kebun Lereng Cibodas'), findsOneWidget);
    expect(find.text('Arsip · 2'), findsOneWidget);
  });

  testWidgets('gagal mengarsipkan menampilkan error dan tidak menutup sheet', (
    tester,
  ) async {
    final server = await bukaLayar(tester);

    await tester.tap(find.text('Kebun Lereng Cibodas'));
    await tester.pumpAndSettle();
    server.error = true;

    await tester.tap(find.text('Arsipkan'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Arsipkan'));
    await tester.pumpAndSettle();

    expect(find.text('Server lagi gangguan.'), findsOneWidget);
    expect(find.text('Arsipkan Kebun Lereng Cibodas?'), findsOneWidget);
    expect(find.byType(DetailLahanScreen), findsOneWidget);
  });

  testWidgets('lahan draf bisa dihapus setelah konfirmasi', (tester) async {
    final server = ServerPalsuLahan(
      lahan: [
        lahanContoh(
          id: 'lahan-draf-hapus',
          nama: 'Lahan Draf Hapus',
          status: 'draft',
          dapatDihapus: true,
        ),
      ],
    );
    await bukaLayar(tester, server: server);

    await tester.tap(find.text('Lahan Draf Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus lahan?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(find.byType(DetailLahanScreen), findsNothing);
    expect(find.text('Belum ada lahan'), findsOneWidget);
    expect(
      server.requests.lastWhere((request) => request.method == 'DELETE').url.path,
      '/api/v1/lahan/lahan-draf-hapus/',
    );
  });

  testWidgets('lahan arsip bisa dipulihkan ke daftar aktif', (tester) async {
    final server = ServerPalsuLahan(
      lahan: [
        lahanContoh(
          id: 'lahan-pulihkan',
          nama: 'Lahan Dipulihkan',
          diarsipkan: true,
          status: 'archived',
        ),
      ],
    );
    await bukaLayar(tester, server: server);
    await tester.tap(find.text('Arsip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lahan Dipulihkan'));
    await tester.pumpAndSettle();

    expect(find.text('Pulihkan'), findsOneWidget);
    await tester.tap(find.text('Pulihkan'));
    await tester.pumpAndSettle();
    expect(find.text('Pulihkan lahan?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Pulihkan'));
    await tester.pumpAndSettle();

    expect(find.byType(DetailLahanScreen), findsNothing);
    expect(
      server.requests.lastWhere(
        (request) => request.url.path.endsWith('/pulihkan/'),
      ).method,
      'POST',
    );
    await tester.tap(find.textContaining('Aktif'));
    await tester.pumpAndSettle();
    expect(find.text('Lahan Dipulihkan'), findsOneWidget);
  });

  testWidgets('tombol plus membuka halaman tambah', (tester) async {
    await bukaLayar(tester);

    await tester.tap(find.byTooltip('Tambah lahan'));
    await tester.pumpAndSettle();

    expect(find.byType(TambahLahanScreen), findsOneWidget);
    expect(find.text('Tambah lahan.', findRichText: true), findsOneWidget);
    expect(find.text('Nama lahan'), findsOneWidget);
    expect(find.text('Lokasi'), findsOneWidget);
    expect(find.text('Penggunaan'), findsOneWidget);
    await geserForm(tester, -450);
    expect(find.text('Luas'), findsOneWidget);
  });

  testWidgets('memilih titik di peta mengisi alamat dan menyimpan koordinat', (
    tester,
  ) async {
    final server = await bukaLayar(tester);

    await tester.tap(find.byTooltip('Tambah lahan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Sawah Cibodas');
    final map = find.byKey(const Key('peta-lahan'));
    await tester.ensureVisible(map);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    await tester.tap(map);
    await tester.pumpAndSettle();
    expect(find.text('Pacet, Cianjur, Jawa Barat'), findsOneWidget);

    await geserForm(tester, -450);
    await tester.tap(find.text('Kebun'));
    await geserForm(tester, -350);
    await tester.enterText(find.byType(TextFormField).last, '1.200');
    await tester.tap(find.text('Simpan lahan'));
    await tester.pumpAndSettle();

    expect(find.byType(TambahLahanScreen), findsNothing);
    expect(find.text('Sawah Cibodas'), findsOneWidget);
    expect(find.text('Aktif · 3'), findsOneWidget);

    final request = server.requests.lastWhere(
      (item) => item.method == 'POST' && item.url.path == '/api/v1/lahan/',
    );
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    expect(body['nama'], 'Sawah Cibodas');
    final requestAlamat = server.requests.lastWhere(
      (item) => item.url.path == '/api/v1/lokasi/reverse/',
    );
    expect(body['alamat'], 'Pacet, Cianjur, Jawa Barat');
    expect(
      body['latitude'],
      double.parse(requestAlamat.url.queryParameters['lat']!),
    );
    expect(
      body['longitude'],
      double.parse(requestAlamat.url.queryParameters['lon']!),
    );
    expect(body['luas_m2'], 1200);
    expect(body['penggunaan'], 'kebun');
  });

  testWidgets(
    'edit lahan memuat nilai awal dan kembali ke detail setelah simpan',
    (tester) async {
      final server = await bukaLayar(tester);

      await tester.tap(find.text('Kebun Lereng Cibodas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      expect(find.text('Edit lahan.', findRichText: true), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).first)
            .controller!
            .text,
        'Kebun Lereng Cibodas',
      );
      await geserForm(tester, -450);
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).last)
            .controller!
            .text,
        '1.200',
      );
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Kebun'))
            .selected,
        isTrue,
      );

      await geserForm(tester, 800);
      await tester.enterText(
        find.byType(TextFormField).first,
        'Kebun Cibodas Baru',
      );
      await tester.tap(find.text('Simpan lahan'));
      await tester.pumpAndSettle();

      expect(find.byType(TambahLahanScreen), findsNothing);
      expect(find.byType(DetailLahanScreen), findsOneWidget);
      expect(find.text('Kebun Cibodas Baru'), findsOneWidget);

      final request = server.requests.lastWhere(
        (item) =>
            item.method == 'PATCH' &&
            item.url.path ==
                '/api/v1/lahan/b3f1c2d4-0000-4000-8000-000000000001/',
      );
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['nama'], 'Kebun Cibodas Baru');
      expect(body['alamat'], 'Pacet, Cianjur');
      expect(body['latitude'], -6.78);
      expect(body['longitude'], 107.05);
      expect(body['luas_m2'], 1200);
      expect(body['penggunaan'], 'kebun');
      expect(body['tujuan'], [1]);
    },
  );
}
