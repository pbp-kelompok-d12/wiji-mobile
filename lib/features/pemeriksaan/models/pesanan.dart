/// Status pesanan, urut sesuai alurnya di web.
enum StatusPesanan {
  diajukan,
  dikonfirmasi,
  dijadwalkan,
  sampelDiambil,
  diproses,
  selesai,
  dibatalkan;

  static StatusPesanan dariServer(String nilai) => switch (nilai) {
    'dikonfirmasi' => dikonfirmasi,
    'dijadwalkan' => dijadwalkan,
    'sampel_diambil' => sampelDiambil,
    'diproses' => diproses,
    'selesai' => selesai,
    'dibatalkan' => dibatalkan,
    _ => diajukan,
  };

  /// Jumlah langkah dari diajukan sampai selesai.
  static const totalLangkah = 6;

  /// Langkah ke berapa (1 sampai 6) buat garis progres. Pesanan batal dianggap 0.
  int get langkah => this == dibatalkan ? 0 : index + 1;

  /// Masih jalan, belum selesai atau batal.
  bool get aktif => this != selesai && this != dibatalkan;
}

/// Pesanan pemeriksaan tanah dari `/api/v1/pesanan/`.
class Pesanan {
  const Pesanan({
    required this.id,
    required this.kode,
    required this.status,
    required this.statusLabel,
    required this.namaLahan,
    required this.namaJenis,
    required this.tanggalUsulan,
    required this.sesiUsulan,
    this.tanggalFinal,
    this.sesiFinal,
    this.petugas,
    this.catatan = '',
  });

  factory Pesanan.fromJson(Map<String, dynamic> json) => Pesanan(
    id: json['id'] as int,
    kode: json['kode'] as String,
    status: StatusPesanan.dariServer(json['status'] as String),
    statusLabel: json['status_label'] as String,
    namaLahan: (json['lahan'] as Map)['nama'] as String,
    namaJenis: (json['jenis'] as Map)['nama'] as String,
    tanggalUsulan: DateTime.parse(json['tanggal_usulan'] as String),
    sesiUsulan: json['sesi_usulan'] as String,
    tanggalFinal: json['tanggal_final'] == null
        ? null
        : DateTime.parse(json['tanggal_final'] as String),
    sesiFinal: json['sesi_final'] as String?,
    petugas: json['petugas'] as String?,
    catatan: json['catatan'] as String? ?? '',
  );

  final int id;

  /// Kode yang tampil ke pengguna, misalnya "WJ-0012".
  final String kode;
  final StatusPesanan status;
  final String statusLabel;
  final String namaLahan;
  final String namaJenis;
  final DateTime tanggalUsulan;
  final String sesiUsulan;
  final DateTime? tanggalFinal;
  final String? sesiFinal;
  final String? petugas;
  final String catatan;

  /// Jadwal yang dipakai: jadwal final dari admin kalau udah ada, kalau belum usulan pemilik.
  DateTime get tanggal => tanggalFinal ?? tanggalUsulan;
  String get sesi => sesiFinal ?? sesiUsulan;
}
