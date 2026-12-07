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

class TemuanKontaminan {
  const TemuanKontaminan({
    required this.id,
    required this.jenisId,
    required this.nama,
    required this.status,
    required this.statusLabel,
    required this.nilai,
    required this.satuan,
    required this.batasDeteksi,
    required this.metode,
    required this.catatan,
  });

  final int id;
  final int jenisId;
  final String nama;
  final String status;
  final String statusLabel;
  final String? nilai;
  final String satuan;
  final String? batasDeteksi;
  final String metode;
  final String catatan;

  factory TemuanKontaminan.fromJson(Map<String, dynamic> json) {
    return TemuanKontaminan(
      id: json['id'] as int,
      jenisId: json['kontaminan'] as int,
      nama: json['kontaminan_nama'] as String,
      status: json['status'] as String,
      statusLabel: json['status_label'] as String,
      nilai: json['nilai']?.toString(),
      satuan: json['satuan'] as String,
      batasDeteksi: json['batas_deteksi']?.toString(),
      metode: json['metode'] as String,
      catatan: json['catatan'] as String,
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
    this.kontaminan = const [],
    this.bolehUbahMandiri = false,
    this.bolehKelolaDraf = false,
    this.pesananId,
  });

  final HasilPemeriksaan hasil;
  final double? kelembapan;
  final double? bahanOrganik;
  final String tekstur;
  final String catatan;
  final bool adaDokumen;
  final List<PengukuranUnsurHara> unsurHara;
  final List<TemuanKontaminan> kontaminan;
  final bool bolehUbahMandiri;
  final bool bolehKelolaDraf;
  final int? pesananId;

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
      bolehKelolaDraf: json['boleh_kelola_draf'] == true,
      pesananId: json['pesanan'] as int?,
      kontaminan: [
        for (final item in json['contaminant_findings'] as List? ?? [])
          TemuanKontaminan.fromJson(Map<String, dynamic>.from(item as Map)),
      ],
      unsurHara: [
        for (final item in json['nutrient_measurements'] as List)
          PengukuranUnsurHara.fromJson(Map<String, dynamic>.from(item as Map)),
      ],
    );
  }
}
