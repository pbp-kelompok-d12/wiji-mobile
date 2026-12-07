import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiji_mobile/features/auth/models/akun.dart';
import 'package:wiji_mobile/features/auth/screens/daftar_screen.dart';
import 'package:wiji_mobile/features/auth/screens/masuk_screen.dart';
import 'package:wiji_mobile/features/auth/screens/pembuka_screen.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/home/menu.dart';
import 'package:wiji_mobile/features/home/screens/home_screen.dart';
import 'package:wiji_mobile/features/home/widgets/menu_card.dart';
import 'package:wiji_mobile/main.dart';

import '../../helpers/server_palsu.dart';

Future<void> pumpApp(WidgetTester tester, Sesi sesi) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(WijiApp(sesi: sesi));
  await tester.pumpAndSettle();
}

Finder kolom(String label) => find.widgetWithText(TextFormField, label);

Future<void> tekan(WidgetTester tester, Finder tombol) async {
  await tester.ensureVisible(tombol);
  await tester.pumpAndSettle();
  await tester.tap(tombol);
  await tester.pumpAndSettle();
}

Future<String?> tokenTersimpan() async =>
    (await SharedPreferences.getInstance()).getString('wiji_token');

void main() {
  group('pas aplikasi dibuka', () {
    testWidgets('layar pembuka tampil selama ngecek login', (tester) async {
      final server = ServerPalsu();
      await tester.pumpWidget(
        WijiApp(sesi: server.sesi(tokenTersimpan: tokenAsli)),
      );

      expect(find.byType(PembukaScreen), findsOneWidget);
      expect(find.text('Lagi nyiapin lahanmu…'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byType(PembukaScreen), findsNothing);
    });

    testWidgets('belum pernah masuk langsung ke halaman masuk', (tester) async {
      final server = ServerPalsu();
      await pumpApp(tester, server.sesi());

      expect(find.byType(MasukScreen), findsOneWidget);
      expect(server.requests, isEmpty);
    });

    testWidgets('token kesimpen yang masih berlaku langsung ke beranda', (
      tester,
    ) async {
      final server = ServerPalsu();
      await pumpApp(tester, server.sesi(tokenTersimpan: tokenAsli));

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Halo, Sari!'), findsOneWidget);
      expect(
        server.terakhir('auth/me/')!.headers['Authorization'],
        'Token $tokenAsli',
      );
    });

    testWidgets('token basi dibuang terus disuruh masuk lagi', (tester) async {
      final server = ServerPalsu();
      await pumpApp(tester, server.sesi(tokenTersimpan: 'token-basi'));

      expect(find.byType(MasukScreen), findsOneWidget);
      expect(await tokenTersimpan(), isNull);
    });

    testWidgets('offline nampilin coba lagi tanpa buang token', (tester) async {
      final server = ServerPalsu()..offline = true;
      await pumpApp(tester, server.sesi(tokenTersimpan: tokenAsli));

      expect(find.byType(PembukaScreen), findsOneWidget);
      expect(find.textContaining('Cek internet kamu'), findsOneWidget);
      expect(await tokenTersimpan(), tokenAsli);

      server.offline = false;
      await tekan(tester, find.text('Coba lagi'));
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });

  group('masuk', () {
    testWidgets('berhasil masuk, token disimpen, pindah ke beranda', (
      tester,
    ) async {
      final server = ServerPalsu();
      await pumpApp(tester, server.sesi());

      await tester.enterText(kolom('Nama pengguna'), ' sari ');
      await tester.enterText(kolom('Kata sandi'), passwordBenar);
      await tekan(tester, find.widgetWithText(FilledButton, 'Masuk'));

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(await tokenTersimpan(), tokenAsli);
      expect(server.api.token, tokenAsli);
      expect(jsonDecode(server.terakhir('auth/login/')!.body), {
        'username': 'sari',
        'password': passwordBenar,
      });
    });

    testWidgets('password salah nampilin pesan dari server', (tester) async {
      final server = ServerPalsu();
      await pumpApp(tester, server.sesi());

      await tester.enterText(kolom('Nama pengguna'), 'sari');
      await tester.enterText(kolom('Kata sandi'), 'salah');
      await tekan(tester, find.widgetWithText(FilledButton, 'Masuk'));

      expect(find.byType(MasukScreen), findsOneWidget);
      expect(
        find.text('Nama pengguna atau kata sandi salah. Coba lagi.'),
        findsOneWidget,
      );
      expect(await tokenTersimpan(), isNull);
    });

    testWidgets('kolom kosong nggak dikirim ke server', (tester) async {
      final server = ServerPalsu();
      await pumpApp(tester, server.sesi());

      await tekan(tester, find.widgetWithText(FilledButton, 'Masuk'));

      expect(find.text('Nama pengguna wajib diisi.'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
      expect(server.requests, isEmpty);
    });
  });

  group('daftar', () {
    Future<void> isiForm(WidgetTester tester, {String email = 'a@b.id'}) async {
      await tester.enterText(kolom('Nama lengkap'), 'Sari Rahayu');
      await tester.enterText(kolom('Nama pengguna'), 'sari');
      await tester.enterText(kolom('Email'), email);
      await tester.enterText(kolom('Kata sandi'), passwordBenar);
      await tester.enterText(kolom('Ulangi kata sandi'), passwordBenar);
    }

    final tombolDaftar = find.widgetWithText(
      FilledButton,
      'Daftar sebagai pemilik lahan',
    );

    testWidgets('berhasil daftar langsung masuk ke beranda', (tester) async {
      final server = ServerPalsu();
      await pumpApp(tester, server.sesi());
      await tekan(tester, find.text('Daftar'));
      expect(find.byType(DaftarScreen), findsOneWidget);

      await isiForm(tester);
      await tekan(tester, tombolDaftar);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(DaftarScreen), findsNothing);
      expect(await tokenTersimpan(), tokenAsli);
      expect(jsonDecode(server.terakhir('auth/register/')!.body), {
        'first_name': 'Sari Rahayu',
        'username': 'sari',
        'email': 'a@b.id',
        'password1': passwordBenar,
        'password2': passwordBenar,
      });
    });

    testWidgets('error dari server muncul di bawah kolomnya', (tester) async {
      final server = ServerPalsu();
      await pumpApp(tester, server.sesi());
      await tekan(tester, find.text('Daftar'));

      await isiForm(tester, email: 'dipakai@contoh.id');
      await tekan(tester, tombolDaftar);

      expect(find.byType(DaftarScreen), findsOneWidget);
      expect(find.text('Email ini sudah terdaftar.'), findsOneWidget);

      // Begitu emailnya diganti, pesannya ilang.
      await tester.enterText(kolom('Email'), 'baru@contoh.id');
      await tester.pump();
      expect(find.text('Email ini sudah terdaftar.'), findsNothing);
    });

    testWidgets('kata sandi beda dicek sebelum dikirim', (tester) async {
      final server = ServerPalsu();
      await pumpApp(tester, server.sesi());
      await tekan(tester, find.text('Daftar'));

      await isiForm(tester);
      await tester.enterText(kolom('Ulangi kata sandi'), 'beda12345');
      await tekan(tester, tombolDaftar);

      expect(find.text('Kata sandi tidak sama.'), findsOneWidget);
      expect(server.requests, isEmpty);
    });

    testWidgets('tombol kembali balik ke halaman masuk', (tester) async {
      await pumpApp(tester, ServerPalsu().sesi());
      await tekan(tester, find.text('Daftar'));

      await tekan(tester, find.byTooltip('Kembali'));
      expect(find.byType(MasukScreen), findsOneWidget);
    });
  });

  group('keluar dan menu per peran', () {
    testWidgets('keluar dari modul mana pun balik ke halaman masuk', (
      tester,
    ) async {
      final server = ServerPalsu();
      await pumpApp(tester, server.sesi(tokenTersimpan: tokenAsli));
      await tekan(tester, find.widgetWithText(MenuCard, WijiMenu.hasil.label));

      await tester.tap(find.byType(DrawerButton));
      await tester.pumpAndSettle();
      await tekan(tester, find.text('Keluar'));

      expect(find.byType(MasukScreen), findsOneWidget);
      expect(
        Navigator.of(tester.element(find.byType(MasukScreen))).canPop(),
        isFalse,
      );
      expect(await tokenTersimpan(), isNull);
      expect(server.api.token, isNull);
      expect(server.terakhir('auth/logout/'), isNotNull);
    });

    testWidgets('drawer nampilin nama dan peran', (tester) async {
      await pumpApp(tester, ServerPalsu().sesi(tokenTersimpan: tokenAsli));
      await tester.tap(find.byType(DrawerButton));
      await tester.pumpAndSettle();

      expect(find.text('Sari Rahayu'), findsOneWidget);
      expect(find.text('Pemilik Lahan'), findsOneWidget);
      expect(find.text('SR'), findsOneWidget);
    });

    testWidgets('petugas cuma liat menu tugasnya', (tester) async {
      final server = ServerPalsu(peran: 'petugas');
      await pumpApp(tester, server.sesi(tokenTersimpan: tokenAsli));

      for (final menu in WijiMenu.values) {
        final keliatan = [
          WijiMenu.pemeriksaan,
          WijiMenu.hasil,
          WijiMenu.katalog,
        ].contains(menu);
        expect(
          find.widgetWithText(MenuCard, menu.label),
          keliatan ? findsOneWidget : findsNothing,
        );
      }
    });

    test('admin cuma kelola katalog, pemilik dapet semua', () {
      expect(WijiMenu.untuk(Peran.admin), [WijiMenu.katalog]);
      expect(WijiMenu.untuk(Peran.pemilik), WijiMenu.values);
    });
  });

  test('akun kebaca dari JSON server', () {
    final akun = Akun.fromJson(ServerPalsu(peran: 'admin').akun);
    expect(akun.nama, 'Sari Rahayu');
    expect(akun.namaDepan, 'Sari');
    expect(akun.isAdmin, isTrue);
    expect(akun.peranLabel, 'Admin');
  });
}
