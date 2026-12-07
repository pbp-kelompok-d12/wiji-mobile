import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/home/menu.dart';
import 'package:wiji_mobile/features/home/widgets/module_scaffold.dart';

/// Rencana tanam Modul E (Piedra), bagian kedua tab Tanaman.
// Masih isi sementara dari kerangka. Ganti `body` sama daftar rencana tanam (issue 12),
// tapi `ModuleScaffold`-nya biarin biar judul halamannya seragam.
class DaftarRencanaScreen extends StatelessWidget {
  const DaftarRencanaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ModuleScaffold(
      menu: WijiMenu.rencana,
      body: EmptyView(
        icon: WijiMenu.rencana.icon,
        title: 'Rencana tanam lagi dibikin',
        message: 'Nanti di sini muncul rencana tanam kamu, lengkap sama progres tiap tanamannya.',
      ),
    );
  }
}
