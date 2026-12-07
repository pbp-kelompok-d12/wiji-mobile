import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/utils/tanggal.dart';
import 'package:wiji_mobile/core/widgets/garis_progres.dart';
import 'package:wiji_mobile/core/widgets/judul_halaman.dart';
import 'package:wiji_mobile/core/widgets/pilihan_segmen.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/home/menu.dart';
import 'package:wiji_mobile/features/home/screens/shell_utama.dart';
import 'package:wiji_mobile/features/home/tab_utama.dart';
import 'package:wiji_mobile/features/home/widgets/module_scaffold.dart';
import 'package:wiji_mobile/features/pemeriksaan/models/pesanan.dart';
import 'package:wiji_mobile/features/pemeriksaan/screens/daftar_tugas_screen.dart';
import 'package:wiji_mobile/features/pemeriksaan/screens/detail_pesanan_screen.dart';
import 'package:wiji_mobile/features/pemeriksaan/screens/form_pesanan_screen.dart';
import 'package:wiji_mobile/features/pemeriksaan/services/pesanan_service.dart';
import 'package:wiji_mobile/features/pemeriksaan/widgets/baris_riwayat.dart';
import 'package:wiji_mobile/features/pemeriksaan/widgets/lencana_status.dart';

/// Halaman utama Modul B (Osman). Pemilik liat pesanannya, petugas liat tugasnya.
class DaftarPesananScreen extends StatelessWidget {
  const DaftarPesananScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final petugas = context.watch<Sesi>().akun?.isPetugas ?? false;
    return petugas ? const DaftarTugasScreen() : const _PesananPemilik();
  }
}

enum _Bagian { berjalan, riwayat }

class _PesananPemilik extends StatefulWidget {
  const _PesananPemilik();

  @override
  State<_PesananPemilik> createState() => _PesananPemilikState();
}

class _PesananPemilikState extends State<_PesananPemilik> {
  late final _service = PesananService(api: context.read<Sesi>().api);
  List<Pesanan>? _pesanan;
  String? _error;
  _Bagian _bagian = _Bagian.berjalan;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _error = null);
    try {
      final hasil = await _service.daftar();
      if (mounted) setState(() => _pesanan = hasil);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _pesanBaru() async {
    final hasil = await Navigator.of(context).push(
      MaterialPageRoute<Object>(builder: (_) => const FormPesananScreen()),
    );
    if (!mounted) return;
    if (hasil == FormPesananScreen.keLahan) {
      ShellUtama.pindahKe(context, TabUtama.lahan);
    }
    await _muat();
  }

  Future<void> _bukaDetail(Pesanan p) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailPesananScreen(id: p.id, awal: p),
      ),
    );
    if (mounted) await _muat();
  }

  @override
  Widget build(BuildContext context) {
    return ModuleScaffold(
      menu: WijiMenu.pemeriksaan,
      actions: [
        IconButton.filled(
          onPressed: _pesanBaru,
          tooltip: 'Pesan pemeriksaan baru',
          style: IconButton.styleFrom(
            backgroundColor: WijiColors.forest,
            foregroundColor: WijiColors.white,
            fixedSize: const Size(48, 48),
          ),
          icon: const Icon(Icons.add, size: 24),
        ),
      ],
      body: _isi(),
    );
  }

  Widget _isi() {
    final pesanan = _pesanan;
    if (pesanan == null) {
      return _error == null
          ? const LoadingView(message: 'Lagi ngambil pesanan...')
          : ErrorView(message: _error!, onRetry: _muat);
    }

    final berjalan = pesanan.where((p) => p.status.aktif).toList();
    final riwayat = pesanan.where((p) => !p.status.aktif).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PilihanSegmen<_Bagian>(
          pilihan: [
            (_Bagian.berjalan, 'Berjalan · ${berjalan.length}'),
            (_Bagian.riwayat, 'Riwayat · ${riwayat.length}'),
          ],
          terpilih: _bagian,
          onPilih: (b) => setState(() => _bagian = b),
          padding: const EdgeInsets.symmetric(horizontal: WijiSpacing.lg),
        ),
        Expanded(
          child: RefreshIndicator(
            color: WijiColors.moss,
            onRefresh: _muat,
            child: _bagian == _Bagian.berjalan
                ? _daftarBerjalan(berjalan, riwayat)
                : _daftarRiwayat(riwayat),
          ),
        ),
      ],
    );
  }

  Widget _daftarBerjalan(List<Pesanan> berjalan, List<Pesanan> riwayat) {
    final terakhirSelesai = riwayat
        .where((p) => p.status == StatusPesanan.selesai)
        .firstOrNull;
    if (berjalan.isEmpty && terakhirSelesai == null) {
      return GulirPenuh(
        child: EmptyView(
          icon: WijiMenu.pemeriksaan.icon,
          title: 'Belum ada pesanan',
          message: 'Pesan pemeriksaan biar tahu kondisi tanah lahanmu.',
          action: FilledButton.icon(
            onPressed: _pesanBaru,
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Pesan pemeriksaan'),
          ),
        ),
      );
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        WijiSpacing.lg,
        20,
        WijiSpacing.lg,
        WijiSpacing.lg,
      ),
      children: [
        if (berjalan.isEmpty)
          const Text(
            'Nggak ada pesanan yang lagi jalan.',
            style: TextStyle(color: WijiColors.inkSoft),
          ),
        for (final p in berjalan) ...[
          _KartuPesanan(pesanan: p, onTap: () => _bukaDetail(p)),
          const SizedBox(height: WijiSpacing.md),
        ],
        if (terakhirSelesai != null) ...[
          const SizedBox(height: 12),
          Semantics(
            header: true,
            child: Text('Terakhir selesai', style: WijiFont.display(17)),
          ),
          BarisRiwayat(
            pesanan: terakhirSelesai,
            onTap: () => _bukaDetail(terakhirSelesai),
            garisBawah: false,
          ),
        ],
      ],
    );
  }

  Widget _daftarRiwayat(List<Pesanan> riwayat) {
    if (riwayat.isEmpty) {
      return const GulirPenuh(
        child: EmptyView(
          icon: Icons.history,
          title: 'Riwayat masih kosong',
          message: 'Pesanan yang udah selesai atau batal bakal muncul di sini.',
        ),
      );
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        WijiSpacing.lg,
        WijiSpacing.sm,
        WijiSpacing.lg,
        WijiSpacing.lg,
      ),
      children: [
        for (final (i, p) in riwayat.indexed)
          BarisRiwayat(
            pesanan: p,
            onTap: () => _bukaDetail(p),
            garisBawah: i < riwayat.length - 1,
          ),
      ],
    );
  }
}

/// Kartu putih pesanan yang masih jalan: lahan, jadwal, dan garis progres.
class _KartuPesanan extends StatelessWidget {
  const _KartuPesanan({required this.pesanan, required this.onTap});

  final Pesanan pesanan;
  final VoidCallback onTap;

  String get _jadwal {
    final p = pesanan;
    if (!p.jadwalPasti) {
      return 'Usulan ${tanggalPendek(p.tanggalUsulan)} · ${p.sesiUsulan}';
    }
    return [
      tanggalPendek(p.tanggal),
      p.sesi,
      p.petugas ?? 'petugas belum ditentuin',
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final p = pesanan;
    return DecoratedBox(
      decoration: WijiTheme.kartu,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: LabelKecil(
                        '${p.kode} · ${p.namaJenis}',
                        warna: WijiColors.inkSoft,
                      ),
                    ),
                    LencanaStatus(status: p.status, label: p.statusLabel),
                  ],
                ),
                const SizedBox(height: 12),
                Text(p.namaLahan, style: WijiFont.display(22, tinggi: 1.2)),
                const SizedBox(height: 6),
                Text(
                  _jadwal,
                  style: const TextStyle(
                    color: WijiColors.inkSoft,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                GarisProgres(
                  langkah: p.status.langkah,
                  total: StatusPesanan.totalLangkah,
                  warnaNyala: WijiColors.moss,
                  warnaSisa: WijiColors.line,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Langkah ${p.status.langkah} dari '
                        '${StatusPesanan.totalLangkah}',
                        style: const TextStyle(
                          color: WijiColors.inkSoft,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const Text(
                      'Lihat detail',
                      style: TextStyle(
                        color: WijiColors.moss,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: WijiColors.moss,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
