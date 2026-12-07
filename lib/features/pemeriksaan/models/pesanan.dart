/// Status pesanan, urut sesuai alurnya di web.
enum StatusPesanan {
  diajukan('Diajukan'),
  dikonfirmasi('Dikonfirmasi'),
  dijadwalkan('Dijadwalkan'),
  sampelDiambil('Sampel diambil'),
  diproses('Diproses'),
  selesai('Selesai'),
  dibatalkan('Dibatalkan');

  const StatusPesanan(this.label);

  /// Nama status kayak di web, dipakai di linimasa.
  final String label;

  static StatusPesanan dariServer(String nilai) => switch (nilai) {
    'dikonfirmasi' => dikonfirmasi,
    'dijadwalkan' => dijadwalkan,
    'sampel_diambil' => sampelDiambil,
    'diproses' => diproses,
    'selesai' => selesai,
    'dibatalkan' => dibatalkan,
    _ => diajukan,
  };

  /// Status-status yang dilewatin pesanan normal, dari diajukan sampai selesai.
  static const alur = [
    diajukan,
    dikonfirmasi,
    dijadwalkan,
    sampelDiambil,
    diproses,
    selesai,
  ];

  /// Jumlah langkah dari diajukan sampai selesai.
  static const totalLangkah = 6;

  /// Langkah ke berapa (1 sampai 6) buat garis progres. Pesanan batal dianggap 0.
  int get langkah => this == dibatalkan ? 0 : index + 1;

  /// Masih jalan, belum selesai atau batal.
  bool get aktif => this != selesai && this != dibatalkan;
}

/// Satu catatan perubahan pesanan, dipakai buat linimasa di halaman detail.
class RiwayatPesanan {
  const RiwayatPesanan({
    required this.jenis,
    required this.dibuatPada,
    this.statusSesudah,
    this.oleh,
    this.catatan = '',
  });

  factory RiwayatPesanan.fromJson(Map<String, dynamic> json) {
    final sesudah = json['status_sesudah'] as String?;
    return RiwayatPesanan(
      jenis: json['jenis'] as String,
      dibuatPada: DateTime.parse(json['dibuat_pada'] as String).toLocal(),
      statusSesudah: sesudah == null || sesudah.isEmpty
          ? null
          : StatusPesanan.dariServer(sesudah),
      oleh: json['oleh'] as String?,
      catatan: json['catatan'] as String? ?? '',
    );
  }

  /// `status`, `jadwal_ulang`, atau `ganti_petugas`.
  final String jenis;
  final DateTime dibuatPada;
  final StatusPesanan? statusSesudah;
  final String? oleh;
  final String catatan;

  bool get gantiStatus => jenis == 'status';
}

/// Tombol yang boleh dipencet petugas berikutnya, misalnya "Tandai sampel diambil".
class LangkahBerikut {
  const LangkahBerikut({required this.ke, required this.label});

  /// Nilai status tujuan versi server, dikirim balik pas tombolnya dipencet.
  final String ke;
  final String label;
}

/// Pesanan pemeriksaan tanah dari `/api/v1/pesanan/` (pemilik) atau
/// `/api/v1/tugas/` (petugas). Field yang cuma ada di detail atau di tugas
/// dibiarin kosong kalau nggak dikirim server.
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
    this.riwayat = const [],
    this.bisaUbahUsulan = false,
    this.bisaBatal = false,
    this.bisaJadwalUlang = false,
    this.alamatLahan,
    this.latitude,
    this.longitude,
    this.pemilik,
    this.langkahBerikut,
  });

  factory Pesanan.fromJson(Map<String, dynamic> json) {
    final lahan = Map<String, dynamic>.from(json['lahan'] as Map);
    final langkah = json['langkah_berikut'] as Map?;
    return Pesanan(
      id: json['id'] as int,
      kode: json['kode'] as String,
      status: StatusPesanan.dariServer(json['status'] as String),
      statusLabel: json['status_label'] as String,
      namaLahan: lahan['nama'] as String,
      namaJenis: (json['jenis'] as Map)['nama'] as String,
      tanggalUsulan: DateTime.parse(json['tanggal_usulan'] as String),
      sesiUsulan: json['sesi_usulan'] as String,
      tanggalFinal: json['tanggal_final'] == null
          ? null
          : DateTime.parse(json['tanggal_final'] as String),
      // Server ngirim string kosong kalau sesi final belum ada.
      sesiFinal: (json['sesi_final'] as String?) == ''
          ? null
          : json['sesi_final'] as String?,
      petugas: json['petugas'] as String?,
      catatan: json['catatan'] as String? ?? '',
      riwayat: [
        for (final r in json['riwayat'] as List? ?? const [])
          RiwayatPesanan.fromJson(Map<String, dynamic>.from(r as Map)),
      ],
      bisaUbahUsulan: json['bisa_ubah_usulan'] as bool? ?? false,
      bisaBatal: json['bisa_batal'] as bool? ?? false,
      bisaJadwalUlang: json['bisa_jadwal_ulang'] as bool? ?? false,
      alamatLahan: lahan['alamat'] as String?,
      latitude: _angka(lahan['latitude']),
      longitude: _angka(lahan['longitude']),
      pemilik: json['pemilik'] as String?,
      langkahBerikut: langkah == null
          ? null
          : LangkahBerikut(
              ke: langkah['ke'] as String,
              label: langkah['label'] as String,
            ),
    );
  }

  // DRF ngirim angka desimal (koordinat) sebagai string, jadi dibaca dua-duanya.
  static double? _angka(Object? nilai) =>
      nilai == null ? null : double.tryParse(nilai.toString());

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

  // Cuma ada di detail.
  final List<RiwayatPesanan> riwayat;
  final bool bisaUbahUsulan;
  final bool bisaBatal;
  final bool bisaJadwalUlang;

  // Cuma ada di tugas petugas.
  final String? alamatLahan;
  final double? latitude;
  final double? longitude;
  final String? pemilik;
  final LangkahBerikut? langkahBerikut;

  /// Jadwal yang dipakai: jadwal final dari admin kalau udah ada, kalau belum usulan pemilik.
  DateTime get tanggal => tanggalFinal ?? tanggalUsulan;
  String get sesi => sesiFinal ?? sesiUsulan;

  /// Jadwalnya udah dipastiin admin atau masih usulan pemilik.
  bool get jadwalPasti => tanggalFinal != null;

  /// Kapan pesanan masuk ke [status] terakhir kali, dari riwayat.
  DateTime? waktuStatus(StatusPesanan status) {
    for (final r in riwayat.reversed) {
      if (r.gantiStatus && r.statusSesudah == status) return r.dibuatPada;
    }
    return null;
  }

  /// Catatan pembatalan, buat ditampilin di pesanan yang batal.
  RiwayatPesanan? get riwayatBatal {
    for (final r in riwayat.reversed) {
      if (r.statusSesudah == StatusPesanan.dibatalkan) return r;
    }
    return null;
  }
}

/// Lahan di langkah pertama form pesan. Yang belum bisa dipesan tetap muncul,
/// tapi nggak bisa dipilih dan ada [alasan]-nya.
class LahanPilihan {
  const LahanPilihan({
    required this.id,
    required this.nama,
    this.alamat,
    this.luasM2,
    this.bisaDipesan = true,
    this.alasan,
  });

  factory LahanPilihan.fromJson(Map<String, dynamic> json) => LahanPilihan(
    // Id lahan di web bentuknya UUID.
    id: json['id'].toString(),
    nama: json['nama'] as String,
    alamat: json['alamat'] as String?,
    luasM2: Pesanan._angka(json['luas_m2']),
    bisaDipesan: json['bisa_dipesan'] as bool? ?? false,
    alasan: json['alasan'] as String?,
  );

  final String id;
  final String nama;
  final String? alamat;
  final double? luasM2;
  final bool bisaDipesan;
  final String? alasan;
}

/// Layanan pemeriksaan yang bisa dipilih: Dasar, Unsur Hara, Kontaminan.
class JenisPemeriksaan {
  const JenisPemeriksaan({
    required this.id,
    required this.nama,
    this.deskripsi = '',
  });

  factory JenisPemeriksaan.fromJson(Map<String, dynamic> json) =>
      JenisPemeriksaan(
        id: json['id'] as int,
        nama: json['nama'] as String,
        deskripsi: json['deskripsi'] as String? ?? '',
      );

  final int id;
  final String nama;
  final String deskripsi;
}

/// Nilai sesi dari server ("pagi") jadi tulisan yang tampil ("Pagi").
String labelSesi(String sesi) =>
    sesi.isEmpty ? sesi : '${sesi[0].toUpperCase()}${sesi.substring(1)}';

/// Huruf depan dua kata pertama, buat avatar bulat. "Bima Pratama" jadi "BP".
String inisialNama(String nama) => nama
    .trim()
    .split(RegExp(r'\s+'))
    .where((k) => k.isNotEmpty)
    .take(2)
    .map((k) => k[0].toUpperCase())
    .join();
