import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/features/auth/screens/akun_screen.dart';
import 'package:wiji_mobile/features/home/screens/home_screen.dart';
import 'package:wiji_mobile/features/home/tab_utama.dart';
import 'package:wiji_mobile/features/home/widgets/nav_bawah.dart';
import 'package:wiji_mobile/features/lahan/screens/daftar_lahan_screen.dart';
import 'package:wiji_mobile/features/pemeriksaan/screens/form_pesanan_screen.dart';
import 'package:wiji_mobile/main.dart';

import 'helpers/server_palsu.dart';

Future<void> pumpApp(WidgetTester tester, {String peran = 'pemilik'}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WijiApp(
      sesi: ServerPalsu(peran: peran).sesi(tokenTersimpan: tokenAsli),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> pilihTab(WidgetTester tester, TabUtama tab) async {
  await tester.tap(
    find.descendant(of: find.byType(NavBawah), matching: find.text(tab.label)),
  );
  await tester.pumpAndSettle();
}

/// Judul besar halaman yang lagi kebuka, misalnya "Lahan kamu.".
Finder judul(String teks) => find.text(teks, findRichText: true);

List<String> labelNav(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(of: find.byType(NavBawah), matching: find.byType(Text)),
    )
    .map((t) => t.data!)
    .toList();

void main() {
  testWidgets('pemilik dapet lima tab, tiap tab buka modulnya', (tester) async {
    await pumpApp(tester);

    expect(labelNav(tester), [
      'Beranda',
      'Lahan',
      'Pesanan',
      'Hasil',
      'Tanaman',
    ]);
    expect(find.byType(HomeScreen), findsOneWidget);

    await pilihTab(tester, TabUtama.lahan);
    expect(judul('Lahan kamu.'), findsOneWidget);
    await pilihTab(tester, TabUtama.pesanan);
    expect(judul('Pesanan kamu.'), findsOneWidget);
    await pilihTab(tester, TabUtama.hasil);
    expect(judul('Hasil tanah.'), findsOneWidget);
    await pilihTab(tester, TabUtama.tanaman);
    expect(judul('Rekomendasi tanaman.'), findsOneWidget);
  });

  testWidgets('segmen tab Tanaman ganti bagian', (tester) async {
    await pumpApp(tester);
    await pilihTab(tester, TabUtama.tanaman);

    await tester.tap(find.text('Rencana'));
    await tester.pumpAndSettle();
    expect(judul('Rencana tanam.'), findsOneWidget);

    await tester.tap(find.text('Katalog'));
    await tester.pumpAndSettle();
    expect(judul('Katalog tanaman.'), findsOneWidget);
  });

  testWidgets('halaman tab dibikin pas dibuka terus disimpen', (tester) async {
    await pumpApp(tester);
    final lahan = find.byType(DaftarLahanScreen, skipOffstage: false);
    expect(lahan, findsNothing);

    await pilihTab(tester, TabUtama.lahan);
    await pilihTab(tester, TabUtama.beranda);
    expect(lahan, findsOneWidget);
  });

  testWidgets('back di tab lain balik ke tab pertama dulu', (tester) async {
    await pumpApp(tester);
    await pilihTab(tester, TabUtama.hasil);

    await tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('tombol pintas beranda buka form pesan', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Pesan periksa'));
    await tester.pumpAndSettle();

    expect(find.byType(FormPesananScreen), findsOneWidget);
    expect(find.text('LANGKAH 1 DARI 3'), findsOneWidget);
  });

  testWidgets('avatar beranda buka akun, kembali balik ke beranda', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Akun'));
    await tester.pumpAndSettle();
    expect(find.byType(AkunScreen), findsOneWidget);
    expect(find.byType(NavBawah), findsNothing);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('petugas dapet tab tugas sampai akun', (tester) async {
    await pumpApp(tester, peran: 'petugas');

    expect(labelNav(tester), ['Tugas', 'Hasil', 'Katalog', 'Akun']);
    expect(judul('Tugas kamu.'), findsOneWidget);

    await pilihTab(tester, TabUtama.akun);
    expect(judul('Akun kamu.'), findsOneWidget);
    expect(find.byTooltip('Kembali'), findsNothing);
  });

  testWidgets('admin cuma dapet katalog sama akun', (tester) async {
    await pumpApp(tester, peran: 'admin');

    expect(labelNav(tester), ['Katalog', 'Akun']);
    expect(judul('Katalog tanaman.'), findsOneWidget);
  });
}
