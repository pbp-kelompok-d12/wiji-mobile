/// Status lahan yang ditampilkan di aplikasi.
///
/// Server cuma ngasih `active`, `draft`, atau `archived`; labelnya disesuaikan
/// biar enak dibaca di HP.
enum StatusLahan {
  aktif('Aktif'),
  draf('Draf'),
  diarsipkan('Diarsipkan');

  const StatusLahan(this.label);

  final String label;

  static StatusLahan dariApi(String? status, {bool diarsipkan = false}) {
    if (diarsipkan || status == 'archived') return StatusLahan.diarsipkan;
    if (status == 'draft') return StatusLahan.draf;
    return StatusLahan.aktif;
  }
}

/// Satu pilihan tujuan pengelolaan. Endpoint `tujuan-pengelolaan/` balikin
/// bentuk lengkap, tapi `GET lahan/` bisa juga cuma ngasih nama tujuan.
class TujuanPengelolaan {
  const TujuanPengelolaan({
    this.id,
    required this.nama,
    this.slug,
    this.deskripsi = '',
    this.aktif = true,
  });

  final int? id;
  final String nama;
  final String? slug;
  final String deskripsi;
  final bool aktif;

  factory TujuanPengelolaan.fromJson(Map<String, dynamic> json) {
    return TujuanPengelolaan(
      id: _angkaBulat(json['id']),
      nama: _teks(json['nama']) ?? '',
      slug: _teks(json['slug']),
      deskripsi: _teks(json['deskripsi']) ?? '',
      aktif: json['aktif'] != false,
    );
  }
}

/// Data satu lahan, sesuai balasan `GET /api/v1/lahan/` dan detailnya.
class Lahan {
  const Lahan({
    required this.id,
    required this.nama,
    required this.alamat,
    required this.luasM2,
    required this.penggunaan,
    required this.penggunaanLabel,
    required this.kondisi,
    required this.tujuan,
    required this.status,
    this.latitude,
    this.longitude,
    this.foto,
    this.punyaKoordinat = false,
    this.diarsipkan = false,
    this.dapatDihapus = false,
    this.dibuatPada,
    this.diperbaruiPada,
  });

  final String id;
  final String nama;
  final String alamat;
  final double? latitude;
  final double? longitude;
  final double? luasM2;
  final String penggunaan;
  final String penggunaanLabel;
  final String kondisi;
  final String? foto;
  final List<TujuanPengelolaan> tujuan;
  final bool punyaKoordinat;
  final bool diarsipkan;
  final bool dapatDihapus;
  final StatusLahan status;
  final DateTime? dibuatPada;
  final DateTime? diperbaruiPada;

  factory Lahan.fromJson(Map<String, dynamic> json) {
    final latitude = _angka(json['latitude']);
    final longitude = _angka(json['longitude']);
    final diarsipkan = json['diarsipkan'] == true;
    final kodePenggunaan = _teks(json['penggunaan']);

    return Lahan(
      id: _teks(json['id']) ?? '',
      nama: _teks(json['nama']) ?? 'Lahan tanpa nama',
      alamat: _teks(json['alamat']) ?? '',
      latitude: latitude,
      longitude: longitude,
      luasM2: _angka(json['luas_m2']),
      penggunaan: kodePenggunaan ?? '',
      penggunaanLabel:
          _teks(json['penggunaan_label']) ?? _labelPenggunaan(kodePenggunaan),
      kondisi: _teks(json['kondisi']) ?? '',
      foto: _teks(json['foto']),
      tujuan: _bacaTujuan(json['tujuan']),
      punyaKoordinat:
          json['punya_koordinat'] == true ||
          (latitude != null && longitude != null),
      diarsipkan: diarsipkan,
      dapatDihapus: json['dapat_dihapus'] == true,
      status: StatusLahan.dariApi(_teks(json['status']), diarsipkan: diarsipkan),
      dibuatPada: _tanggal(json['dibuat_pada']),
      diperbaruiPada: _tanggal(json['diperbarui_pada']),
    );
  }

  /// Field yang boleh dikirim balik ke server. `tujuan` cuma dikirim kalau
  /// id-nya udah diketahui (misalnya hasil pilihan dari form).
  Map<String, dynamic> toJson() {
    final idTujuan = [
      for (final item in tujuan)
        if (item.id != null) item.id,
    ];

    return {
      'nama': nama,
      'alamat': alamat.isEmpty ? null : alamat,
      'latitude': latitude,
      'longitude': longitude,
      'luas_m2': luasM2,
      'penggunaan': penggunaan.isEmpty ? null : penggunaan,
      'kondisi': kondisi,
      if (idTujuan.isNotEmpty) 'tujuan': idTujuan,
    };
  }

  String get labelAlamat => alamat.isEmpty ? 'Belum ada alamat' : alamat;

  String get labelLuas {
    final luas = luasM2;
    if (luas == null) return 'Luas belum diisi';
    return '${_formatAngka(luas)} m²';
  }

  String get labelKoordinat {
    final lat = latitude;
    final lon = longitude;
    if (lat == null || lon == null) return 'Belum ada titik';
    return '${_formatKoordinat(lat)}, ${_formatKoordinat(lon)}';
  }

  String get labelKondisi => kondisi.isEmpty ? 'Belum diisi' : kondisi;

  String get labelTujuan {
    final namaTujuan = tujuan
        .map((item) => item.nama)
        .where((nama) => nama.isNotEmpty)
        .toList();
    return namaTujuan.isEmpty ? 'Belum dipilih' : namaTujuan.join(', ');
  }
}

List<TujuanPengelolaan> _bacaTujuan(Object? value) {
  if (value is! List) return const [];

  return [
    for (final item in value)
      if (item is Map)
        TujuanPengelolaan.fromJson(Map<String, dynamic>.from(item))
      else if (item is num)
        TujuanPengelolaan(id: item.toInt(), nama: '')
      else if (item != null)
        TujuanPengelolaan(nama: item.toString()),
  ];
}

String? _teks(Object? value) {
  if (value == null) return null;
  final teks = value.toString().trim();
  return teks.isEmpty ? null : teks;
}

double? _angka(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }
  return null;
}

int? _angkaBulat(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

DateTime? _tanggal(Object? value) {
  final teks = _teks(value);
  return teks == null ? null : DateTime.tryParse(teks);
}

String _labelPenggunaan(String? kode) {
  return switch (kode) {
    'sawah' => 'Sawah',
    'kebun' => 'Kebun',
    'pekarangan' => 'Pekarangan',
    'ladang' => 'Ladang',
    'tambak' => 'Tambak',
    'lainnya' => 'Lainnya',
    _ => 'Belum diisi',
  };
}

/// Format angka gaya Indonesia: 1200 jadi "1.200", 450,5 tetap "450,5".
String _formatAngka(double nilai) {
  final teks = nilai == nilai.roundToDouble()
      ? nilai.toStringAsFixed(0)
      : nilai.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');

  final bagian = teks.replaceAll('.', ',').split(',');
  final bulat = bagian.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return bagian.length > 1 ? '$bulat,${bagian[1]}' : bulat;
}

String _formatKoordinat(double nilai) {
  return nilai.toStringAsFixed(6).replaceAll('.', ',');
}
