import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/features/pemeriksaan/models/pesanan.dart';

/// Panggilan API Modul B.
class PesananService {
  PesananService({ApiClient? api}) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// Pesanan milik yang login, paling baru duluan.
  Future<List<Pesanan>> daftar() async {
    final data = await _api.get('pesanan/') as List;
    return [
      for (final item in data)
        Pesanan.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }
}
