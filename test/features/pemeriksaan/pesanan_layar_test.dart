import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/utils/tanggal.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/home/widgets/nav_bawah.dart';
import 'package:wiji_mobile/features/pemeriksaan/screens/form_pesanan_screen.dart';
import 'package:wiji_mobile/main.dart';

import '../../helpers/server_palsu.dart';

Future<ServerPalsu> bukaApp(
  WidgetTester tester, {
  String peran = 'pemilik',
  List<Map<String, dynamic>> pesanan = const [],
  List<Map<String, dynamic>> tugas = const [],
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final server = ServerPalsu(peran: peran)
    ..pesanan = [...pesanan]
    ..tugas = [...tugas];
  await tester.pumpWidget(
    WijiApp(sesi: server.sesi(tokenTersimpan: tokenAsli)),
  );
  await tester.pumpAndSettle();
  return server;
}

Future<void> keTabPesanan(WidgetTester tester) async {
  await tester.tap(
    find.descendant(of: find.byType(NavBawah), matching: find.text('Pesanan')),
  );
  await tester.pumpAndSettle();
}

Future<void> ketuk(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Isi request kirim (bukan GET) terakhir ke [path]. GET-nya dilewatin karena
/// daftar pesanan langsung dimuat ulang habis ada perubahan.
Map<String, dynamic> isiRequest(ServerPalsu server, String path) => jsonDecode(
  server.requests
      .lastWhere((r) => r.url.path == '/api/v1/$path' && r.method != 'GET')
      .body,
) as Map<String, dynamic>;

DateTime besokTambah(int hari) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + 1 + hari);
}

/// Kotak tanggal di deretan pilihan tanggal, dicari dari label aksesibilitasnya.
Finder kotakTanggal(DateTime t) =>
    find.bySemanticsLabel('${namaHari(t)} ${t.day} ${namaBulan(t)} ${t.year}');

void main() {
  group('daftar pesanan pemilik', () {
    testWidgets('pesanan kebagi jadi berjalan sama riwayat', (tester) async {
      await bukaApp(
        tester,
        pesanan: [
          pesananContoh(),
          pesananContoh(
            id: 9,
            status: 'selesai',
            statusLabel: 'Selesai',
            lahan: 'Pekarangan Dramaga',
          ),
          pesananContoh(
            id: 5,
            status: 'dibatalkan',
            statusLabel: 'Dibatalkan',
            lahan: 'Sawah Ciampea',
          ),
        ],
      );
      await keTabPesanan(tester);

      expect(find.text('Berjalan · 1'), findsOneWidget);
      expect(find.text('Riwayat · 2'), findsOneWidget);
      expect(find.text('WJ-0012 · DASAR'), findsOneWidget);
      expect(find.text('Sab, 3 Okt · pagi · Bima'), findsOneWidget);
      expect(find.text('Terakhir selesai'), findsOneWidget);

      await tester.tap(find.text('Riwayat · 2'));
      await tester.pumpAndSettle();
      expect(find.text('Sawah Ciampea'), findsOneWidget);
      expect(find.text('WJ-0005 · Dasar · Dibatalkan'), findsOneWidget);
    });

    testWidgets('belum ada pesanan nampilin ajakan pesan', (tester) async {
      await bukaApp(tester);
      await keTabPesanan(tester);

      expect(find.text('Belum ada pesanan'), findsOneWidget);
      expect(find.text('Pesan pemeriksaan'), findsOneWidget);
    });
  });

  group('detail pesanan', () {
    testWidgets('tombol ikut izin dari server', (tester) async {
      await bukaApp(
        tester,
        pesanan: [pesananContoh(status: 'diajukan', statusLabel: 'Diajukan')],
      );
      await keTabPesanan(tester);
      await ketuk(tester, find.text('Kebun Lereng Cibodas'));

      expect(find.text('PESANAN WJ-0012'), findsOneWidget);
      expect(find.text('Ubah usulan jadwal'), findsOneWidget);
      expect(find.text('Batalkan pesanan'), findsOneWidget);
      expect(find.text('Minta jadwal ulang'), findsNothing);
      expect(
        find.bySemanticsLabel(RegExp('^Diajukan, langkah sekarang')),
        findsOneWidget,
      );
    });

    testWidgets('batal wajib pakai alasan, terus statusnya ganti', (
      tester,
    ) async {
      final server = await bukaApp(tester, pesanan: [pesananContoh()]);
      await keTabPesanan(tester);
      await ketuk(tester, find.text('Kebun Lereng Cibodas'));

      await ketuk(tester, find.text('Batalkan pesanan'));
      expect(find.text('Batalkan pesanan WJ-0012?'), findsOneWidget);

      final kirim = find.widgetWithText(FilledButton, 'Batalkan pesanan');
      await ketuk(tester, kirim);
      expect(find.text('Alasan pembatalan wajib diisi.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Kenapa dibatalin?'),
        'Lahan lagi dipakai panen.',
      );
      await ketuk(tester, kirim);

      expect(isiRequest(server, 'pesanan/12/batalkan/'), {
        'alasan': 'Lahan lagi dipakai panen.',
      });
      expect(find.text('Pesanan WJ-0012 dibatalkan.'), findsOneWidget);
      expect(
        find.text('Alasan batal: Lahan lagi dipakai panen.'),
        findsOneWidget,
      );
      expect(find.text('Minta jadwal ulang'), findsNothing);
    });

    testWidgets('jadwal ulang ngirim tanggal, sesi, dan alasan', (
      tester,
    ) async {
      final server = await bukaApp(tester, pesanan: [pesananContoh()]);
      await keTabPesanan(tester);
      await ketuk(tester, find.text('Kebun Lereng Cibodas'));

      await ketuk(tester, find.text('Minta jadwal ulang'));
      await ketuk(tester, find.text('Kirim permintaan'));
      expect(find.text('Pilih tanggal dulu.'), findsOneWidget);

      final tanggal = besokTambah(1);
      await ketuk(tester, kotakTanggal(tanggal));
      await ketuk(tester, find.text('Siang'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Kenapa ganti jadwal?'),
        'Ada acara keluarga.',
      );
      await ketuk(tester, find.text('Kirim permintaan'));

      expect(isiRequest(server, 'pesanan/12/jadwal-ulang/'), {
        'tanggal': tanggalApi(tanggal),
        'sesi': 'siang',
        'alasan': 'Ada acara keluarga.',
      });
      // Balik ke Dikonfirmasi sampai admin ngejadwalin lagi.
      expect(find.text('Dikonfirmasi'), findsWidgets);
      expect(find.text('Nunggu dijadwalin admin'), findsOneWidget);
    });
  });

  testWidgets('form pesan tiga langkah sampai pesanan kebuat', (tester) async {
    final server = await bukaApp(tester);
    await keTabPesanan(tester);
    await ketuk(tester, find.byTooltip('Pesan pemeriksaan baru'));

    // Lahan yang masih punya pesanan nggak bisa dipilih.
    expect(find.text('Masih ada pesanan yang berjalan'), findsOneWidget);
    await ketuk(tester, find.text('Unsur Hara'));
    await ketuk(tester, find.text('Lanjut pilih jadwal'));

    expect(find.text('LANGKAH 2 DARI 3'), findsOneWidget);
    // Tombol kembali mundur satu langkah, isian langkah satu tetap ada.
    await ketuk(tester, find.byTooltip('Kembali'));
    expect(find.text('LANGKAH 1 DARI 3'), findsOneWidget);
    await ketuk(tester, find.text('Lanjut pilih jadwal'));

    final tanggal = besokTambah(2);
    await ketuk(tester, kotakTanggal(tanggal));
    await ketuk(tester, find.text('Siang'));
    await tester.enterText(find.byType(TextField), 'Parkir di warung depan');
    await ketuk(tester, find.text('Lanjut ke ringkasan'));

    expect(find.text('Udah pas?', findRichText: true), findsOneWidget);
    expect(find.text('Pekarangan Dramaga'), findsOneWidget);
    expect(find.text(tanggalPanjang(tanggal)), findsOneWidget);

    await ketuk(tester, find.text('Ajukan pesanan'));

    expect(isiRequest(server, 'pesanan/'), {
      'lahan': 'lahan-1',
      'jenis': 2,
      'tanggal_usulan': tanggalApi(tanggal),
      'sesi_usulan': 'siang',
      'catatan': 'Parkir di warung depan',
    });
    // Habis diajukan langsung ke detail pesanan barunya.
    expect(find.text('PESANAN WJ-0030'), findsOneWidget);
    expect(find.text('Ubah usulan jadwal'), findsOneWidget);
  });

  testWidgets('petugas majuin tugas satu langkah tiap pencet', (tester) async {
    final server = await bukaApp(
      tester,
      peran: 'petugas',
      tugas: [tugasContoh()],
    );

    expect(find.text('1 TUGAS BERJALAN'), findsOneWidget);
    expect(find.text('Tandai sampel diambil'), findsOneWidget);

    await ketuk(tester, find.text('Kebun Lereng Cibodas'));
    expect(find.text('TUGAS WJ-0012'), findsOneWidget);
    expect(find.text('Pemilik: Sari Rahayu'), findsOneWidget);
    expect(find.text('Pacet, Cianjur'), findsOneWidget);
    expect(find.text('-6,78000 · 107,05000'), findsOneWidget);

    await ketuk(tester, find.text('Tandai sampel diambil'));
    expect(isiRequest(server, 'tugas/12/lanjut/'), {'ke': 'sampel_diambil'});
    expect(find.text('Mulai proses'), findsOneWidget);

    await ketuk(tester, find.text('Mulai proses'));
    expect(isiRequest(server, 'tugas/12/lanjut/'), {'ke': 'diproses'});
    // Pas Diproses, tombolnya ganti jadi pintu ke form hasil Modul C.
    expect(find.widgetWithText(FilledButton, 'Isi hasil'), findsOneWidget);
  });

  group('pilih lahan kalau lahannya banyak', () {
    // Empat lahan bisa dipesan, tiga belum. Totalnya lewat batas lima.
    List<Map<String, dynamic>> banyakLahan() => [
      for (final n in ['Kebun Satu', 'Kebun Dua', 'Kebun Tiga', 'Kebun Empat'])
        {
          'id': 'id-$n',
          'nama': n,
          'alamat': 'Desa $n',
          'luas_m2': '100.00',
          'bisa_dipesan': true,
          'alasan': null,
        },
      for (final n in ['Sawah Barat', 'Sawah Timur', 'Sawah Utara'])
        {
          'id': 'id-$n',
          'nama': n,
          'alamat': null,
          'luas_m2': null,
          'bisa_dipesan': false,
          'alasan': 'Data lahan belum lengkap, termasuk titik lokasinya',
        },
    ];

    Future<void> bukaForm(WidgetTester tester, {String? lahanId}) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final server = ServerPalsu()..lahanPilihan = banyakLahan();
      await tester.pumpWidget(
        ChangeNotifierProvider<Sesi>.value(
          value: server.sesi(),
          child: MaterialApp(home: FormPesananScreen(lahanId: lahanId)),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('lahan terkunci dilipat dan bisa dicari', (tester) async {
      await bukaForm(tester);

      expect(find.text('Cari nama atau alamat lahan'), findsOneWidget);
      expect(find.text('3 lahan belum bisa dipesan'), findsOneWidget);
      expect(find.text('Sawah Barat'), findsNothing);

      await ketuk(tester, find.text('3 lahan belum bisa dipesan'));
      expect(find.text('Sawah Barat'), findsOneWidget);

      // Balik ke atas, ke kolom cari.
      await tester.fling(find.byType(ListView), const Offset(0, 800), 2000);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'empat');
      await tester.pumpAndSettle();
      expect(find.text('Kebun Empat'), findsOneWidget);
      expect(find.text('Kebun Satu'), findsNothing);

      // Lahan terkunci yang dicari tetap muncul biar keliatan alasannya.
      await tester.enterText(find.byType(TextField), 'timur');
      await tester.pumpAndSettle();
      expect(find.text('Sawah Timur'), findsOneWidget);
      expect(
        find.text('Data lahan belum lengkap, termasuk titik lokasinya'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(
        find.text('Nggak ada lahan yang cocok sama "zzz".'),
        findsOneWidget,
      );
    });

    testWidgets('belum milih lahan, tombol lanjut belum jalan', (tester) async {
      await bukaForm(tester);

      await ketuk(tester, find.text('Lanjut pilih jadwal'));
      expect(find.text('LANGKAH 1 DARI 3'), findsOneWidget);
    });

    testWidgets('lahan dari luar langsung kepilih', (tester) async {
      await bukaForm(tester, lahanId: 'id-Kebun Tiga');

      await ketuk(tester, find.text('Lanjut pilih jadwal'));
      expect(find.text('LANGKAH 2 DARI 3'), findsOneWidget);
    });

    testWidgets('lahan dari luar yang terkunci nggak ikut kepilih', (
      tester,
    ) async {
      await bukaForm(tester, lahanId: 'id-Sawah Barat');

      await ketuk(tester, find.text('Lanjut pilih jadwal'));
      expect(find.text('LANGKAH 1 DARI 3'), findsOneWidget);
    });
  });
}
