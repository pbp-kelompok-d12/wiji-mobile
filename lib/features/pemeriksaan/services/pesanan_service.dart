import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/utils/tanggal.dart';
import 'package:wiji_mobile/features/pemeriksaan/models/pesanan.dart';

/// Panggilan API Modul B. Aturan (boleh batal atau nggak, tanggal yang sah,
/// dsb.) tetap dicek server, HP cuma nampilin hasilnya.
class PesananService {
  PesananService({ApiClient? api}) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// Pesanan milik yang login, paling baru duluan.
  Future<List<Pesanan>> daftar() => _daftar('pesanan/');

  /// Detail pesanan plus riwayat dan tombol apa aja yang boleh muncul.
  Future<Pesanan> detail(int id) => _satu(_api.get('pesanan/$id/'));

  /// Lahan pemilik buat form pesan, termasuk yang belum bisa dipesan.
  Future<List<LahanPilihan>> pilihanLahan() async {
    final data = await _api.get('pesanan/pilihan-lahan/') as List;
    return [
      for (final item in data)
        LahanPilihan.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  Future<List<JenisPemeriksaan>> jenis() async {
    final data = await _api.get('jenis-pemeriksaan/') as List;
    return [
      for (final item in data)
        JenisPemeriksaan.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  Future<Pesanan> pesan({
    required String lahanId,
    required int jenisId,
    required DateTime tanggal,
    required String sesi,
    String catatan = '',
  }) => _satu(
    _api.post(
      'pesanan/',
      body: {
        'lahan': lahanId,
        'jenis': jenisId,
        'tanggal_usulan': tanggalApi(tanggal),
        'sesi_usulan': sesi,
        'catatan': catatan,
      },
    ),
  );

  /// Ganti tanggal, sesi, atau catatan. Cuma bisa selama masih Diajukan.
  Future<Pesanan> ubahUsulan(
    int id, {
    required DateTime tanggal,
    required String sesi,
    String catatan = '',
  }) => _satu(
    _api.patch(
      'pesanan/$id/',
      body: {
        'tanggal_usulan': tanggalApi(tanggal),
        'sesi_usulan': sesi,
        'catatan': catatan,
      },
    ),
  );

  Future<Pesanan> batalkan(int id, {required String alasan}) =>
      _satu(_api.post('pesanan/$id/batalkan/', body: {'alasan': alasan}));

  /// Minta jadwal baru. Status balik ke Dikonfirmasi sampai admin ngejadwalin lagi.
  Future<Pesanan> jadwalUlang(
    int id, {
    required DateTime tanggal,
    required String sesi,
    required String alasan,
  }) => _satu(
    _api.post(
      'pesanan/$id/jadwal-ulang/',
      body: {'tanggal': tanggalApi(tanggal), 'sesi': sesi, 'alasan': alasan},
    ),
  );

  /// Tugas petugas yang login, jadwal terdekat duluan.
  Future<List<Pesanan>> daftarTugas() => _daftar('tugas/');

  Future<Pesanan> detailTugas(int id) => _satu(_api.get('tugas/$id/'));

  /// Majuin status tugas satu langkah. [ke] dikirim biar dobel pencet nggak
  /// ngelompatin langkah (server jawab 409 kalau statusnya udah berubah).
  Future<Pesanan> lanjut(int id, {required String ke}) =>
      _satu(_api.post('tugas/$id/lanjut/', body: {'ke': ke}));

  Future<List<Pesanan>> _daftar(String path) async {
    final data = await _api.get(path) as List;
    return [
      for (final item in data)
        Pesanan.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  Future<Pesanan> _satu(Future<dynamic> request) async =>
      Pesanan.fromJson(Map<String, dynamic>.from(await request as Map));
}
