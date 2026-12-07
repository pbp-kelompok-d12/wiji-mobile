import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/home/tab_utama.dart';
import 'package:wiji_mobile/features/home/widgets/nav_bawah.dart';

/// Kerangka aplikasi habis masuk: halaman tab yang lagi dipilih plus bar navigasi bawah.
///
/// Halaman tiap tab baru dibikin pas pertama dibuka, terus disimpen, jadi
/// isian dan posisi scroll nggak ilang pas pindah tab. Halaman detail atau
/// form di-push biasa, jadi nutupin bar navigasinya.
class ShellUtama extends StatefulWidget {
  const ShellUtama({super.key});

  /// Pindah tab dari halaman mana pun di dalam shell, misalnya tombol
  /// "Pesan periksa" di beranda.
  static void pindahKe(BuildContext context, TabUtama tab) =>
      context.findAncestorStateOfType<_ShellUtamaState>()?.pilih(tab);

  @override
  State<ShellUtama> createState() => _ShellUtamaState();
}

class _ShellUtamaState extends State<ShellUtama> {
  TabUtama? _dipilih;
  final _pernahDibuka = <TabUtama>{};

  void pilih(TabUtama tab) => setState(() => _dipilih = tab);

  @override
  Widget build(BuildContext context) {
    final tabs = TabUtama.untuk(context.watch<Sesi>().akun?.peran);
    final aktif = tabs.contains(_dipilih) ? _dipilih! : tabs.first;
    _pernahDibuka.add(aktif);

    return PopScope(
      // Tombol back HP di tab lain balik ke tab pertama dulu, baru keluar aplikasi.
      canPop: aktif == tabs.first,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) pilih(tabs.first);
      },
      child: Scaffold(
        body: IndexedStack(
          index: tabs.indexOf(aktif),
          children: [
            for (final tab in tabs)
              TickerMode(
                enabled: tab == aktif,
                child: ExcludeFocus(
                  excluding: tab != aktif,
                  child: _pernahDibuka.contains(tab)
                      ? KeyedSubtree(key: ValueKey(tab), child: tab.buildPage())
                      : const SizedBox.shrink(),
                ),
              ),
          ],
        ),
        bottomNavigationBar: NavBawah(tabs: tabs, aktif: aktif, onPilih: pilih),
      ),
    );
  }
}
