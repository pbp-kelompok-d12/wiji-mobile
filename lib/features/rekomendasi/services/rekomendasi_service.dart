import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/features/rekomendasi/models/rekomendasi_data.dart';

class RekomendasiService {
  RekomendasiService({ApiClient? api}) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  Future<HasilRekomendasi> hitung({
    required String lahanId,
    required int hasilId,
    required int tujuanId,
  }) async {
    final data = await _api.get(
      'lahan/$lahanId/rekomendasi/',
      query: {'hasil': '$hasilId', 'tujuan': '$tujuanId'},
    );
    if (data is! Map) {
      throw ApiException('Data rekomendasi tidak dapat dibaca.');
    }
    try {
      return HasilRekomendasi.fromJson(Map<String, dynamic>.from(data));
    } on FormatException {
      throw ApiException('Data rekomendasi dari server tidak lengkap.');
    }
  }

  Future<RencanaTanam> simpan({
    required HasilRekomendasi hasil,
    required KandidatRekomendasi kandidat,
    double? luasTanamM2,
    int? jumlahBibit,
    DateTime? tanggalTanam,
    String catatan = '',
  }) async {
    final body = <String, Object?>{
      'lahan': hasil.lahanId,
      'hasil': hasil.hasilId,
      'tujuan': hasil.tujuanId,
      'tanaman': kandidat.tanaman.id,
      'catatan': catatan,
      'luas_tanam_m2': luasTanamM2?.toStringAsFixed(2),
      'jumlah_bibit': jumlahBibit,
      'tanggal_tanam': tanggalTanam == null ? null : _formatDate(tanggalTanam),
    };
    final data = await _api.post('rencana/', body: body);
    if (data is! Map) {
      throw ApiException('Rencana tidak dapat disimpan. Coba lagi.');
    }
    try {
      return RencanaTanam.fromJson(Map<String, dynamic>.from(data));
    } on FormatException {
      throw ApiException('Data rencana dari server tidak lengkap.');
    }
  }

  Future<List<RencanaTanam>> daftar({String? status}) async {
    final query = <String, String>{};
    if (status != null && status.isNotEmpty) query['status'] = status;
    final data = await _api.get('rencana/', query: query);
    if (data is! Map || data['results'] is! List) {
      throw ApiException('Daftar rencana tidak dapat dibaca.');
    }
    try {
      return [
        for (final item in data['results'] as List)
          RencanaTanam.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
    } on FormatException {
      throw ApiException('Data rencana dari server tidak lengkap.');
    }
  }

  Future<RencanaTanam> detail(int id) async {
    final data = await _api.get('rencana/$id/');
    if (data is! Map) throw ApiException('Detail rencana tidak dapat dibaca.');
    try {
      return RencanaTanam.fromJson(Map<String, dynamic>.from(data));
    } on FormatException {
      throw ApiException('Data detail rencana dari server tidak lengkap.');
    }
  }

  Future<RencanaTanam> ubah(int id, Map<String, Object?> perubahan) async {
    final data = await _api.patch('rencana/$id/', body: perubahan);
    if (data is! Map) throw ApiException('Perubahan rencana tidak terbaca.');
    try {
      return RencanaTanam.fromJson(Map<String, dynamic>.from(data));
    } on FormatException {
      throw ApiException('Data rencana dari server tidak lengkap.');
    }
  }

  Future<RencanaTanam> ubahStatus(int id, StatusRencana status) =>
      ubah(id, {'status': status.nilaiApi});

  Future<void> hapus(int id) async {
    await _api.delete('rencana/$id/');
  }

  static String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
