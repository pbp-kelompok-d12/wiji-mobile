import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';

/// Garis progres putus-putus, satu potong per langkah. Misalnya status pesanan
/// "Dijadwalkan" = 3 dari 6 potong yang nyala.
class GarisProgres extends StatelessWidget {
  const GarisProgres({
    super.key,
    required this.langkah,
    required this.total,
    this.warnaNyala = WijiColors.moss,
    this.warnaSisa = WijiColors.line,
  });

  final int langkah;
  final int total;
  final Color warnaNyala;
  final Color warnaSisa;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Langkah $langkah dari $total',
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Container(
                height: 6,
                decoration: ShapeDecoration(
                  color: i < langkah ? warnaNyala : warnaSisa,
                  shape: const StadiumBorder(),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
