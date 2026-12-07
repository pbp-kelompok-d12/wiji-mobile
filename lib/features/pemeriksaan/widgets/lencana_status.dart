import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/features/pemeriksaan/models/pesanan.dart';

/// Pil kecil berisi status pesanan. Warnanya sama kayak chip status di web:
/// pasir buat diajukan, biru buat yang udah dijadwalin, hijau buat selesai.
class LencanaStatus extends StatelessWidget {
  const LencanaStatus({super.key, required this.status, required this.label});

  final StatusPesanan status;
  final String label;

  static (Color, Color) warna(StatusPesanan status) => switch (status) {
    StatusPesanan.diajukan => (WijiColors.sand, WijiColors.clayDeep),
    StatusPesanan.dikonfirmasi => (WijiColors.paperDeep, WijiColors.bark),
    StatusPesanan.dijadwalkan ||
    StatusPesanan.sampelDiambil => (WijiColors.sky, WijiColors.skyDeep),
    StatusPesanan.diproses => (WijiColors.sun, WijiColors.sunDeep),
    StatusPesanan.selesai => (WijiColors.leaf, WijiColors.mossDeep),
    StatusPesanan.dibatalkan => (WijiColors.brickBg, WijiColors.brickDeep),
  };

  @override
  Widget build(BuildContext context) {
    final (latar, teks) = warna(status);
    return DecoratedBox(
      decoration: ShapeDecoration(color: latar, shape: const StadiumBorder()),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        child: Text(
          label,
          semanticsLabel: 'Status $label',
          style: TextStyle(
            color: teks,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
