import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/features/lahan/services/lahan_service.dart';

/// Server Wiji bohongan khusus endpoint Modul A.
class ServerPalsuLahan {
  ServerPalsuLahan({List<Map<String, dynamic>>? lahan})
    : lahan = lahan ?? [lahanContoh()];

  List<Map<String, dynamic>> lahan;

  /// Kalau true, semua request dibalas error server.
  bool error = false;

  final requests = <http.Request>[];

  late final ApiClient api = ApiClient(
    httpClient: MockClient(_jawab),
    baseUrl: 'http://wiji.tes',
  );

  LahanService get service => LahanService(api: api);

  http.Request? terakhir(String path) =>
      requests.lastWhere((r) => r.url.path == '/api/v1/$path');

  Future<http.Response> _jawab(http.Request req) async {
    requests.add(req);
    if (error) {
      return _json({'detail': 'Server lagi gangguan.'}, 500);
    }

    if (req.method == 'GET' && req.url.path == '/api/v1/lahan/') {
      final status = req.url.queryParameters['status'];
      final q = (req.url.queryParameters['q'] ?? '').toLowerCase();

      final hasil = lahan.where((item) {
        final diarsipkan = item['diarsipkan'] == true;
        if (status == 'archived' && !diarsipkan) return false;
        if (status == 'active' && diarsipkan) return false;
        if (status == 'draft' && item['status'] != 'draft') return false;
        if (q.isEmpty) return true;

        final nama = (item['nama'] as String? ?? '').toLowerCase();
        final alamat = (item['alamat'] as String? ?? '').toLowerCase();
        return nama.contains(q) || alamat.contains(q);
      }).toList();

      return _json(hasil);
    }

    if (req.method == 'GET' && req.url.path == '/api/v1/tujuan-pengelolaan/') {
      return _json([
        {'id': 1, 'nama': 'Pangan keluarga', 'aktif': true},
        {'id': 2, 'nama': 'Mengurangi erosi', 'aktif': true},
      ]);
    }

    if (req.method == 'GET' && req.url.path == '/api/v1/lokasi/reverse/') {
      return _json({
        'display_name': 'Pacet, Cianjur, Jawa Barat',
        'lat': req.url.queryParameters['lat'],
        'lon': req.url.queryParameters['lon'],
      });
    }

    if (req.method == 'GET' && req.url.path == '/api/v1/lokasi/cuaca-iklim/') {
      return _json({
        'lat': -6.78,
        'lon': 107.05,
        'data_lingkungan': {
          'status': 'available',
          'source': 'Open-Meteo',
          'message': 'Data cuaca berhasil diambil.',
          'timezone': 'Asia/Jakarta',
          'weather_description': 'Berawan',
          'current': {
            'time': '2026-12-08T10:00',
            'temperature_2m': 28.5,
            'relative_humidity_2m': 75,
            'precipitation': 0,
            'wind_speed_10m': 6.2,
          },
          'units': {
            'temperature_2m': '°C',
            'relative_humidity_2m': '%',
            'precipitation': 'mm',
            'wind_speed_10m': 'km/h',
          },
        },
        'iklim_historis': {
          'status': 'available',
          'source': 'NASA POWER',
          'message': 'Data iklim berhasil diambil.',
          'rainfall_30d': 120,
          'rainfall_annual': 1400,
          'units': {'rainfall_30d': 'mm', 'rainfall_annual': 'mm'},
          'latest_data_date': '2026-12-01',
        },
      });
    }

    if (req.method == 'POST' && req.url.path == '/api/v1/lahan/') {
      final data = Map<String, dynamic>.from(jsonDecode(req.body) as Map);
      final penggunaan = data['penggunaan'] as String?;
      final lahanBaru = <String, dynamic>{
        ...data,
        'id': 'lahan-baru',
        'penggunaan_label': switch (penggunaan) {
          'sawah' => 'Sawah',
          'kebun' => 'Kebun',
          'pekarangan' => 'Pekarangan',
          'ladang' => 'Ladang',
          'tambak' => 'Tambak',
          'lainnya' => 'Lainnya',
          _ => 'Belum diisi',
        },
        'tujuan': [
          for (final id in data['tujuan'] as List? ?? const [])
            {
              'id': id,
              'nama': id == 1 ? 'Pangan keluarga' : 'Mengurangi erosi',
              'slug': id == 1 ? 'pangan-keluarga' : 'mengurangi-erosi',
              'deskripsi': '',
            },
        ],
        'foto': null,
        'diarsipkan': false,
        'dapat_dihapus': true,
        'punya_koordinat':
            data['latitude'] != null && data['longitude'] != null,
        'status': data['latitude'] == null ? 'draft' : 'active',
      };
      lahan.add(lahanBaru);
      return _json(lahanBaru, 201);
    }

    final ubah = RegExp(r'^/api/v1/lahan/([^/]+)/$').firstMatch(req.url.path);
    if (req.method == 'PATCH' && ubah != null) {
      final id = ubah.group(1);
      final data = Map<String, dynamic>.from(jsonDecode(req.body) as Map);
      if (data['tujuan'] is List) {
        data['tujuan'] = [
          for (final idTujuan in data['tujuan'] as List)
            {
              'id': idTujuan,
              'nama': idTujuan == 1 ? 'Pangan keluarga' : 'Mengurangi erosi',
              'slug': idTujuan == 1 ? 'pangan-keluarga' : 'mengurangi-erosi',
              'deskripsi': '',
            },
        ];
      }
      data['penggunaan_label'] = switch (data['penggunaan']) {
        'sawah' => 'Sawah',
        'kebun' => 'Kebun',
        'pekarangan' => 'Pekarangan',
        'ladang' => 'Ladang',
        'tambak' => 'Tambak',
        'lainnya' => 'Lainnya',
        _ => 'Belum diisi',
      };
      for (final item in lahan) {
        if (item['id'] == id) {
          item.addAll(data);
          return _json(item);
        }
      }
      return _json({'detail': 'Tidak ditemukan.'}, 404);
    }

    final arsip = RegExp(r'^/api/v1/lahan/([^/]+)/arsip/$')
        .firstMatch(req.url.path);
    if (req.method == 'POST' && arsip != null) {
      final id = arsip.group(1);
      for (final item in lahan) {
        if (item['id'] == id) {
          item['diarsipkan'] = true;
          item['status'] = 'archived';
          return _json(item);
        }
      }
      return _json({'detail': 'Tidak ditemukan.'}, 404);
    }

    final pulihkan = RegExp(r'^/api/v1/lahan/([^/]+)/pulihkan/$')
        .firstMatch(req.url.path);
    if (req.method == 'POST' && pulihkan != null) {
      final id = pulihkan.group(1);
      for (final item in lahan) {
        if (item['id'] == id) {
          item['diarsipkan'] = false;
          item['status'] = 'active';
          return _json(item);
        }
      }
      return _json({'detail': 'Tidak ditemukan.'}, 404);
    }

    final hapus = RegExp(r'^/api/v1/lahan/([^/]+)/$').firstMatch(req.url.path);
    if (req.method == 'DELETE' && hapus != null) {
      final id = hapus.group(1);
      final index = lahan.indexWhere((item) => item['id'] == id);
      if (index == -1) return _json({'detail': 'Tidak ditemukan.'}, 404);
      if (lahan[index]['status'] != 'draft' ||
          lahan[index]['dapat_dihapus'] != true) {
        return _json({'detail': 'Lahan ini tidak dapat dihapus.'}, 409);
      }
      lahan.removeAt(index);
      return http.Response('', 204);
    }

    final cocok = RegExp(r'^/api/v1/lahan/([^/]+)/$').firstMatch(req.url.path);
    if (req.method == 'GET' && cocok != null) {
      final id = cocok.group(1);
      for (final item in lahan) {
        if (item['id'] == id) return _json(item);
      }
      return _json({'detail': 'Tidak ditemukan.'}, 404);
    }

    return _json({'detail': 'Tidak ditemukan.'}, 404);
  }

  http.Response _json(Object data, [int status = 200]) => http.Response(
    jsonEncode(data),
    status,
    headers: {'content-type': 'application/json'},
  );
}

Map<String, dynamic> lahanContoh({
  String id = 'b3f1c2d4-0000-4000-8000-000000000001',
  String nama = 'Kebun Lereng Cibodas',
  String alamat = 'Pacet, Cianjur',
  String penggunaan = 'kebun',
  String penggunaanLabel = 'Kebun',
  double? luasM2 = 1200,
  bool diarsipkan = false,
  String status = 'active',
  bool dapatDihapus = true,
  List<Object> tujuan = const [
    {'id': 1, 'nama': 'Pangan keluarga'},
  ],
}) => {
  'id': id,
  'nama': nama,
  'alamat': alamat,
  'latitude': -6.78,
  'longitude': 107.05,
  'luas_m2': luasM2,
  'penggunaan': penggunaan,
  'penggunaan_label': penggunaanLabel,
  'kondisi': 'Tanah subur',
  'foto': null,
  'tujuan': tujuan,
  'punya_koordinat': true,
  'dapat_dihapus': dapatDihapus,
  'diarsipkan': diarsipkan,
  'status': status,
  'dibuat_pada': '2026-09-28T09:00:00+07:00',
  'diperbarui_pada': '2026-09-29T09:00:00+07:00',
};
