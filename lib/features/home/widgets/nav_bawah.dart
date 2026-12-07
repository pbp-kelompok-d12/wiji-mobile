import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/features/home/tab_utama.dart';

/// Bar navigasi bawah: pil hijau gelap yang ngambang, tab aktif diwarnain hijau muda.
class NavBawah extends StatelessWidget {
  const NavBawah({
    super.key,
    required this.tabs,
    required this.aktif,
    required this.onPilih,
  });

  final List<TabUtama> tabs;
  final TabUtama aktif;
  final ValueChanged<TabUtama> onPilih;

  @override
  Widget build(BuildContext context) {
    // Lima tab dibikin lebih sempit biar muat di HP kecil.
    final lebarItem = tabs.length >= 5 ? 64.0 : 74.0;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        // Tinggi barnya tetap, jadi teks yang diperbesar dibatesin dikit biar nggak kepotong.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 7),
            decoration: const ShapeDecoration(
              color: WijiColors.forest,
              shape: StadiumBorder(),
              shadows: [
                BoxShadow(
                  color: Color(0x33142019),
                  blurRadius: 32,
                  offset: Offset(0, 16),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: tabs.length >= 5
                  ? MainAxisAlignment.spaceBetween
                  : MainAxisAlignment.spaceAround,
              children: [
                for (final tab in tabs)
                  Flexible(
                    child: SizedBox(
                      width: lebarItem,
                      child: _ItemNav(
                        tab: tab,
                        aktif: tab == aktif,
                        onTap: () => onPilih(tab),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemNav extends StatelessWidget {
  const _ItemNav({required this.tab, required this.aktif, required this.onTap});

  final TabUtama tab;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final warna = aktif ? WijiColors.forest : WijiColors.fog;
    return Semantics(
      button: true,
      selected: aktif,
      inMutuallyExclusiveGroup: true,
      excludeSemantics: true,
      label: tab.label,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 50,
          decoration: ShapeDecoration(
            color: aktif ? WijiColors.leaf : Colors.transparent,
            shape: const StadiumBorder(),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(tab.icon, size: 20, color: warna),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  tab.label,
                  maxLines: 1,
                  style: TextStyle(
                    color: warna,
                    fontSize: 11,
                    fontWeight: aktif ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
