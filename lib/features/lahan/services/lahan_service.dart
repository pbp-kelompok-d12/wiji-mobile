import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/features/lahan/models/lahan.dart';

/// Semua request Modul A lewat sini. Halaman nggak boleh manggil `ApiClient`
/// langsung biar bentuk data dan pesan errornya seragam.
class LahanService {
  LahanService({ApiClient? api}) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// Daftar lahan milik pengguna yang lagi login.
  ///
  /// [arsip] true buat tab Arsip (`?arsip=1`), [q] buat cari nama atau alamat.
  Future<List<Lahan>> daftar({bool arsip = false, String? q}) async {
    final query = <String, String>{};
    if (arsip) query['arsip'] = '1';

    final kataKunci = q?.trim() ?? '';
    if (kataKunci.isNotEmpty) query['q'] = kataKunci;

    final data = await _api.get('lahan/', query: query);
    if (data is! List) {
      throw ApiException('Daftar lahan tidak dapat dibaca. Coba lagi.');
    }

    final hasil = <Lahan>[];
    for (final item in data) {
      if (item is! Map) {
        throw ApiException('Daftar lahan tidak dapat dibaca. Coba lagi.');
      }
      hasil.add(Lahan.fromJson(Map<String, dynamic>.from(item)));
    }
    return hasil;
  }

  Future<Lahan> detail(String id) async {
    final data = await _api.get('lahan/$id/');
    if (data is! Map) {
      throw ApiException('Detail lahan tidak dapat dibaca. Coba lagi.');
    }

    return Lahan.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> arsipkan(String id) async {
    await _api.post('lahan/$id/arsip/');
  }

  Future<Lahan> tambah(Map<String, dynamic> data) async {
    final hasil = await _api.post('lahan/', body: data);
    if (hasil is! Map) {
      throw ApiException('Lahan tidak dapat disimpan. Coba lagi.');
    }
    return Lahan.fromJson(Map<String, dynamic>.from(hasil));
  }

  Future<Lahan> ubah(String id, Map<String, dynamic> data) async {
    final hasil = await _api.patch('lahan/$id/', body: data);
    if (hasil is! Map) {
      throw ApiException('Perubahan lahan tidak dapat disimpan. Coba lagi.');
    }
    return Lahan.fromJson(Map<String, dynamic>.from(hasil));
  }

  Future<List<TujuanPengelolaan>> tujuanPengelolaan() async {
    final data = await _api.get('tujuan-pengelolaan/');
    final hasil = _daftarPeta(
      data,
      pesan: 'Pilihan tujuan pengelolaan tidak dapat dibaca. Coba lagi.',
    );
    return [
      for (final item in hasil)
        if (item['aktif'] != false) TujuanPengelolaan.fromJson(item),
    ];
  }

  List<Map<String, dynamic>> _daftarPeta(
    dynamic data, {
    required String pesan,
  }) {
    final items = data is Map ? data['results'] : data;
    if (items is! List) throw ApiException(pesan);

    final hasil = <Map<String, dynamic>>[];
    for (final item in items) {
      if (item is! Map) throw ApiException(pesan);
      hasil.add(Map<String, dynamic>.from(item));
    }
    return hasil;
  }
}
