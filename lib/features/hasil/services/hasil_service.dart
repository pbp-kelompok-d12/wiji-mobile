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

}
