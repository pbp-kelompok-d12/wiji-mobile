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
}
