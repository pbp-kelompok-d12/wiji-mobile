import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/home/menu.dart';
import 'package:wiji_mobile/features/home/widgets/module_scaffold.dart';

/// Rekomendasi tanaman Modul E (Piedra), bagian pertama tab Tanaman.
// Masih isi sementara dari kerangka. Ganti `body` sama pilihan lahan plus tanaman yang cocok,
// tapi `ModuleScaffold`-nya biarin biar judul halamannya seragam.
class RekomendasiScreen extends StatelessWidget {
  const RekomendasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ModuleScaffold(
      menu: WijiMenu.rekomendasi,
      body: EmptyView(
        icon: WijiMenu.rekomendasi.icon,
        title: 'Rekomendasi lagi dibikin',
        message: 'Nanti di sini kamu pilih lahan, terus muncul tanaman yang cocok sama kondisi tanahnya.',
      ),
    );
  }
}
