import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/widgets/bar_atas.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/lahan/models/lahan.dart';
import 'package:wiji_mobile/features/lahan/services/lahan_service.dart';
import 'package:wiji_mobile/features/lahan/widgets/gambar_lahan.dart';
import 'package:wiji_mobile/features/lahan/widgets/lencana_status_lahan.dart';

class DetailLahanScreen extends StatefulWidget {
  const DetailLahanScreen({super.key, required this.lahanId, this.service});

  final String lahanId;

  /// Bisa diisi server palsu pas test. Kalau kosong, pakai `ApiClient` dari sesi.
  final LahanService? service;

  @override
  State<DetailLahanScreen> createState() => _DetailLahanScreenState();
}

class _DetailLahanScreenState extends State<DetailLahanScreen> {
  late final LahanService _service;

  Lahan? _lahan;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? LahanService(api: context.read<Sesi>().api);
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _lahan = null;
      _error = null;
    });

    try {
      final data = await _service.detail(widget.lahanId);
      if (!mounted) return;
      setState(() => _lahan = data);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is ApiException
            ? error.message
            : 'Detail lahan belum bisa dimuat. Coba lagi.';
      });
    }
  }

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
            Expanded(child: _isi()),
          ],
        ),
      ),
    );
  }

  Widget _isi() {
    final error = _error;
    if (error != null) {
      return ErrorView(message: error, onRetry: _muat);
    }

    final lahan = _lahan;
    if (lahan == null) {
      return const LoadingView(message: 'Lagi ngambil detail lahan...');
    }

    return ListView(
      padding: const EdgeInsets.all(WijiSpacing.lg),
      children: [
        GambarLahan(
          lahan: lahan,
          lebar: double.infinity,
          tinggi: 220,
          radius: 24,
          ukuranIkon: 56,
        ),
        const SizedBox(height: WijiSpacing.lg),
        Text(lahan.nama, style: WijiFont.display(28, tinggi: 1.15)),
        const SizedBox(height: WijiSpacing.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: LencanaStatusLahan(status: lahan.status),
        ),
        const SizedBox(height: WijiSpacing.lg),
        _BarisDetail(label: 'Alamat', value: lahan.labelAlamat),
        _BarisDetail(label: 'Koordinat', value: lahan.labelKoordinat),
        _BarisDetail(label: 'Luas', value: lahan.labelLuas),
        _BarisDetail(label: 'Penggunaan', value: lahan.penggunaanLabel),
        _BarisDetail(label: 'Kondisi', value: lahan.labelKondisi),
        _BarisDetail(label: 'Tujuan', value: lahan.labelTujuan),
        if (lahan.diarsipkan) ...[
          const SizedBox(height: WijiSpacing.lg),
          const DecoratedBox(
            decoration: BoxDecoration(
              color: WijiColors.paperDeep,
              borderRadius: WijiTheme.radius,
            ),
            child: Padding(
              padding: EdgeInsets.all(WijiSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.archive_outlined, color: WijiColors.inkSoft),
                  SizedBox(width: WijiSpacing.sm),
                  Expanded(
                    child: Text(
                      'Lahan ini ada di arsip. Pulihkan dulu kalau mau dipakai lagi.',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
            child: Text(
              label,
              style: const TextStyle(color: WijiColors.inkSoft),
            ),
          ),
          const SizedBox(width: WijiSpacing.md),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}
