import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/features/auth/models/akun.dart';
import 'package:wiji_mobile/features/auth/screens/akun_screen.dart';
import 'package:wiji_mobile/features/home/menu.dart';
import 'package:wiji_mobile/features/home/screens/home_screen.dart';
import 'package:wiji_mobile/features/home/screens/tanaman_tab.dart';

/// Tombol di bar navigasi bawah. Isinya beda tiap peran, sesuai tabel
/// "Peran di Aplikasi HP" di WORK-PLAN.
enum TabUtama {
  beranda('Beranda', Icons.home_outlined),
  lahan('Lahan', Icons.place_outlined),
  pesanan('Pesanan', Icons.science_outlined),
  tugas('Tugas', Icons.assignment_outlined),
  hasil('Hasil', Icons.description_outlined),
  tanaman('Tanaman', Icons.eco_outlined),
  katalog('Katalog', Icons.local_florist_outlined),
  akun('Akun', Icons.person_outline);

  const TabUtama(this.label, this.icon);

  final String label;
  final IconData icon;

  /// Tab paling kiri jadi halaman pertama habis masuk.
  /// Urusan admin selain katalog tetap di web.
  static List<TabUtama> untuk(Peran? peran) => switch (peran) {
    Peran.petugas => const [tugas, hasil, katalog, akun],
    Peran.admin => const [katalog, akun],
    _ => const [beranda, lahan, pesanan, hasil, tanaman],
  };

  Widget buildPage() => switch (this) {
    TabUtama.beranda => const HomeScreen(),
    TabUtama.lahan => WijiMenu.lahan.buildPage(),
    // Petugas sama pemilik buka halaman Modul B yang sama, isinya dibedain di sana.
    TabUtama.pesanan || TabUtama.tugas => WijiMenu.pemeriksaan.buildPage(),
    TabUtama.hasil => WijiMenu.hasil.buildPage(),
    TabUtama.tanaman => const TanamanTab(),
    TabUtama.katalog => WijiMenu.katalog.buildPage(),
    TabUtama.akun => const AkunScreen(),
  };
}
