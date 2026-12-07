import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';

const tokenAsli = 'token-asli-123';
const passwordBenar = 'tanahsubur123';

/// Server Wiji bohongan buat test. Cuma ngerti endpoint auth dan nyatet semua request.
class ServerPalsu {
  ServerPalsu({this.peran = 'pemilik'});

  String peran;

  /// Kalau true, semua request gagal kayak lagi nggak ada internet.
  bool offline = false;

  /// Isi `GET pesanan/`. Bikin isinya pakai [pesananContoh].
  List<Map<String, dynamic>> pesanan = [];

  /// Kalau true, `GET pesanan/` dijawab error server.
  bool pesananError = false;

  final requests = <http.Request>[];

  Map<String, dynamic> get akun => {
    'id': 7,
    'username': 'sari',
    'nama': 'Sari Rahayu',
    'email': 'sari@contoh.id',
    'peran': peran,
    'peran_label': switch (peran) {
      'petugas' => 'Petugas Pemeriksa',
      'admin' => 'Admin',
      _ => 'Pemilik Lahan',
    },
    'inisial': 'SR',
  };

  late final ApiClient api = ApiClient(
    httpClient: MockClient(_jawab),
    baseUrl: 'http://wiji.tes',
  );

  /// Bikin sesi yang belum dicek. [tokenTersimpan] ceritanya token yang kesimpen di HP.
  Sesi sesi({String? tokenTersimpan}) {
    SharedPreferences.setMockInitialValues({'wiji_token': ?tokenTersimpan});
    return Sesi(api: api, jedaPembuka: Duration.zero);
  }

  /// Request terakhir ke [path], misalnya `auth/login/`.
  http.Request? terakhir(String path) =>
      requests.lastWhere((r) => r.url.path == '/api/v1/$path');

  Future<http.Response> _jawab(http.Request req) async {
    requests.add(req);
    if (offline) throw http.ClientException('offline');

    final body = req.body.isEmpty ? const {} : jsonDecode(req.body) as Map;
    switch ((req.method, req.url.path)) {
      case ('GET', '/api/v1/auth/me/'):
        return req.headers['Authorization'] == 'Token $tokenAsli'
            ? _json(akun)
            : _json({'detail': 'Token tidak valid.'}, 403);
      case ('POST', '/api/v1/auth/login/'):
        return body['password'] == passwordBenar
            ? _json({'token': tokenAsli, 'akun': akun})
            : _json({
                'non_field_errors': [
                  'Nama pengguna atau kata sandi salah. Coba lagi.',
                ],
              }, 400);
      case ('POST', '/api/v1/auth/register/'):
        if (body['email'] == 'dipakai@contoh.id') {
          return _json({
            'email': ['Email ini sudah terdaftar.'],
          }, 400);
        }
        return _json({'token': tokenAsli, 'akun': akun}, 201);
      case ('POST', '/api/v1/auth/logout/'):
        return http.Response('', 204);
      case ('GET', '/api/v1/pesanan/'):
        if (pesananError) {
          return _json({'detail': 'Server lagi gangguan.'}, 500);
        }
        return peran == 'pemilik'
            ? _json(pesanan)
            : _json({'detail': 'Halaman ini khusus pemilik lahan.'}, 403);
    }
    return _json({'detail': 'Tidak ditemukan.'}, 404);
  }

  http.Response _json(Object data, [int status = 200]) => http.Response(
    jsonEncode(data),
    status,
    headers: {'content-type': 'application/json'},
  );
}

/// Satu pesanan kayak balasan `GET pesanan/`. Bawaannya dijadwalkan Sabtu 3 Oktober pagi.
Map<String, dynamic> pesananContoh({
  int id = 12,
  String status = 'dijadwalkan',
  String statusLabel = 'Dijadwalkan',
  String lahan = 'Kebun Lereng Cibodas',
}) => {
  'id': id,
  'kode': 'WJ-${id.toString().padLeft(4, '0')}',
  'status': status,
  'status_label': statusLabel,
  'lahan': {'id': 'b3f1c2d4-0000-4000-8000-000000000001', 'nama': lahan},
  'jenis': {
    'id': 1,
    'nama': 'Pemeriksaan dasar',
    'slug': 'dasar',
    'deskripsi': '',
    'tingkat': 1,
  },
  'petugas': 'Bima',
  'tanggal_usulan': '2026-10-02',
  'sesi_usulan': 'siang',
  'tanggal_final': '2026-10-03',
  'sesi_final': 'pagi',
  'catatan': '',
  'dibuat_pada': '2026-09-28T09:00:00+07:00',
  'diperbarui_pada': '2026-09-29T09:00:00+07:00',
};
