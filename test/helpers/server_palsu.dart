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

  /// Isi `GET pesanan/pilihan-lahan/`: satu lahan bisa dipesan, satu nggak.
  List<Map<String, dynamic>> lahanPilihan = [
    {
      'id': 'lahan-1',
      'nama': 'Pekarangan Dramaga',
      'alamat': 'Bogor',
      'luas_m2': '450.00',
      'bisa_dipesan': true,
      'alasan': null,
    },
    {
      'id': 'lahan-2',
      'nama': 'Kebun Lereng Cibodas',
      'alamat': 'Cianjur',
      'luas_m2': '1200.00',
      'bisa_dipesan': false,
      'alasan': 'Masih ada pesanan yang berjalan',
    },
  ];

  /// Isi `GET tugas/` buat petugas. Bikin isinya pakai [tugasContoh].
  List<Map<String, dynamic>> tugas = [];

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
    return _modulB(req, body) ?? _json({'detail': 'Tidak ditemukan.'}, 404);
  }

  /// Endpoint Modul B yang alamatnya ada id-nya, misalnya `pesanan/12/batalkan/`.
  http.Response? _modulB(http.Request req, Map body) {
    final path = req.url.path.replaceFirst('/api/v1/', '');
    final cocok = RegExp(
      r'^(pesanan|tugas)/(\d+)/(batalkan/|jadwal-ulang/|lanjut/)?$',
    ).firstMatch(path);
    switch ((req.method, path)) {
      case ('GET', 'pesanan/pilihan-lahan/'):
        return _json(lahanPilihan);
      case ('GET', 'jenis-pemeriksaan/'):
        return _json(jenisContoh);
      case ('POST', 'pesanan/'):
        final lahan = lahanPilihan.firstWhere((l) => l['id'] == body['lahan']);
        final baru =
            pesananContoh(
                id: 30,
                status: 'diajukan',
                statusLabel: 'Diajukan',
                lahan: lahan['nama'] as String,
              )
              ..['tanggal_usulan'] = body['tanggal_usulan']
              ..['sesi_usulan'] = body['sesi_usulan']
              ..['tanggal_final'] = null
              ..['sesi_final'] = ''
              ..['petugas'] = null
              ..['catatan'] = body['catatan'];
        pesanan.insert(0, baru);
        return _json(_detail(baru), 201);
      case ('GET', 'tugas/'):
        return peran == 'petugas'
            ? _json(tugas)
            : _json({'detail': 'Halaman ini khusus petugas.'}, 403);
    }
    if (cocok == null) return null;

    final daftar = cocok[1] == 'pesanan' ? pesanan : tugas;
    final id = int.parse(cocok[2]!);
    final item = daftar.where((p) => p['id'] == id).firstOrNull;
    if (item == null) return _json({'detail': 'Tidak ditemukan.'}, 404);

    switch ((req.method, cocok[3])) {
      case ('GET', null):
        return _json(_detail(item));
      case ('PATCH', null):
        item
          ..['tanggal_usulan'] = body['tanggal_usulan']
          ..['sesi_usulan'] = body['sesi_usulan']
          ..['catatan'] = body['catatan'];
        return _json(_detail(item));
      case ('POST', 'batalkan/'):
        if ((body['alasan'] as String? ?? '').isEmpty) {
          return _json({
            'alasan': ['Alasan pembatalan wajib diisi.'],
          }, 400);
        }
        _ganti(item, 'dibatalkan', catatan: body['alasan'] as String);
        return _json(_detail(item));
      case ('POST', 'jadwal-ulang/'):
        _ganti(item, 'dikonfirmasi', jenis: 'jadwal_ulang');
        item
          ..['tanggal_usulan'] = body['tanggal']
          ..['sesi_usulan'] = body['sesi']
          ..['tanggal_final'] = null
          ..['sesi_final'] = '';
        return _json(_detail(item));
      case ('POST', 'lanjut/'):
        final berikut = item['langkah_berikut'] as Map?;
        if (berikut == null || berikut['ke'] != body['ke']) {
          return _json({
            'detail':
                'Status pesanan sudah berubah. Muat ulang, lalu coba lagi.',
          }, 409);
        }
        _ganti(item, berikut['ke'] as String);
        item['langkah_berikut'] = _langkahPetugas[item['status']];
        return _json(_detail(item));
    }
    return null;
  }

  // Riwayat tiap pesanan. Kalau belum ada, dibikin dari status sekarang.
  final _riwayat = <int, List<Map<String, dynamic>>>{};

  List<Map<String, dynamic>> _riwayatDari(Map<String, dynamic> item) =>
      _riwayat.putIfAbsent(item['id'] as int, () {
        final sampai = _alurStatus.indexOf(item['status']);
        return [
          for (var i = 0; i <= sampai; i++)
            _catatanRiwayat(_alurStatus[i], DateTime(2026, 9, 24 + i)),
        ];
      });

  void _ganti(
    Map<String, dynamic> item,
    String status, {
    String jenis = 'status',
    String catatan = '',
  }) {
    _riwayatDari(item).add(
      _catatanRiwayat(status, DateTime(2026, 9, 30), jenis: jenis)
        ..['catatan'] = catatan,
    );
    item
      ..['status'] = status
      ..['status_label'] = _labelStatus[status];
  }

  /// Detail kayak balasan server: plus riwayat dan tombol yang boleh muncul.
  Map<String, dynamic> _detail(Map<String, dynamic> item) {
    final status = item['status'];
    return {
      ...item,
      'riwayat': _riwayatDari(item),
      'bisa_ubah_usulan': status == 'diajukan',
      'bisa_batal': [
        'diajukan',
        'dikonfirmasi',
        'dijadwalkan',
      ].contains(status),
      'bisa_jadwal_ulang': ['dikonfirmasi', 'dijadwalkan'].contains(status),
    };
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
    'nama': 'Dasar',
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

const _alurStatus = [
  'diajukan',
  'dikonfirmasi',
  'dijadwalkan',
  'sampel_diambil',
  'diproses',
  'selesai',
];

const _labelStatus = {
  'diajukan': 'Diajukan',
  'dikonfirmasi': 'Dikonfirmasi',
  'dijadwalkan': 'Dijadwalkan',
  'sampel_diambil': 'Sampel diambil',
  'diproses': 'Diproses',
  'selesai': 'Selesai',
  'dibatalkan': 'Dibatalkan',
};

/// Langkah petugas berikutnya, sama kayak LANGKAH_BERIKUTNYA di web.
const _langkahPetugas = {
  'dijadwalkan': {'ke': 'sampel_diambil', 'label': 'Tandai sampel diambil'},
  'sampel_diambil': {'ke': 'diproses', 'label': 'Mulai proses'},
};

Map<String, dynamic> _catatanRiwayat(
  String status,
  DateTime waktu, {
  String jenis = 'status',
}) => {
  'jenis': jenis,
  'jenis_label': jenis,
  'status_sebelum': '',
  'status_sesudah': status,
  'oleh': 'Sari Rahayu',
  'catatan': '',
  'tanggal_lama': null,
  'tanggal_baru': null,
  'dibuat_pada': '${waktu.toIso8601String()}+07:00',
};

const jenisContoh = [
  {
    'id': 1,
    'nama': 'Dasar',
    'slug': 'dasar',
    'deskripsi': 'Mengukur pH, tekstur, kelembapan, dan bahan organik tanah.',
    'tingkat': 1,
  },
  {
    'id': 2,
    'nama': 'Unsur Hara',
    'slug': 'unsur-hara',
    'deskripsi': 'Semua data Dasar, ditambah unsur hara.',
    'tingkat': 2,
  },
];

/// Satu tugas kayak balasan `GET tugas/`: pesanan plus lokasi, pemilik, dan langkah berikutnya.
Map<String, dynamic> tugasContoh({
  int id = 12,
  String status = 'dijadwalkan',
  String lahan = 'Kebun Lereng Cibodas',
}) => {
  ...pesananContoh(
    id: id,
    status: status,
    statusLabel: _labelStatus[status]!,
    lahan: lahan,
  ),
  'lahan': {
    'id': 'lahan-2',
    'nama': lahan,
    'alamat': 'Pacet, Cianjur',
    'latitude': '-6.780000',
    'longitude': '107.050000',
    'luas_m2': '1200.00',
  },
  'catatan': 'Parkir motor di warung depan.',
  'pemilik': 'Sari Rahayu',
  'langkah_berikut': _langkahPetugas[status],
};
