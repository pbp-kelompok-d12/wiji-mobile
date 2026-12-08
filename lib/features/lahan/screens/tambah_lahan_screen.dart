import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/widgets/bar_atas.dart';

class TambahLahanScreen extends StatelessWidget {
  const TambahLahanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WijiColors.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BarAtas(label: 'TAMBAH LAHAN'),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(WijiSpacing.lg),
                  child: Text(
                    'Tambah Lahan',
                    style: WijiFont.display(28),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
