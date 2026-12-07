import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/auth/widgets/gerbang_sesi.dart';

void main() {
  runApp(const WijiApp());
}

class WijiApp extends StatelessWidget {
  const WijiApp({super.key, this.sesi});

  /// Diisi dari test biar bisa pakai server palsu. Di aplikasi asli dibiarin kosong.
  final Sesi? sesi;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<Sesi>(
      // Langsung ngecek login yang kesimpen begitu aplikasi kebuka.
      create: (_) => (sesi ?? Sesi())..pulihkan(),
      child: MaterialApp(
        title: 'Wiji',
        debugShowCheckedModeBanner: false,
        theme: WijiTheme.light,
        home: const GerbangSesi(),
      ),
    );
  }
}
