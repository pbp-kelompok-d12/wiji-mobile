import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';

/// Layar pembuka pas aplikasi baru dibuka, selama ngecek login yang kesimpen.
/// Kalau server nggak bisa dihubungi, [pesanGagal] diisi dan muncul tombol coba lagi.
class PembukaScreen extends StatelessWidget {
  const PembukaScreen({super.key, this.pesanGagal, this.onRetry});

  final String? pesanGagal;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final gagal = pesanGagal != null;

    return Scaffold(
      backgroundColor: WijiColors.forest,
      body: Stack(
        children: [
          // Dua lingkaran samar di pojok, sama kayak desain Figma.
          const Positioned(top: -120, right: -120, child: _Lingkaran(320)),
          const Positioned(bottom: -90, left: -110, child: _Lingkaran(260)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(WijiSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      width: 88,
                      height: 88,
                      semanticLabel: 'Logo Wiji',
                    ),
                    const SizedBox(height: WijiSpacing.md),
                    Text(
                      'WIJI',
                      style: textTheme.displaySmall?.copyWith(
                        color: WijiColors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      'kenali tanahmu.',
                      style: textTheme.titleMedium?.copyWith(
                        color: WijiColors.mint,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: WijiSpacing.xl * 2),
                    if (gagal) ...[
                      Text(
                        pesanGagal!,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: WijiColors.white,
                        ),
                      ),
                      const SizedBox(height: WijiSpacing.md),
                      FilledButton.icon(
                        onPressed: onRetry,
                        style: FilledButton.styleFrom(
                          backgroundColor: WijiColors.mint,
                          foregroundColor: WijiColors.forest,
                        ),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba lagi'),
                      ),
                    ] else ...[
                      const SizedBox(
                        width: 120,
                        child: LinearProgressIndicator(
                          minHeight: 4,
                          color: WijiColors.mint,
                          backgroundColor: WijiColors.forestSoft,
                          borderRadius: BorderRadius.all(Radius.circular(999)),
                          semanticsLabel: 'Lagi nyiapin aplikasi',
                        ),
                      ),
                      const SizedBox(height: WijiSpacing.md),
                      Text(
                        'Lagi nyiapin lahanmu…',
                        style: textTheme.bodySmall?.copyWith(
                          color: WijiColors.sage,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Lingkaran extends StatelessWidget {
  const _Lingkaran(this.ukuran);

  final double ukuran;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: const BoxDecoration(
        color: WijiColors.forestMist,
        shape: BoxShape.circle,
      ),
    );
  }
}
