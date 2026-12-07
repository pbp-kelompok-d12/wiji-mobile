import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/features/auth/screens/masuk_screen.dart';
import 'package:wiji_mobile/features/auth/screens/pembuka_screen.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/home/screens/shell_utama.dart';

/// Halaman paling bawah aplikasi. Isinya ikut status login:
/// layar pembuka, halaman masuk, atau halaman tab dengan bar navigasi bawah.
class GerbangSesi extends StatelessWidget {
  const GerbangSesi({super.key});

  @override
  Widget build(BuildContext context) {
    final sesi = context.watch<Sesi>();
    return switch (sesi.status) {
      StatusSesi.ngecek => const PembukaScreen(),
      StatusSesi.gagal => PembukaScreen(
        pesanGagal: sesi.pesanGagal,
        onRetry: sesi.pulihkan,
      ),
      StatusSesi.belumMasuk => const MasukScreen(),
      StatusSesi.sudahMasuk => const ShellUtama(),
    };
  }
}
