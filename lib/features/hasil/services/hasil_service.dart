import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/features/hasil/models/detail_hasil.dart';
import 'package:wiji_mobile/features/hasil/models/hasil_pemeriksaan.dart';

class HasilService {
  HasilService({ApiClient? api}) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  Future<List<HasilPemeriksaan>> daftar({String? lahanId, String? asal}) async {
    final query = <String, String>{};

    if (lahanId != null && lahanId.isNotEmpty) {
      query['lahan'] = lahanId;
    }

    if (asal != null && asal.isNotEmpty) {
      query['asal'] = asal;
    }

    final data = await _api.get('hasil/', query: query);

    if (data is! List) {
      throw ApiException(
        'Data hasil pemeriksaan tidak dapat dibaca. Coba lagi.',
      );
    }

    return [
      for (final item in data)
        HasilPemeriksaan.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  Future<DetailHasil> detail(int id) async {
    final data = await _api.get('hasil/$id/');

    if (data is! Map) {
      throw ApiException(
        'Detail hasil pemeriksaan tidak dapat dibaca. Coba lagi.',
      );
    }

    return DetailHasil.fromJson(Map<String, dynamic>.from(data));
  }

  Future<Map<String, String>> pilihanLahan() async {
    final data = await _api.get('hasil/pilihan-lahan/');

    if (data is! List) {
      throw ApiException('Pilihan lahan tidak dapat dibaca.');
    }

    return {
      for (final item in data) item['id'] as String: item['nama'] as String,
    };
  }

  Future<int> tambahMandiri(Map<String, String> data) async {
    final respons = await _api.post('hasil/', body: data);

    if (respons is Map && respons['id'] is int) {
      return respons['id'] as int;
    }

    throw ApiException(
      'Status penyimpanan belum bisa dipastikan. Cek daftar hasil sebelum mencoba lagi.',
    );
  }

  Future<int> ubahMandiri(int id, Map<String, String> data) async {
    await _api.patch('hasil/$id/', body: data);
    return id;
  }

  Future<void> hapusMandiri(int id) async {
    await _api.delete('hasil/$id/');
  }

  Future<PengukuranUnsurHara> simpanUnsurHara({
    required int hasilId,
    required Map<String, String> data,
    int? pengukuranId,
  }) async {
    final respons = pengukuranId == null
        ? await _api.post('hasil/$hasilId/unsur-hara/', body: data)
        : await _api.patch('unsur-hara/$pengukuranId/', body: data);

    if (respons is! Map) {
      throw ApiException('Respons pengukuran tidak dapat dibaca.');
    }

    return PengukuranUnsurHara.fromJson(
      Map<String, dynamic>.from(respons),
    );
  }

  Future<void> hapusUnsurHara(int pengukuranId) async {
    await _api.delete('unsur-hara/$pengukuranId/');
  }

  Future<Map<int, String>> jenisKontaminan() async {
    final respons = await _api.get('hasil/jenis-kontaminan/');
    if (respons is! List) {
      throw ApiException('Daftar jenis kontaminan tidak dapat dibaca.');
    }

    return {
      for (final item in respons) item['id'] as int: item['nama'] as String,
    };
  }

  Future<TemuanKontaminan> simpanKontaminan({
    required int hasilId,
    required Map<String, Object?> data,
    int? temuanId,
  }) async {
    final respons = temuanId == null
        ? await _api.post('hasil/$hasilId/kontaminan/', body: data)
        : await _api.patch('kontaminan/$temuanId/', body: data);

    if (respons is! Map) {
      throw ApiException('Respons temuan kontaminan tidak dapat dibaca.');
    }

    return TemuanKontaminan.fromJson(Map<String, dynamic>.from(respons));
  }

  Future<void> hapusKontaminan(int temuanId) async {
    await _api.delete('kontaminan/$temuanId/');
  }

  Future<DetailHasil?> ambilDrafPetugas(int pesananId) async {
    final data = await _api.get('tugas/$pesananId/hasil/');
    if (data == null) return null;

    if (data is! Map) {
      throw ApiException('Draf hasil tidak dapat dibaca.');
    }
    return DetailHasil.fromJson(Map<String, dynamic>.from(data));
  }

  Future<int> simpanDrafPetugas(
    int pesananId,
    Map<String, String> data,
  ) async {
    final respons = await _api.post('tugas/$pesananId/hasil/', body: data);
    if (respons is Map && respons['id'] is int) {
      return respons['id'] as int;
    }
    throw ApiException('Status penyimpanan draf belum bisa dipastikan.');
  }

  Future<void> finalisasiHasil(int hasilId) async {
    await _api.post('hasil/$hasilId/finalisasi/');
  }


}
