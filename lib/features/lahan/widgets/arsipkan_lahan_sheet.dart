import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/features/lahan/models/lahan.dart';

class ArsipkanLahanSheet extends StatefulWidget {
  const ArsipkanLahanSheet({
    super.key,
    required this.lahan,
    required this.onConfirm,
  });

  final Lahan lahan;
  final Future<void> Function() onConfirm;

  @override
  State<ArsipkanLahanSheet> createState() => _ArsipkanLahanSheetState();
}

class _ArsipkanLahanSheetState extends State<ArsipkanLahanSheet> {
  bool _memproses = false;
  String? _error;

  Future<void> _arsipkan() async {
    setState(() {
      _memproses = true;
      _error = null;
    });

    try {
      await widget.onConfirm();
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _memproses = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _memproses = false;
        _error = 'Lahan belum bisa diarsipkan. Coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          WijiSpacing.lg,
          WijiSpacing.sm,
          WijiSpacing.lg,
          WijiSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: const ShapeDecoration(
                  color: WijiColors.stone,
                  shape: StadiumBorder(),
                ),
              ),
            ),
            const SizedBox(height: WijiSpacing.lg),
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: WijiColors.sand,
                borderRadius: BorderRadius.all(Radius.circular(18)),
              ),
              child: const Icon(
                Icons.archive_outlined,
                color: WijiColors.clay,
                size: 26,
              ),
            ),
            const SizedBox(height: WijiSpacing.md),
            Text(
              'Arsipkan ${widget.lahan.nama}?',
              style: WijiFont.display(22, tinggi: 1.2),
            ),
            const SizedBox(height: WijiSpacing.sm),
            const Text(
              'Lahannya pindah ke tab Arsip. Riwayat pesanan dan hasilnya '
              'tetap aman, dan bisa kamu pulihkan kapan aja.',
              style: TextStyle(
                color: WijiColors.inkSoft,
                height: 1.5,
                fontSize: 14,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: WijiSpacing.md),
              Text(
                _error!,
                style: const TextStyle(
                  color: WijiColors.brick,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: WijiSpacing.lg),
            FilledButton(
              onPressed: _memproses ? null : _arsipkan,
              child: _memproses
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: WijiColors.white,
                      ),
                    )
                  : const Text('Arsipkan'),
            ),
            TextButton(
              onPressed: _memproses
                  ? null
                  : () => Navigator.of(context).pop(false),
              child: const Text('Nggak jadi'),
            ),
          ],
        ),
      ),
    );
  }
}
