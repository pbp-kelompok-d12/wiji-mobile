import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/utils/tanggal.dart';
import 'package:wiji_mobile/core/widgets/garis_progres.dart';
import 'package:wiji_mobile/core/widgets/judul_halaman.dart';
import 'package:wiji_mobile/features/auth/models/akun.dart';
import 'package:wiji_mobile/features/auth/screens/akun_screen.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/home/screens/shell_utama.dart';
import 'package:wiji_mobile/features/home/tab_utama.dart';
import 'package:wiji_mobile/features/pemeriksaan/models/pesanan.dart';
import 'package:wiji_mobile/features/pemeriksaan/screens/detail_pesanan_screen.dart';
import 'package:wiji_mobile/features/pemeriksaan/screens/form_pesanan_screen.dart';
import 'package:wiji_mobile/features/pemeriksaan/services/pesanan_service.dart';

/// Beranda pemilik lahan: sapaan, pesanan pemeriksaan yang lagi jalan,
/// sama jalan pintas ke hal yang paling sering dilakuin.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Pesanan>> _pesanan;

  @override
  void initState() {
    super.initState();
    _pesanan = _ambil();
  }

  Future<List<Pesanan>> _ambil() =>
      PesananService(api: context.read<Sesi>().api).daftar();

  Future<void> _muatUlang() async {
    final baru = _ambil();
    setState(() {
      _pesanan = baru;
    });
    try {
      await baru;
    } on ApiException {
      // Pesannya udah ditampilin di kartu pesanan.
    }
  }

  /// Buka detail pesanan yang lagi jalan, atau form pesan kalau belum ada.
  /// Balik ke beranda, kartunya dimuat ulang biar statusnya kebaru.
  Future<void> _buka(Pesanan? pesanan) async {
    final hasil = await Navigator.of(context).push(
      MaterialPageRoute<Object>(
        builder: (_) => pesanan == null
            ? const FormPesananScreen()
            : DetailPesananScreen(id: pesanan.id, awal: pesanan),
      ),
    );
    if (!mounted) return;
    if (hasil == FormPesananScreen.keLahan) {
      ShellUtama.pindahKe(context, TabUtama.lahan);
    }
    await _muatUlang();
  }

  @override
  Widget build(BuildContext context) {
    final akun = context.watch<Sesi>().akun;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _muatUlang,
          color: WijiColors.moss,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              WijiSpacing.lg,
              18,
              WijiSpacing.lg,
              WijiSpacing.lg,
            ),
            children: [
              _Kepala(akun: akun),
              const SizedBox(height: 36),
              _Sapaan(nama: akun?.namaDepan),
              const SizedBox(height: 28),
              FutureBuilder<List<Pesanan>>(
                future: _pesanan,
                builder: (context, snapshot) {
                  // Pas tarik buat refresh, data lama tetap tampil sampai yang baru dateng.
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const _KartuMemuat();
                  }
                  if (snapshot.hasError) {
                    final error = snapshot.error;
                    return _KartuGagal(
                      pesan: error is ApiException
                          ? error.message
                          : 'Ada yang salah. Coba lagi sebentar.',
                      onRetry: _muatUlang,
                    );
                  }
                  final aktif = snapshot.requireData
                      .where((p) => p.status.aktif)
                      .firstOrNull;
                  return _KartuPesanan(
                    pesanan: aktif,
                    onTap: () => _buka(aktif),
                  );
                },
              ),
              const SizedBox(height: WijiSpacing.md),
              _JalanPintas(onPesan: () => _buka(null)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Kepala extends StatelessWidget {
  const _Kepala({required this.akun});

  final Akun? akun;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(
          'assets/images/logo.png',
          width: 28,
          height: 28,
          excludeFromSemantics: true,
        ),
        const SizedBox(width: WijiSpacing.sm),
        const Text(
          'WIJI',
          semanticsLabel: 'Wiji',
          style: TextStyle(
            fontFamily: WijiFont.judul,
            color: WijiColors.forest,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const Spacer(),
        Tooltip(
          message: 'Akun',
          child: Material(
            color: WijiColors.leaf,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AkunScreen()),
              ),
              child: SizedBox.square(
                dimension: 44,
                child: Center(
                  child: Text(
                    akun?.inisial ?? '?',
                    style: const TextStyle(
                      color: WijiColors.mossDeep,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Sapaan extends StatelessWidget {
  const _Sapaan({required this.nama});

  final String? nama;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text.rich(
            TextSpan(
              text: 'Halo, ',
              children: [
                TextSpan(
                  text: nama == null ? 'kamu.' : '$nama.',
                  style: WijiFont.miring(),
                ),
              ],
            ),
            style: WijiFont.display(34, tinggi: 1.1),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Ini kabar lahanmu hari ini.',
          style: TextStyle(
            color: WijiColors.inkSoft,
            fontSize: 15,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

/// Kartu hijau gelap di beranda. Diketuk buka tab Pesanan.
class _KartuHutan extends StatelessWidget {
  const _KartuHutan({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WijiColors.forest,
      borderRadius: const BorderRadius.all(Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(22), child: child),
      ),
    );
  }
}

class _KartuPesanan extends StatelessWidget {
  const _KartuPesanan({required this.pesanan, required this.onTap});

  /// Pesanan yang lagi jalan. Kosong artinya belum ada.
  final Pesanan? pesanan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = pesanan;
    return _KartuHutan(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: LabelKecil(
                  p == null ? 'Pemeriksaan tanah' : 'Pesanan aktif · ${p.kode}',
                  warna: WijiColors.mint,
                ),
              ),
              const Icon(Icons.chevron_right, color: WijiColors.mint),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            p?.namaLahan ?? 'Belum ada pemeriksaan yang jalan',
            style: WijiFont.display(22, warna: WijiColors.white, tinggi: 1.2),
          ),
          const SizedBox(height: 6),
          Text(
            p == null
                ? 'Pesan pemeriksaan biar tahu kondisi tanah lahanmu.'
                : '${p.statusLabel} · ${tanggalPendek(p.tanggal)} ${p.sesi}',
            style: const TextStyle(color: WijiColors.fog, fontSize: 14),
          ),
          if (p != null) ...[
            const SizedBox(height: 18),
            GarisProgres(
              langkah: p.status.langkah,
              total: StatusPesanan.totalLangkah,
              warnaNyala: WijiColors.mint,
              warnaSisa: WijiColors.forestSoft,
            ),
          ],
        ],
      ),
    );
  }
}

/// Kerangka kartu pesanan selama datanya belum dateng.
class _KartuMemuat extends StatelessWidget {
  const _KartuMemuat();

  @override
  Widget build(BuildContext context) {
    Widget batang(double lebar, double tinggi, {double atas = 0}) => Padding(
      padding: EdgeInsets.only(top: atas),
      child: FractionallySizedBox(
        widthFactor: lebar,
        alignment: Alignment.centerLeft,
        child: Container(
          height: tinggi,
          decoration: const BoxDecoration(
            color: WijiColors.forestSoft,
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
        ),
      ),
    );

    return Semantics(
      label: 'Lagi ngambil pesanan dari server Wiji',
      excludeSemantics: true,
      child: _KartuHutan(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            batang(.4, 11),
            batang(.75, 22, atas: 16),
            batang(.55, 14, atas: 10),
            batang(1, 6, atas: 22),
          ],
        ),
      ),
    );
  }
}

class _KartuGagal extends StatelessWidget {
  const _KartuGagal({required this.pesan, required this.onRetry});

  final String pesan;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: WijiTheme.kartu,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 20,
              backgroundColor: WijiColors.brickBg,
              child: Icon(
                Icons.cloud_off_outlined,
                size: 20,
                color: WijiColors.brick,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pesanan nggak kebaca',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    pesan,
                    style: const TextStyle(
                      color: WijiColors.inkSoft,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }
}

class _JalanPintas extends StatelessWidget {
  const _JalanPintas({required this.onPesan});

  final VoidCallback onPesan;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _TombolPintas(
            label: 'Pesan periksa',
            icon: Icons.science_outlined,
            latarIkon: WijiColors.sky,
            warnaIkon: WijiColors.skyDeep,
            onTap: onPesan,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _TombolPintas(
            label: 'Tambah lahan',
            icon: Icons.add,
            latarIkon: WijiColors.leaf,
            warnaIkon: WijiColors.mossDeep,
            onTap: () => ShellUtama.pindahKe(context, TabUtama.lahan),
          ),
        ),
      ],
    );
  }
}

class _TombolPintas extends StatelessWidget {
  const _TombolPintas({
    required this.label,
    required this.icon,
    required this.latarIkon,
    required this.warnaIkon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color latarIkon;
  final Color warnaIkon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const bentuk = BorderRadius.all(Radius.circular(18));
    return DecoratedBox(
      decoration: WijiTheme.kartu.copyWith(borderRadius: bentuk),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: bentuk,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: latarIkon,
                    child: Icon(icon, size: 17, color: warnaIkon),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
