import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/main.dart';

import 'helpers/server_palsu.dart';

Future<ServerPalsu> bukaBeranda(
  WidgetTester tester, {
  List<Map<String, dynamic>> pesanan = const [],
  bool error = false,
  double skalaTeks = 1,
}) async {
  // Ukuran HP biasa (360 x 780).
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final server = ServerPalsu()
    ..pesanan = pesanan
    ..pesananError = error;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(skalaTeks)),
      child: WijiApp(sesi: server.sesi(tokenTersimpan: tokenAsli)),
    ),
  );
  await tester.pumpAndSettle();
  return server;
}

void main() {
  testWidgets('beranda nyapa dan nampilin pesanan yang lagi jalan', (
    tester,
  ) async {
    await bukaBeranda(
      tester,
      pesanan: [
        pesananContoh(),
        pesananContoh(id: 3, status: 'selesai', statusLabel: 'Selesai'),
      ],
    );

    expect(find.text('Halo, Sari.', findRichText: true), findsOneWidget);
    expect(find.text('PESANAN AKTIF · WJ-0012'), findsOneWidget);
    expect(find.text('Kebun Lereng Cibodas'), findsOneWidget);
    expect(find.text('Dijadwalkan · Sab, 3 Okt pagi'), findsOneWidget);
    // Label progresnya digabung sama isi kartu jadi satu tombol buat pembaca layar.
    expect(find.bySemanticsLabel(RegExp('Langkah 3 dari 6')), findsOneWidget);
  });

  testWidgets('belum ada pesanan aktif diajak pesan', (tester) async {
    await bukaBeranda(
      tester,
      pesanan: [pesananContoh(status: 'selesai', statusLabel: 'Selesai')],
    );

    expect(find.text('Belum ada pemeriksaan yang jalan'), findsOneWidget);
  });

  testWidgets('pesanan gagal diambil bisa dicoba lagi', (tester) async {
    final server = await bukaBeranda(tester, error: true);
    expect(find.text('Pesanan nggak kebaca'), findsOneWidget);

    server
      ..pesananError = false
      ..pesanan = [pesananContoh()];
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Kebun Lereng Cibodas'), findsOneWidget);
  });

  testWidgets('beranda tetap aman pas teks HP diperbesar dua kali', (
    tester,
  ) async {
    await bukaBeranda(tester, pesanan: [pesananContoh()], skalaTeks: 2);

    await tester.scrollUntilVisible(find.text('Tambah lahan'), 200);
    expect(tester.takeException(), isNull);
  });
}
