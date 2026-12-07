import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/features/hasil/models/detail_hasil.dart';

String formatAngkaHasil(double nilai) {
  return nilai.toString().replaceAll('.', ',');
}

class RingkasanHasil extends StatelessWidget {
  const RingkasanHasil({super.key, required this.detail});

  final DetailHasil detail;

  @override
  Widget build(BuildContext context) {
    final hasil = detail.hasil;
    final tanggal = hasil.tanggalPemeriksaan;
    final tanggalLabel =
        '${tanggal.day}/${tanggal.month}/${tanggal.year}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: WijiColors.forest,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PH TANAH',
                style: TextStyle(
                  color: WijiColors.mint,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${hasil.asalLabel} · '
                '${hasil.statusHasilLabel} · $tanggalLabel',
                style: const TextStyle(
                  color: WijiColors.fog,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                hasil.ph == null
                    ? 'Belum diisi'
                    : formatAngkaHasil(hasil.ph!),
                style: TextStyle(
                  color: WijiColors.white,
                  fontSize: hasil.ph == null ? 24 : 48,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (hasil.ph != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  label: 'pH ${formatAngkaHasil(hasil.ph!)} dari skala 0–14',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (hasil.ph! / 14).clamp(0.0, 1.0).toDouble(),
                      minHeight: 7,
                      color: WijiColors.mint,
                      backgroundColor: WijiColors.forestSoft,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('0', style: TextStyle(color: WijiColors.fog)),
                    Text('7', style: TextStyle(color: WijiColors.fog)),
                    Text('14', style: TextStyle(color: WijiColors.fog)),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            // Kartu turun baris kalau layar sempit atau teks diperbesar.
            final satuKolom = constraints.maxWidth < 300 ||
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
                if (i > 0)
                  const Divider(
                    height: 25,
                    color: WijiColors.line,
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        detail.unsurHara[i].nama,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        '${formatAngkaHasil(detail.unsurHara[i].nilai)} '
                        '${detail.unsurHara[i].satuan}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: WijiColors.inkSoft,
                        ),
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
          const Text(
            'Catatan',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(detail.catatan),
        ],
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
            style: const TextStyle(
              color: WijiColors.inkSoft,
              fontSize: 12,
            ),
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