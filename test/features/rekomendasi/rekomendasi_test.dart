import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/rekomendasi/models/rekomendasi_data.dart';
import 'package:wiji_mobile/features/rekomendasi/screens/daftar_rencana_screen.dart';
import 'package:wiji_mobile/features/rekomendasi/screens/rekomendasi_screen.dart';
import 'package:wiji_mobile/features/rekomendasi/screens/simpan_rencana_sheet.dart';
import 'package:wiji_mobile/features/rekomendasi/services/rekomendasi_service.dart';

const _lahanId = 'b3f1c2d4-0000-4000-8000-000000000001';

Map<String, dynamic> _tanamanJson() => {
  'id': 9,
  'nama': 'Kara benguk',
  'nama_latin': 'Mucuna pruriens',
  'fungsi': 'Legum pengikat nitrogen.',
  'deskripsi': 'Mendukung pemulihan tanah.',
  'kondisi_pertumbuhan': 'Tumbuh baik di dataran rendah.',
  'kontaminan_ditangani': '',
  'tersedia_di_indonesia': true,
  'risiko_penggunaan': '',
  'sumber_penelitian': '',
};

Map<String, dynamic> _rekomendasiJson({bool risiko = false}) => {
  'lahan': {'id': _lahanId, 'nama': 'Pekarangan Dramaga', 'luas_m2': '450.00'},
  'hasil': {
    'id': 15,
    'tanggal_pemeriksaan': '2026-11-01',
    'asal': 'wiji',
    'sumber': 'Laboratorium Tanah',
  },
  'tujuan': {
    'id': 3,
    'nama': 'Tambah kesuburan',
    'slug': 'tambah-kesuburan',
    'deskripsi': '',
  },
  'rekomendasi': risiko
      ? []
      : [
          {
            'tanaman': _tanamanJson(),
            'skor': 84,
            'alasan': ['Fungsi tanaman cocok dengan tujuan pengelolaan.'],
            'kelengkapan_data': 67,
            'input_snapshot': {'ph': '6.50'},
            'data_lingkungan': {'status': 'unavailable'},
            'versi_aturan': 'v1',
          },
        ],
  'diblokir': [],
  'kelengkapan_data': 67,
  'input_snapshot': {'ph': '6.50'},
  'data_lingkungan': {'status': 'unavailable'},
  'versi_aturan': 'v1',
  'risiko_tinggi': risiko,
  'temuan_risiko': risiko
      ? {
          'risiko_tinggi': true,
          'temuan': 'Timbal (Pb): 380 mg/kg',
          'sumber': 'Laboratorium Tanah',
          'alasan': 'Penilaian pihak kompeten diperlukan sebelum menanam.',
        }
      : null,
};

Map<String, dynamic> _rencanaJson() => {
  'id': 21,
  'lahan': {'id': _lahanId, 'nama': 'Pekarangan Dramaga', 'luas_m2': '450.00'},
  'rekomendasi': {
    'id': 31,
    'tanaman': _tanamanJson(),
    'tujuan': {
      'id': 3,
      'nama': 'Tambah kesuburan',
      'slug': 'tambah-kesuburan',
      'deskripsi': '',
    },
    'hasil_pemeriksaan': {
      'id': 15,
      'tanggal_pemeriksaan': '2026-11-01',
      'asal': 'wiji',
      'sumber': 'Laboratorium Tanah',
    },
    'skor': 84,
    'alasan': ['Sesuai dengan tujuan pengelolaan.'],
    'input_snapshot': {'ph': '6.50'},
    'data_lingkungan': {'status': 'unavailable'},
    'kelengkapan_data': 67,
    'versi_aturan': 'v1',
    'dibuat_pada': '2026-11-01T08:00:00Z',
  },
  'luas_tanam_m2': '120.00',
  'jumlah_bibit': 80,
  'tanggal_tanam': '2026-12-15',
  'catatan': '',
  'status': 'direncanakan',
  'status_label': 'Direncanakan',
  'dibuat_pada': '2026-11-01T08:00:00Z',
  'diperbarui_pada': '2026-11-01T08:00:00Z',
};

http.Response _json(Object? body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

ApiClient _apiLayar({bool risikoTinggi = false}) => ApiClient(
  baseUrl: 'https://wiji.test',
  httpClient: MockClient((request) async {
    if (request.url.path == '/api/v1/lahan/') {
      return _json([
        {
          'id': _lahanId,
          'nama': 'Pekarangan Dramaga',
          'alamat': 'Bogor',
          'luas_m2': '450.00',
          'penggunaan': 'pekarangan',
          'penggunaan_label': 'Pekarangan',
          'kondisi': '',
          'tujuan': [],
          'punya_koordinat': false,
          'diarsipkan': false,
          'status': 'active',
          'dapat_dihapus': false,
        },
      ]);
    }
    if (request.url.path == '/api/v1/tujuan-pengelolaan/') {
      return _json([
        {
          'id': 3,
          'nama': 'Tambah kesuburan',
          'slug': 'tambah-kesuburan',
          'deskripsi': '',
        },
      ]);
    }
    if (request.url.path == '/api/v1/hasil/') {
      return _json([
        {
          'id': 15,
          'lahan': _lahanId,
          'lahan_nama': 'Pekarangan Dramaga',
          'asal': 'wiji',
          'asal_label': 'Hasil Wiji',
          'status_hasil': 'final',
          'status_hasil_label': 'Final',
          'tanggal_pemeriksaan': '2026-11-01',
          'ph': '6.50',
          'sumber': 'Laboratorium Tanah',
        },
      ]);
    }
    if (request.url.path == '/api/v1/lahan/$_lahanId/rekomendasi/') {
      return _json(_rekomendasiJson(risiko: risikoTinggi));
    }
    if (request.url.path == '/api/v1/hasil/15/') {
      return _json({
        'id': 15,
        'lahan': _lahanId,
        'lahan_nama': 'Pekarangan Dramaga',
        'asal': 'wiji',
        'asal_label': 'Hasil Wiji',
        'status_hasil': 'final',
        'status_hasil_label': 'Final',
        'tanggal_pemeriksaan': '2026-11-01',
        'ph': '6.50',
        'sumber': 'Laboratorium Tanah',
        'kelembapan': '45.00',
        'bahan_organik': '3.00',
        'tekstur': 'Lempung',
        'catatan': '',
        'ada_dokumen': false,
        'boleh_ubah_mandiri': false,
        'boleh_kelola_draf': false,
        'pesanan': null,
        'nutrient_measurements': [],
        'contaminant_findings': [
          {
            'id': 1,
            'kontaminan': 7,
            'kontaminan_nama': 'Timbal (Pb)',
            'status': 'terdeteksi',
            'status_label': 'Terdeteksi',
            'nilai': '380.000000',
            'satuan': 'mg/kg',
            'batas_deteksi': null,
            'metode': 'ICP-MS',
            'catatan': '',
          },
        ],
      });
    }
    return _json({'detail': 'Tidak ditemukan.'}, 404);
  }),
);

void main() {
  group('Module E models and validation', () {
    test('parses scored candidates and backend high-risk detail', () {
      final recommendation = HasilRekomendasi.fromJson(
        _rekomendasiJson(risiko: true),
      );

      expect(recommendation.hasilId, 15);
      expect(recommendation.risikoTinggi, isTrue);
      expect(recommendation.kandidat, isEmpty);
      expect(recommendation.ringkasanRisiko, 'Timbal (Pb): 380 mg/kg');
      expect(recommendation.sumberRisiko, 'Laboratorium Tanah');
    });

    test('parses a planting plan and its recommendation snapshot', () {
      final plan = RencanaTanam.fromJson(_rencanaJson());

      expect(plan.id, 21);
      expect(plan.tanaman.nama, 'Kara benguk');
      expect(plan.skor, 84);
      expect(plan.jumlahBibit, 80);
      expect(plan.luasTanamM2, 120);
      expect(plan.status, StatusRencana.direncanakan);
      expect(plan.hasilId, 15);
      expect(plan.luasLahanM2, 450);
    });

    test('rejects invalid seed counts and planting areas', () {
      expect(validasiJumlahBibit('0'), isNotNull);
      expect(validasiJumlahBibit('-1'), isNotNull);
      expect(validasiJumlahBibit('4'), isNull);
      expect(validasiLuasTanam('0'), isNotNull);
      expect(validasiLuasTanam('-2'), isNotNull);
      expect(validasiLuasTanam('451', maksimum: 450), isNotNull);
      expect(validasiLuasTanam('120', maksimum: 450), isNull);
    });
  });

  group('RekomendasiService', () {
    test('sends selected land, inspection, and objective to the API', () async {
      late http.Request request;
      final api = ApiClient(
        baseUrl: 'https://wiji.test',
        httpClient: MockClient((value) async {
          request = value;
          return _json(_rekomendasiJson());
        }),
      )..token = 'owner-token';

      final result = await RekomendasiService(api: api)
          .hitung(lahanId: _lahanId, hasilId: 15, tujuanId: 3);

      expect(request.method, 'GET');
      expect(request.url.path, '/api/v1/lahan/$_lahanId/rekomendasi/');
      expect(request.url.queryParameters, {'hasil': '15', 'tujuan': '3'});
      expect(request.headers['Authorization'], 'Token owner-token');
      expect(result.kandidat.single.skor, 84);
      expect(result.kandidat.single.tanaman.nama, 'Kara benguk');
    });

    test(
      'creates, updates, and deletes a plan using the existing API client',
      () async {
        final requests = <http.Request>[];
        final api = ApiClient(
          baseUrl: 'https://wiji.test',
          httpClient: MockClient((request) async {
            requests.add(request);
            return switch (request.method) {
              'POST' => _json(_rencanaJson(), 201),
              'PATCH' => _json(_rencanaJson()),
              'DELETE' => http.Response('', 204),
              _ => _json({'detail': 'Metode tidak didukung.'}, 405),
            };
          }),
        );
        final service = RekomendasiService(api: api);
        final response = HasilRekomendasi.fromJson(_rekomendasiJson());
        final candidate = response.kandidat.single;

        final created = await service.simpan(
          hasil: response,
          kandidat: candidate,
          luasTanamM2: 120,
          jumlahBibit: 80,
          tanggalTanam: DateTime(2026, 12, 15),
        );
        await service.ubahStatus(created.id, StatusRencana.berjalan);
        await service.hapus(created.id);

        expect(created.status, StatusRencana.direncanakan);
        expect(requests.map((request) => request.method), [
          'POST',
          'PATCH',
          'DELETE',
        ]);
        expect(requests.first.url.path, '/api/v1/rencana/');
        final payload = jsonDecode(requests.first.body) as Map<String, dynamic>;
        expect(payload['lahan'], _lahanId);
        expect(payload['hasil'], 15);
        expect(payload['tujuan'], 3);
        expect(payload['tanaman'], 9);
        expect(payload['tanggal_tanam'], '2026-12-15');
        expect(jsonDecode(requests[1].body)['status'], 'berjalan');
        expect(requests.last.url.path, '/api/v1/rencana/21/');
      },
    );

    test('surfaces backend errors as ApiException', () async {
      final api = ApiClient(
        baseUrl: 'https://wiji.test',
        httpClient: MockClient(
          (_) async => _json({'error': 'Data tanah belum mencukupi.'}, 400),
        ),
      );

      await expectLater(
        RekomendasiService(api: api)
            .hitung(lahanId: _lahanId, hasilId: 15, tujuanId: 3),
        throwsA(
          isA<ApiException>().having(
            (error) => error.message,
            'message',
            contains('Data tanah belum mencukupi.'),
          ),
        ),
      );
    });
  });

  group('RekomendasiScreen', () {
    testWidgets('loads real land choices and displays API recommendations', (
      tester,
    ) async {
      final requests = <http.Request>[];
      final api = ApiClient(
        baseUrl: 'https://wiji.test',
        httpClient: MockClient((request) async {
          requests.add(request);
          if (request.url.path == '/api/v1/lahan/') {
            return _json([
              {
                'id': _lahanId,
                'nama': 'Pekarangan Dramaga',
                'alamat': 'Bogor',
                'luas_m2': '450.00',
                'penggunaan': 'pekarangan',
                'penggunaan_label': 'Pekarangan',
                'kondisi': '',
                'tujuan': [],
                'punya_koordinat': false,
                'diarsipkan': false,
                'status': 'active',
                'dapat_dihapus': false,
              },
            ]);
          }
          if (request.url.path == '/api/v1/tujuan-pengelolaan/') {
            return _json([
              {
                'id': 3,
                'nama': 'Tambah kesuburan',
                'slug': 'tambah-kesuburan',
                'deskripsi': '',
              },
            ]);
          }
          if (request.url.path == '/api/v1/hasil/') {
            expect(request.url.queryParameters['lahan'], _lahanId);
            return _json([
              {
                'id': 15,
                'lahan': _lahanId,
                'lahan_nama': 'Pekarangan Dramaga',
                'asal': 'wiji',
                'asal_label': 'Hasil Wiji',
                'status_hasil': 'final',
                'status_hasil_label': 'Final',
                'tanggal_pemeriksaan': '2026-11-01',
                'ph': '6.50',
                'sumber': 'Laboratorium Tanah',
              },
            ]);
          }
          if (request.url.path == '/api/v1/lahan/$_lahanId/rekomendasi/') {
            expect(request.url.queryParameters, {'hasil': '15', 'tujuan': '3'});
            return _json(_rekomendasiJson());
          }
          return _json({'detail': 'Tidak ditemukan.'}, 404);
        }),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<Sesi>(
          create: (_) => Sesi(api: api, jedaPembuka: Duration.zero),
          child: const MaterialApp(home: RekomendasiScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pekarangan Dramaga'), findsWidgets);
      expect(find.text('Hasil pemeriksaan final'), findsOneWidget);

      await tester.ensureVisible(find.text('Tampilkan rekomendasi'));
      await tester.tap(find.text('Tampilkan rekomendasi'));
      await tester.pumpAndSettle();

      expect(find.text('Kara benguk'), findsOneWidget);
      expect(find.text('84'), findsOneWidget);
      expect(find.text('Simpan jadi rencana'), findsOneWidget);
      expect(
        requests.any((request) => request.url.path.endsWith('/rekomendasi/')),
        isTrue,
      );
    });

    testWidgets('shows a retry state when the land API fails', (tester) async {
      final api = ApiClient(
        baseUrl: 'https://wiji.test',
        httpClient: MockClient(
          (_) async => _json({'detail': 'Server lagi gangguan.'}, 500),
        ),
      );
      await tester.pumpWidget(
        ChangeNotifierProvider<Sesi>(
          create: (_) => Sesi(api: api, jedaPembuka: Duration.zero),
          child: const MaterialApp(home: RekomendasiScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Server lagi gangguan.'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
    });

    testWidgets('shows server contamination findings and opens the result', (
      tester,
    ) async {
      final api = _apiLayar(risikoTinggi: true);
      await tester.pumpWidget(
        ChangeNotifierProvider<Sesi>(
          create: (_) => Sesi(api: api, jedaPembuka: Duration.zero),
          child: const MaterialApp(home: RekomendasiScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Tampilkan rekomendasi'));
      await tester.tap(find.text('Tampilkan rekomendasi'));
      await tester.pumpAndSettle();

      expect(find.text('Ada kontaminan di tanahnya'), findsOneWidget);
      expect(find.text('Timbal (Pb): 380 mg/kg'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -450));
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.text('Lihat hasil pemeriksaan')).dy,
        lessThan(600),
      );
      await tester.tap(find.text('Lihat hasil pemeriksaan'));
      await tester.pumpAndSettle();

      expect(find.text('Temuan kontaminan'), findsOneWidget);
      expect(find.text('Timbal (Pb)'), findsOneWidget);
      expect(find.textContaining('380 mg/kg'), findsOneWidget);
      expect(find.textContaining('380.000000'), findsNothing);
    });
  });

  group('Planting plan screens', () {
    testWidgets('refreshes the list when its tab becomes active again', (
      tester,
    ) async {
      var aktif = true;
      var requests = 0;
      final api = ApiClient(
        baseUrl: 'https://wiji.test',
        httpClient: MockClient((request) async {
          if (request.method == 'GET' &&
              request.url.path == '/api/v1/rencana/') {
            requests++;
            return _json({
              'results': [_rencanaJson()],
            });
          }
          return _json({'detail': 'Tidak ditemukan.'}, 404);
        }),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: Column(
                children: [
                  Expanded(
                    child: TickerMode(
                      enabled: aktif,
                      child: DaftarRencanaScreen(
                        service: RekomendasiService(api: api),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => aktif = !aktif),
                    child: const Text('Ganti tab'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(requests, 1);

      await tester.tap(find.text('Ganti tab'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ganti tab'));
      await tester.pumpAndSettle();

      expect(requests, 2);
    });

    testWidgets('loads the plan list and advances status from its detail', (
      tester,
    ) async {
      final requests = <http.Request>[];
      final api = ApiClient(
        baseUrl: 'https://wiji.test',
        httpClient: MockClient((request) async {
          requests.add(request);
          if (request.method == 'GET' &&
              request.url.path == '/api/v1/rencana/') {
            return _json({
              'results': [_rencanaJson()],
            });
          }
          if (request.method == 'GET' &&
              request.url.path == '/api/v1/rencana/21/') {
            return _json(_rencanaJson());
          }
          if (request.method == 'PATCH' &&
              request.url.path == '/api/v1/rencana/21/') {
            return _json({
              ..._rencanaJson(),
              'status': 'berjalan',
              'status_label': 'Sedang berjalan',
            });
          }
          return _json({'detail': 'Tidak ditemukan.'}, 404);
        }),
      );
      final service = RekomendasiService(api: api);

      await tester.pumpWidget(
        MaterialApp(home: DaftarRencanaScreen(service: service)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kara benguk'), findsOneWidget);
      expect(find.textContaining('80 bibit'), findsOneWidget);

      await tester.tap(find.text('Kara benguk'));
      await tester.pumpAndSettle();
      expect(find.text('Detail rencana'), findsOneWidget);
      expect(find.text('Jumlah bibit'), findsOneWidget);

      await tester.tap(find.text('Berjalan'));
      await tester.pumpAndSettle();
      final patch = requests.firstWhere((item) => item.method == 'PATCH');
      expect(jsonDecode(patch.body)['status'], 'berjalan');
      expect(find.text('Status rencana: Sedang berjalan.'), findsOneWidget);
    });
  });
}
