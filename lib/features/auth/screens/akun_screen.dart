import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/widgets/bar_atas.dart';
import 'package:wiji_mobile/core/widgets/judul_halaman.dart';
import 'package:wiji_mobile/features/auth/models/akun.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';

/// Data akun yang lagi login plus tombol keluar.
///
/// Pemilik bukanya dari avatar di beranda (ada tombol kembali),
/// petugas sama admin langsung dari tab Akun di bar navigasi.
class AkunScreen extends StatelessWidget {
  const AkunScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final akun = context.watch<Sesi>().akun;
    final dipush = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: dipush
                  ? const BarAtas(label: 'Akun')
                  : const JudulHalaman(judul: 'Akun', aksen: 'kamu.'),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  WijiSpacing.lg,
                  28,
                  WijiSpacing.lg,
                  WijiSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (akun != null) ...[
                      _Profil(akun: akun),
                      const SizedBox(height: WijiSpacing.xl),
                      _KartuInfo(akun: akun),
                    ],
                    // Tombol keluar nempel di bawah, tapi ikut ke-scroll kalau layarnya pendek.
                    const Spacer(),
                    const SizedBox(height: WijiSpacing.lg),
                    const _TombolKeluar(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Profil extends StatelessWidget {
  const _Profil({required this.akun});

  final Akun akun;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 44,
          backgroundColor: WijiColors.leaf,
          child: Text(
            akun.inisial,
            style: WijiFont.display(30, warna: WijiColors.mossDeep),
          ),
        ),
        const SizedBox(height: WijiSpacing.md),
        Semantics(
          header: true,
          child: Text(
            akun.nama,
            textAlign: TextAlign.center,
            style: WijiFont.display(26),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          akun.peranLabel,
          textAlign: TextAlign.center,
          style: const TextStyle(color: WijiColors.inkSoft, fontSize: 14),
        ),
      ],
    );
  }
}

class _KartuInfo extends StatelessWidget {
  const _KartuInfo({required this.akun});

  final Akun akun;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: WijiTheme.kartu,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        child: Column(
          children: [
            _Baris(
              icon: Icons.person_outline,
              judul: 'Nama pengguna',
              isi: akun.username,
            ),
            const Divider(height: 1),
            _Baris(
              icon: Icons.mail_outline,
              judul: 'Email',
              isi: akun.email.isEmpty ? 'Belum diisi' : akun.email,
            ),
            const Divider(height: 1),
            _Baris(
              icon: Icons.menu_book_outlined,
              judul: 'Tentang Wiji',
              isi: 'Wiji itu apa dan gimana cara kerjanya',
              onTap: () => _tentangWiji(context),
            ),
          ],
        ),
      ),
    );
  }

  void _tentangWiji(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: WijiColors.paper,
      builder: (context) => const SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            WijiSpacing.lg,
            0,
            WijiSpacing.lg,
            WijiSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tentang Wiji',
                style: TextStyle(
                  fontFamily: WijiFont.judul,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.44,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Wiji bantu kamu kenali tanah lahanmu. Pesan pemeriksaan tanah, '
                'liat hasil pH, unsur hara, dan kontaminannya, terus temuin '
                'tanaman yang cocok buat ngerawat atau mulihin tanahnya.',
                style: TextStyle(height: 1.55),
              ),
              SizedBox(height: 12),
              Text(
                'Aplikasi ini versi HP dari web Wiji. Datanya sama, jadi akun, '
                'pesanan, dan hasil kamu kebaca di dua-duanya.',
                style: TextStyle(color: WijiColors.inkSoft, height: 1.55),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Baris extends StatelessWidget {
  const _Baris({
    required this.icon,
    required this.judul,
    required this.isi,
    this.onTap,
  });

  final IconData icon;
  final String judul;
  final String isi;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final baris = Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: WijiColors.paper,
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
            child: Icon(icon, size: 20, color: WijiColors.ink),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isi,
                  style: const TextStyle(
                    color: WijiColors.inkSoft,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            const Icon(Icons.chevron_right, color: WijiColors.sage),
        ],
      ),
    );
    if (onTap == null) return MergeSemantics(child: baris);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(onTap: onTap, child: baris),
      ),
    );
  }
}

class _TombolKeluar extends StatelessWidget {
  const _TombolKeluar();

  Future<void> _keluar(BuildContext context) async {
    final sesi = context.read<Sesi>();
    // Tutup halaman yang ke-push dulu, nanti halaman paling bawah otomatis jadi halaman masuk.
    Navigator.of(context).popUntil((route) => route.isFirst);
    await sesi.keluar();
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: () => _keluar(context),
      style: FilledButton.styleFrom(
        backgroundColor: WijiColors.white,
        foregroundColor: WijiColors.brick,
        minimumSize: const Size.fromHeight(54),
      ),
      icon: const Icon(Icons.logout, size: 20),
      label: const Text('Keluar'),
    );
  }
}
