import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';

/// Judul besar di atas halaman utama tiap tab, misalnya "Lahan _kamu._".
/// [aksen] ditulis pakai Fraunces miring, sama kayak judul di desain.
class JudulHalaman extends StatelessWidget {
  const JudulHalaman({
    super.key,
    required this.judul,
    this.aksen,
    this.label,
    this.kanan,
  });

  final String judul;
  final String? aksen;

  /// Tulisan kecil huruf kapital di atas judul, misalnya "Minggu ini · 2 tugas".
  final String? label;

  /// Tombol bulat atau avatar di kanan judul.
  final Widget? kanan;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(WijiSpacing.lg, 28, WijiSpacing.lg, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label != null) ...[
                  LabelKecil(label!),
                  const SizedBox(height: WijiSpacing.sm),
                ],
                Semantics(
                  header: true,
                  child: Text.rich(
                    TextSpan(
                      text: aksen == null ? judul : '$judul ',
                      children: [
                        if (aksen != null)
                          TextSpan(text: aksen, style: WijiFont.miring()),
                      ],
                    ),
                    style: WijiFont.display(
                      32,
                      warna: WijiColors.ink,
                      tinggi: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (kanan != null) ...[const SizedBox(width: WijiSpacing.md), kanan!],
        ],
      ),
    );
  }
}

/// Tulisan kecil huruf kapital renggang, buat label di atas judul atau kartu.
class LabelKecil extends StatelessWidget {
  const LabelKecil(this.teks, {super.key, this.warna = WijiColors.moss});

  final String teks;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Text(
      teks.toUpperCase(),
      style: TextStyle(
        color: warna,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.3,
      ),
    );
  }
}
