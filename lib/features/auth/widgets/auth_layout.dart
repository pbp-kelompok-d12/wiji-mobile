import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';

/// Kerangka halaman masuk dan daftar: foto lahan di atas, form di lembar
/// krem yang numpuk di bawahnya. Bisa di-scroll biar aman pas keyboard muncul.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.gambar,
    required this.judul,
    required this.judulMiring,
    required this.child,
    this.tinggiFoto = 320,
  });

  /// Path gambar di `assets/images/`.
  final String gambar;

  /// Judul besar di atas foto. [judulMiring] ditulis miring warna mint di belakangnya.
  final String judul;
  final String judulMiring;
  final Widget child;
  final double tinggiFoto;

  static const _lengkung = 30.0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bisaBalik = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: WijiColors.forest,
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: tinggiFoto,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(gambar, fit: BoxFit.cover),
                    ColoredBox(color: WijiColors.forest.withValues(alpha: .6)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Minimal setinggi foto, tapi boleh lebih tinggi kalau judulnya
                  // jadi panjang pas ukuran teks HP diperbesar.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: tinggiFoto - _lengkung,
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          WijiSpacing.lg,
                          WijiSpacing.md,
                          WijiSpacing.lg,
                          WijiSpacing.lg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (bisaBalik)
                              IconButton.filled(
                                onPressed: () => Navigator.of(context).pop(),
                                tooltip: 'Kembali',
                                style: IconButton.styleFrom(
                                  backgroundColor: WijiColors.white,
                                  foregroundColor: WijiColors.ink,
                                ),
                                icon: const Icon(Icons.arrow_back),
                              )
                            else
                              Image.asset(
                                'assets/images/logo.png',
                                width: 44,
                                height: 44,
                                semanticLabel: 'Logo Wiji',
                              ),
                            const SizedBox(height: WijiSpacing.lg),
                            Semantics(
                              header: true,
                              child: Text.rich(
                                TextSpan(
                                  text: '$judul ',
                                  children: [
                                    TextSpan(
                                      text: judulMiring,
                                      style: const TextStyle(
                                        color: WijiColors.mint,
                                        fontStyle: FontStyle.italic,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                style: textTheme.headlineMedium?.copyWith(
                                  color: WijiColors.white,
                                  fontWeight: FontWeight.w800,
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Container(
                    // Lembar form minimal sampai bawah layar, biar fotonya nggak keliatan di bawah.
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - tinggiFoto + _lengkung,
                    ),
                    decoration: const BoxDecoration(
                      color: WijiColors.paper,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(_lengkung),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(
                      WijiSpacing.lg,
                      WijiSpacing.xl,
                      WijiSpacing.lg,
                      WijiSpacing.lg,
                    ),
                    child: SafeArea(top: false, child: child),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kotak pesan error di atas tombol, misalnya "password salah" atau "nggak bisa nyambung".
class PesanErrorForm extends StatelessWidget {
  const PesanErrorForm(this.pesan, {super.key});

  final String pesan;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: WijiColors.brickBg,
          borderRadius: WijiTheme.radius,
        ),
        child: Padding(
          padding: const EdgeInsets.all(WijiSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.error_outline, color: WijiColors.brick),
              const SizedBox(width: WijiSpacing.sm),
              Expanded(
                child: Text(
                  pesan,
                  style: const TextStyle(color: WijiColors.brick),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol utama form yang bisa nampilin loading pas lagi ngirim.
class TombolKirim extends StatelessWidget {
  const TombolKirim({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: loading ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        disabledBackgroundColor: WijiColors.forest.withValues(alpha: .75),
      ),
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: WijiColors.white,
                semanticsLabel: 'Lagi ngirim',
              ),
            )
          : Text(label),
    );
  }
}
