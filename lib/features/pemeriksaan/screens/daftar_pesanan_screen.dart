import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/home/menu.dart';
import 'package:wiji_mobile/features/home/widgets/module_scaffold.dart';

/// Halaman utama Modul B (Osman). Pemilik liat pesanannya, petugas liat tugasnya.
// Masih isi sementara dari kerangka. Ganti `body` sama daftar pesanan (issue 09).
class DaftarPesananScreen extends StatelessWidget {
  const DaftarPesananScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final petugas = context.watch<Sesi>().akun?.isPetugas ?? false;
    return ModuleScaffold(
      menu: WijiMenu.pemeriksaan,
      judul: petugas ? 'Tugas' : null,
      body: EmptyView(
        icon: WijiMenu.pemeriksaan.icon,
        title: petugas
            ? 'Daftar tugas lagi dibikin'
            : 'Daftar pesanan lagi dibikin',
        message: petugas
            ? 'Nanti di sini muncul pemeriksaan yang ditugasin ke kamu, urut dari jadwal terdekat.'
            : 'Nanti di sini muncul pesanan pemeriksaan tanah kamu beserta statusnya.',
      ),
    );
  }
}
