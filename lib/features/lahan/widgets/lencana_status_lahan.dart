import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/features/lahan/models/lahan.dart';

class LencanaStatusLahan extends StatelessWidget {
  const LencanaStatusLahan({super.key, required this.status});

  final StatusLahan status;

  Color get _warna => switch (status) {
    StatusLahan.dipesan => WijiColors.skyDeep,
    StatusLahan.siapDipesan => WijiColors.moss,
    StatusLahan.perluTitik => WijiColors.clay,
    StatusLahan.draf => WijiColors.sunDeep,
  };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: status.label,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: _warna, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              status.label,
              maxLines: 1,
              style: TextStyle(
                color: _warna,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
