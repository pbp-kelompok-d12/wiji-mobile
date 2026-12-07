import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';

/// Pilihan bentuk pil yang nyambung jadi satu baris, misalnya
/// Rekomendasi / Rencana / Katalog di tab Tanaman atau Berjalan / Riwayat di pesanan.
class PilihanSegmen<T> extends StatelessWidget {
  const PilihanSegmen({
    super.key,
    required this.pilihan,
    required this.terpilih,
    required this.onPilih,
    this.padding = const EdgeInsets.fromLTRB(
      WijiSpacing.lg,
      20,
      WijiSpacing.lg,
      0,
    ),
  });

  /// Nilai dan tulisan tiap pilihan.
  final List<(T, String)> pilihan;
  final T terpilih;
  final ValueChanged<T> onPilih;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: DecoratedBox(
        decoration: const ShapeDecoration(
          color: WijiColors.paperDeep,
          shape: StadiumBorder(),
        ),
        child: Padding(
          padding: const EdgeInsets.all(WijiSpacing.xs),
          child: Row(
            children: [
              for (final (nilai, teks) in pilihan)
                Expanded(
                  child: _Segmen(
                    teks: teks,
                    aktif: nilai == terpilih,
                    onTap: () => onPilih(nilai),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Segmen extends StatelessWidget {
  const _Segmen({required this.teks, required this.aktif, required this.onTap});

  final String teks;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: aktif,
      inMutuallyExclusiveGroup: true,
      excludeSemantics: true,
      label: teks,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: ShapeDecoration(
          color: aktif ? WijiColors.white : Colors.transparent,
          shape: const StadiumBorder(),
          shadows: aktif
              ? const [
                  BoxShadow(
                    color: Color(0x14142019),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: WijiSpacing.sm),
              child: Center(
                // Kalau teks HP diperbesar, tulisannya mengecil sendiri biar nggak kepotong.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    teks,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: aktif ? FontWeight.w700 : FontWeight.w600,
                      color: aktif ? WijiColors.forest : WijiColors.inkSoft,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
