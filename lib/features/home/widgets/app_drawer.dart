import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/features/auth/models/akun.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/home/menu.dart';

/// Drawer yang dipakai di beranda dan halaman utama tiap modul.
/// Menunya disaring sesuai peran akun yang lagi login.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, this.current});

  /// Menu yang lagi dibuka. Kosong artinya lagi di beranda.
  final WijiMenu? current;

  void _pilih(BuildContext context, WijiMenu? tujuan) {
    Scaffold.of(context).closeDrawer();
    bukaMenu(context, dari: current, ke: tujuan);
  }

  Future<void> _keluar(BuildContext context) async {
    final sesi = context.read<Sesi>();
    Scaffold.of(context).closeDrawer();
    // Balik ke halaman paling bawah dulu, nanti isinya otomatis jadi halaman masuk.
    Navigator.of(context).popUntil((route) => route.isFirst);
    await sesi.keluar();
  }

  Widget _item(
    BuildContext context, {
    required WijiMenu? tujuan,
    required String label,
    required IconData icon,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      selected: current == tujuan,
      onTap: () => _pilih(context, tujuan),
    );
  }

  @override
  Widget build(BuildContext context) {
    final akun = context.watch<Sesi>().akun;
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _DrawerHeader(akun: akun),
            const SizedBox(height: WijiSpacing.sm),
            _item(
              context,
              tujuan: null,
              label: 'Beranda',
              icon: Icons.home_outlined,
            ),
            for (final menu in WijiMenu.untuk(akun?.peran))
              _item(context, tujuan: menu, label: menu.label, icon: menu.icon),
            const Divider(height: WijiSpacing.lg),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Keluar'),
              onTap: () => _keluar(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({required this.akun});

  final Akun? akun;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // Tingginya ikut isi, biar nggak kepotong pas ukuran teks HP diperbesar.
    return ColoredBox(
      color: WijiColors.forest,
      child: Padding(
        padding: const EdgeInsets.all(WijiSpacing.lg),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: WijiColors.mint,
              foregroundColor: WijiColors.forest,
              child: Text(
                akun?.inisial ?? '?',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: WijiSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      akun?.nama ?? 'Wiji',
                      style: textTheme.titleMedium?.copyWith(
                        color: WijiColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (akun != null)
                    Text(
                      akun!.peranLabel,
                      style: textTheme.bodyMedium?.copyWith(
                        color: WijiColors.mint,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
