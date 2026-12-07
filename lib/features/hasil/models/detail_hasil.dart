import 'package:wiji_mobile/features/hasil/models/hasil_pemeriksaan.dart';

class PengukuranUnsurHara {
  const PengukuranUnsurHara({
    required this.id,
    required this.nama,
    required this.nilai,
    required this.satuan,
    required this.metode,
  });

  final int id;
  final String nama;
  final double nilai;
  final String satuan;
  final String metode;

  factory PengukuranUnsurHara.fromJson(Map<String, dynamic> json) {
    return PengukuranUnsurHara(
      id: json['id'] as int,
      nama: json['nama_unsur'] as String,
      nilai: double.parse(json['nilai'].toString()),
      satuan: json['satuan'] as String,
      metode: (json['metode'] as String?) ?? '',
    );
  }
}

class DetailHasil {
  const DetailHasil({
    required this.hasil,
    required this.kelembapan,
    required this.bahanOrganik,
    required this.tekstur,
    required this.catatan,
    required this.adaDokumen,
    required this.unsurHara,
    this.bolehUbahMandiri = false,
  });

  final HasilPemeriksaan hasil;
  final double? kelembapan;
  final double? bahanOrganik;
  final String tekstur;
  final String catatan;
  final bool adaDokumen;
  final List<PengukuranUnsurHara> unsurHara;
  final bool bolehUbahMandiri;

  factory DetailHasil.fromJson(Map<String, dynamic> json) {
    return DetailHasil(
      hasil: HasilPemeriksaan.fromJson(json),
      kelembapan: json['kelembapan'] == null
          ? null
          : double.parse(json['kelembapan'].toString()),
      bahanOrganik: json['bahan_organik'] == null
          ? null
          : double.parse(json['bahan_organik'].toString()),
      tekstur: (json['tekstur'] as String?) ?? '',
      catatan: (json['catatan'] as String?) ?? '',
      adaDokumen: json['ada_dokumen'] as bool,
      bolehUbahMandiri: json['boleh_ubah_mandiri'] == true,
      unsurHara: [
        for (final item in json['nutrient_measurements'] as List)
          PengukuranUnsurHara.fromJson(Map<String, dynamic>.from(item as Map)),
      ],
    );
  }
}
