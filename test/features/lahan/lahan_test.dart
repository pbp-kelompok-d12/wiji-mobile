import 'package:flutter_test/flutter_test.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/features/lahan/models/lahan.dart';

import 'server_palsu_lahan.dart';

void main() {
  test('Lahan.fromJson membaca angka, tujuan, dan status', () {
    final lahan = Lahan.fromJson(
      lahanContoh(
        tujuan: const [
          {'id': 1, 'nama': 'Pangan keluarga'},
          'Konservasi',
        ],
      ),
    );

    expect(lahan.id, 'b3f1c2d4-0000-4000-8000-000000000001');
    expect(lahan.nama, 'Kebun Lereng Cibodas');
    expect(lahan.latitude, -6.78);
    expect(lahan.longitude, 107.05);
    expect(lahan.luasM2, 1200);
    expect(lahan.penggunaan, 'kebun');
    expect(lahan.penggunaanLabel, 'Kebun');
    expect(lahan.tujuan.map((item) => item.nama), [
      'Pangan keluarga',
      'Konservasi',
    ]);
    expect(lahan.tujuan.first.id, 1);
    expect(lahan.status, StatusLahan.aktif);
    expect(lahan.labelLuas, '1.200 m²');
    expect(lahan.labelKoordinat, '-6,780000, 107,050000');
  });

  test('status arsip dan draf dibaca dari API', () {
    final arsip = Lahan.fromJson(
      lahanContoh(diarsipkan: true, status: 'archived'),
    );
    final draf = Lahan.fromJson(lahanContoh(status: 'draft'));

    expect(arsip.status, StatusLahan.diarsipkan);
    expect(arsip.diarsipkan, isTrue);
    expect(draf.status, StatusLahan.draf);
  });

  test('tujuan dari API tetap punya id ketika hanya menerima angka', () {
    final lahan = Lahan.fromJson(
      lahanContoh(tujuan: const [1, 2]),
    );

    expect(lahan.tujuan.map((item) => item.id), [1, 2]);
    expect(lahan.labelTujuan, 'Belum dipilih');
  });

  test('nilai kosong tetap aman ditampilkan', () {
    final lahan = Lahan.fromJson({
      'id': 'lahan-kosong',
      'nama': null,
      'alamat': null,
      'latitude': null,
      'longitude': null,
      'luas_m2': null,
      'penggunaan': null,
      'kondisi': '',
      'tujuan': null,
      'diarsipkan': false,
      'status': 'active',
    });

    expect(lahan.nama, 'Lahan tanpa nama');
    expect(lahan.labelAlamat, 'Belum ada alamat');
    expect(lahan.labelLuas, 'Luas belum diisi');
    expect(lahan.labelKoordinat, 'Belum ada titik');
    expect(lahan.labelKondisi, 'Belum diisi');
    expect(lahan.labelTujuan, 'Belum dipilih');
    expect(lahan.tujuan, isEmpty);
  });

  test('LahanService mengirim query arsip dan q', () async {
    final server = ServerPalsuLahan(
      lahan: [
        lahanContoh(),
        lahanContoh(
          id: 'lahan-arsip',
          nama: 'Lahan Arsip',
          diarsipkan: true,
          status: 'archived',
        ),
      ],
    );

    final arsip = await server.service.daftar(arsip: true);
    expect(arsip.single.nama, 'Lahan Arsip');
    expect(server.requests.last.url.queryParameters['status'], 'archived');

    final cari = await server.service.daftar(q: '  kebun  ');
    expect(cari.single.nama, 'Kebun Lereng Cibodas');
    expect(server.requests.last.url.queryParameters['q'], 'kebun');
    expect(server.requests.last.url.queryParameters['status'], 'active');
  });

  test('LahanService detail meneruskan error server', () async {
    final server = ServerPalsuLahan();

    await expectLater(
      server.service.detail('tidak-ada'),
      throwsA(isA<ApiException>()),
    );
  });
}
