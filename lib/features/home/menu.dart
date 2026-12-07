import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/features/hasil/screens/daftar_hasil_screen.dart';
import 'package:wiji_mobile/features/katalog/screens/katalog_screen.dart';
import 'package:wiji_mobile/features/lahan/screens/daftar_lahan_screen.dart';
import 'package:wiji_mobile/features/pemeriksaan/screens/daftar_pesanan_screen.dart';
import 'package:wiji_mobile/features/rekomendasi/screens/daftar_rencana_screen.dart';
import 'package:wiji_mobile/features/rekomendasi/screens/rekomendasi_screen.dart';

/// Halaman utama tiap modul. Bar navigasi bawah, tab Tanaman, sama judul di
/// `ModuleScaffold` baca dari sini, jadi kalau nambah atau ganti modul cukup di sini.
enum WijiMenu {
  lahan(label: 'Lahan', aksen: 'kamu.', icon: Icons.place_outlined),
  pemeriksaan(label: 'Pesanan', aksen: 'kamu.', icon: Icons.science_outlined),
  hasil(label: 'Hasil', aksen: 'tanah.', icon: Icons.description_outlined),
  rekomendasi(
    label: 'Rekomendasi',
    aksen: 'tanaman.',
    icon: Icons.eco_outlined,
  ),
  rencana(label: 'Rencana', aksen: 'tanam.', icon: Icons.event_note_outlined),
  katalog(
    label: 'Katalog',
    aksen: 'tanaman.',
    icon: Icons.local_florist_outlined,
  );

  const WijiMenu({
    required this.label,
    required this.aksen,
    required this.icon,
  });

  /// Nama modul. Jadi judul halaman, diikutin [aksen] yang ditulis miring
  /// ("Lahan _kamu._", "Hasil _tanah._").
  final String label;
  final String aksen;
  final IconData icon;

  /// Halaman utama tiap modul.
  Widget buildPage() => switch (this) {
    WijiMenu.lahan => const DaftarLahanScreen(),
    WijiMenu.pemeriksaan => const DaftarPesananScreen(),
    WijiMenu.hasil => const DaftarHasilScreen(),
    WijiMenu.rekomendasi => const RekomendasiScreen(),
    WijiMenu.rencana => const DaftarRencanaScreen(),
    WijiMenu.katalog => const KatalogScreen(),
  };
}
