/// Peran akun, sama kayak di web. Admin itu akun staf.
enum Peran {
  pemilik,
  petugas,
  admin;

  static Peran dariServer(String? nilai) => switch (nilai) {
    'petugas' => Peran.petugas,
    'admin' => Peran.admin,
    _ => Peran.pemilik,
  };
}

/// Akun yang lagi login, dari `/api/v1/auth/me/`.
class Akun {
  const Akun({
    required this.id,
    required this.username,
    required this.nama,
    required this.email,
    required this.peran,
    required this.peranLabel,
    required this.inisial,
  });

  factory Akun.fromJson(Map<String, dynamic> json) => Akun(
    id: json['id'] as int,
    username: json['username'] as String,
    nama: json['nama'] as String? ?? json['username'] as String,
    email: json['email'] as String? ?? '',
    peran: Peran.dariServer(json['peran'] as String?),
    peranLabel: json['peran_label'] as String? ?? '',
    inisial: json['inisial'] as String? ?? '?',
  );

  final int id;
  final String username;

  /// Nama lengkap, atau username kalau namanya kosong.
  final String nama;
  final String email;
  final Peran peran;

  /// Nama peran buat ditampilin, misalnya "Pemilik Lahan".
  final String peranLabel;
  final String inisial;

  bool get isPemilik => peran == Peran.pemilik;
  bool get isPetugas => peran == Peran.petugas;
  bool get isAdmin => peran == Peran.admin;

  /// Kata pertama dari nama, buat nyapa di beranda.
  String get namaDepan => nama.split(' ').first;
}
