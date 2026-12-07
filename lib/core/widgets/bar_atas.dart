import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/widgets/judul_halaman.dart';

/// Bar atas halaman detail: tombol kembali bulat putih, label kecil, dan aksi
/// opsional di kanan. Dipakai halaman yang di-push di atas bar navigasi.
class BarAtas extends StatelessWidget {
  const BarAtas({super.key, this.label, this.kanan});

  final String? label;
  final Widget? kanan;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Row(
        children: [
          const TombolKembali(),
          const SizedBox(width: 12),
          Expanded(
            child: label == null
                ? const SizedBox.shrink()
                : LabelKecil(label!, warna: WijiColors.inkSoft),
          ),
          ?kanan,
        ],
      ),
    );
  }
}

class TombolKembali extends StatelessWidget {
  const TombolKembali({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      onPressed: () => Navigator.maybePop(context),
      tooltip: 'Kembali',
      style: IconButton.styleFrom(
        backgroundColor: WijiColors.white,
        foregroundColor: WijiColors.ink,
        fixedSize: const Size(44, 44),
      ),
      icon: const Icon(Icons.arrow_back, size: 20),
    );
  }
}
