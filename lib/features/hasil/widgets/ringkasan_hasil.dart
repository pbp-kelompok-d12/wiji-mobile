import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/features/hasil/models/detail_hasil.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/utils/tanggal.dart';

String formatAngkaHasil(double nilai) {
  return nilai.toString().replaceAll('.', ',');
}

class RingkasanHasil extends StatelessWidget {
  const RingkasanHasil({super.key, required this.detail});

  final DetailHasil detail;

  @override
  Widget build(BuildContext context) {
    final hasil = detail.hasil;
    final ph = hasil.ph;
    final tanggalLabel = tanggalBulan(hasil.tanggalPemeriksaan);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: WijiColors.forest,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PH TANAH',
                    style: TextStyle(
                      color: WijiColors.mint,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${hasil.asalLabel} · ${hasil.statusHasilLabel} · $tanggalLabel',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: WijiColors.fog,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (ph == null)
                Text(
                  'Belum diisi',
                  style: WijiFont.display(24, warna: WijiColors.white),
                )
              else ...[
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      ph == ph.truncateToDouble()
                          ? ph.toStringAsFixed(0)
                          : formatAngkaHasil(ph),
                      style: WijiFont.display(
                        48,
                        warna: WijiColors.white,
                        tinggi: 1,
                      ),
                    ),
                    Text(
                      ph < 7 ? 'asam' : (ph > 7 ? 'basa' : 'netral'),
                      style: WijiFont.miring(warna: WijiColors.mint)
                          .copyWith(fontSize: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _SkalaPh(nilai: ph),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            // Kartu turun baris kalau layar sempit atau teks diperbesar.
            final satuKolom =
                constraints.maxWidth < 300 ||
                MediaQuery.textScalerOf(context).scale(14) > 20;
            final lebar = satuKolom
                ? constraints.maxWidth
                : (constraints.maxWidth - 20) / 3;

            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _InfoHasil(
                  lebar: lebar,
                  label: 'Tekstur',
                  nilai: detail.tekstur.trim().isEmpty
                      ? 'Belum diisi'
                      : detail.tekstur,
                ),
                _InfoHasil(
                  lebar: lebar,
                  label: 'Lembap',
                  nilai: detail.kelembapan == null
                      ? 'Belum diisi'
                      : '${formatAngkaHasil(detail.kelembapan!)}%',
                ),
                _InfoHasil(
                  lebar: lebar,
                  label: 'Organik',
                  nilai: detail.bahanOrganik == null
                      ? 'Belum diisi'
                      : '${formatAngkaHasil(detail.bahanOrganik!)}%',
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: WijiColors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Unsur hara',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              if (detail.unsurHara.isEmpty)
                const Text(
                  'Belum ada pengukuran unsur hara.',
                  style: TextStyle(color: WijiColors.inkSoft),
                ),
              for (var i = 0; i < detail.unsurHara.length; i++) ...[
                if (i > 0) const Divider(height: 25, color: WijiColors.line),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        detail.unsurHara[i].nama,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        '${formatAngkaHasil(detail.unsurHara[i].nilai)} '
                        '${detail.unsurHara[i].satuan}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: WijiColors.inkSoft),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (detail.catatan.trim().isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text('Catatan', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(detail.catatan),
        ],
      ],
    );
  }
}

class _SkalaPh extends StatelessWidget {
  const _SkalaPh({required this.nilai});

  final double nilai;

  @override
  Widget build(BuildContext context) {
    final posisi = (nilai / 7 - 1).clamp(-1.0, 1.0).toDouble();
    const gayaLabel = TextStyle(color: WijiColors.fog, fontSize: 10);

    return Column(
      children: [
        Semantics(
          label: 'pH ${formatAngkaHasil(nilai)} pada skala 0 sampai 14',
          child: SizedBox(
            height: 16,
            child: Stack(
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 7,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 35,
                          child: ColoredBox(
                            color: Color.lerp(
                              WijiColors.clay,
                              WijiColors.sand,
                              0.45,
                            )!,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          flex: 30,
                          child: ColoredBox(
                            color: Color.lerp(
                              WijiColors.moss,
                              WijiColors.mint,
                              0.5,
                            )!,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          flex: 35,
                          child: ColoredBox(
                            color: Color.lerp(
                              WijiColors.skyDeep,
                              WijiColors.sky,
                              0.55,
                            )!,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment(posisi, 0),
                  child: Container(
                    width: 15,
                    height: 15,
                    decoration: BoxDecoration(
                      color: WijiColors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: WijiColors.forest, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 3),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Asam', style: gayaLabel),
            Text('Netral', style: gayaLabel),
            Text('Basa', style: gayaLabel),
          ],
        ),
      ],
    );
  }
}

class _InfoHasil extends StatelessWidget {
  const _InfoHasil({
    required this.lebar,
    required this.label,
    required this.nilai,
  });

  final double lebar;
  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: lebar,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: WijiColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: WijiColors.inkSoft, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            nilai,
            style: const TextStyle(
              color: WijiColors.ink,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
