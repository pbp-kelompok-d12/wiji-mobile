import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/utils/tanggal.dart';
import 'package:wiji_mobile/features/pemeriksaan/models/pesanan.dart';

/// Satu baris pesanan yang udah selesai atau batal, buat bagian Riwayat.
class BarisRiwayat extends StatelessWidget {
  const BarisRiwayat({
    super.key,
    required this.pesanan,
    required this.onTap,
    this.garisBawah = true,
  });

  final Pesanan pesanan;
  final VoidCallback onTap;
  final bool garisBawah;

  @override
  Widget build(BuildContext context) {
    final p = pesanan;
    final batal = p.status == StatusPesanan.dibatalkan;
    final keterangan = [
      p.kode,
      p.namaJenis,
      batal ? 'Dibatalkan' : tanggalBulan(p.tanggal),
    ].join(' · ');

    return Semantics(
      button: true,
      label: '${p.namaLahan}, ${p.statusLabel}, $keterangan',
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: garisBawah
                ? const BoxDecoration(
                    border: Border(bottom: BorderSide(color: WijiColors.line)),
                  )
                : null,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: batal ? WijiColors.brickBg : WijiColors.leaf,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                  ),
                  child: Icon(
                    batal ? Icons.close : Icons.check,
                    size: 22,
                    color: batal ? WijiColors.brick : WijiColors.mossDeep,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.namaLahan,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        keterangan,
                        style: const TextStyle(
                          color: WijiColors.inkSoft,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: WijiColors.sage),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bungkus isi biar tetap bisa ditarik buat muat ulang walau isinya pendek
/// (misalnya tampilan kosong atau error).
class GulirPenuh extends StatelessWidget {
  const GulirPenuh({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: child),
        ),
      ),
    );
  }
}
