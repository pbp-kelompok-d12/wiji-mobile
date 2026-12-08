import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/widgets/bar_atas.dart';
import 'package:wiji_mobile/features/lahan/models/lahan.dart';
import 'package:wiji_mobile/features/lahan/widgets/lencana_status_lahan.dart';

class DetailLahanScreen extends StatelessWidget {
  const DetailLahanScreen({super.key, required this.lahan});

  final Lahan lahan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WijiColors.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BarAtas(label: 'DETAIL LAHAN'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(WijiSpacing.lg),
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(24)),
                    child: SizedBox(
                      height: 220,
                      child: lahan.gambar == null
                          ? ColoredBox(
                              color: WijiColors.sand,
                              child: Icon(
                                lahan.ikon,
                                size: 56,
                                color: WijiColors.clay,
                              ),
                            )
                          : Image.asset(lahan.gambar!, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(height: WijiSpacing.lg),
                  Text(lahan.nama, style: WijiFont.display(28, tinggi: 1.15)),
                  const SizedBox(height: WijiSpacing.sm),
                  LencanaStatusLahan(status: lahan.status),
                  const SizedBox(height: WijiSpacing.lg),
                  _BarisDetail(label: 'Lokasi', value: lahan.lokasi),
                  _BarisDetail(label: 'Luas', value: lahan.luas),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarisDetail extends StatelessWidget {
  const _BarisDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WijiSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: WijiColors.inkSoft),
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
