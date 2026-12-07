class HasilPemeriksaan {
  const HasilPemeriksaan({
    required this.id,
    required this.lahanId,
    required this.lahanNama,
    required this.asal,
    required this.asalLabel,
    required this.statusHasil,
    required this.statusHasilLabel,
    required this.tanggalPemeriksaan,
    required this.ph,
    required this.sumber,
  });

  final int id;
  final String lahanId;
  final String lahanNama;
  final String asal;
  final String asalLabel;
  final String statusHasil;
  final String statusHasilLabel;
  final DateTime tanggalPemeriksaan;
  final double? ph;
  final String sumber;

  factory HasilPemeriksaan.fromJson(Map<String, dynamic> json) {
    return HasilPemeriksaan(
      id: json['id'] as int,
      lahanId: json['lahan'] as String,
      lahanNama: (json['lahan_nama'] as String?) ?? '',
      asal: json['asal'] as String,
      asalLabel: json['asal_label'] as String,
      statusHasil: json['status_hasil'] as String,
      statusHasilLabel: json['status_hasil_label'] as String,
      tanggalPemeriksaan: DateTime.parse(
        json['tanggal_pemeriksaan'] as String,
      ),
      ph: json['ph'] == null
          ? null
          : double.parse(json['ph'].toString()),
      sumber: (json['sumber'] as String?) ?? '',
    );
  }

  String get namaLahanTampilan =>
      lahanNama.trim().isEmpty ? 'Lahan tanpa nama' : lahanNama;

  String get phTampilan =>
      ph == null ? 'Belum diisi' : ph!.toStringAsFixed(2);
}