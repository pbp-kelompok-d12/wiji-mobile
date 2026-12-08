import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/features/lahan/models/cuaca_iklim.dart';
import 'package:wiji_mobile/features/lahan/models/lahan.dart';

/// Semua request Modul A lewat sini. Halaman nggak boleh manggil `ApiClient`
/// langsung biar bentuk data dan pesan errornya seragam.
class LahanService {
  LahanService({ApiClient? api}) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// Daftar lahan milik pengguna yang lagi login.
  ///
  /// [arsip] true buat tab Arsip (`?status=archived`), [q] buat cari nama atau alamat.
  Future<List<Lahan>> daftar({bool arsip = false, String? q}) async {
    final query = <String, String>{
      'status': arsip ? 'archived' : 'active',
    };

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

  Future<void> pulihkan(String id) async {
    await _api.post('lahan/$id/pulihkan/');
  }

  Future<void> hapus(String id) async {
    await _api.delete('lahan/$id/');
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

  Future<String> alamatDariKoordinat({
    required double latitude,
    required double longitude,
  }) async {
    final data = await _api.get(
      'lokasi/reverse/',
      query: _queryKoordinat(latitude, longitude),
    );
    if (data is! Map || data['display_name'] is! String) {
      throw ApiException('Alamat dari lokasi yang dipilih tidak valid.');
    }

    final alamat = (data['display_name'] as String).trim();
    if (alamat.isEmpty) {
      throw ApiException('Alamat untuk titik yang dipilih tidak ditemukan.');
    }
    return alamat;
  }

  Future<CuacaIklimLahan> cuacaIklim({
    required double latitude,
    required double longitude,
  }) async {
    final data = await _api.get(
      'lokasi/cuaca-iklim/',
      query: _queryKoordinat(latitude, longitude),
    );
    if (data is! Map) {
      throw ApiException('Data cuaca dan iklim tidak dapat dibaca.');
    }

    try {
      return CuacaIklimLahan.fromJson(Map<String, dynamic>.from(data));
    } on FormatException {
      throw ApiException('Data cuaca dan iklim dari server tidak valid.');
    }
  }

  Map<String, String> _queryKoordinat(double latitude, double longitude) {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw ApiException('Koordinat lokasi tidak valid.');
    }
    return {
      'lat': latitude.toStringAsFixed(6),
      'lon': longitude.toStringAsFixed(6),
    };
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
