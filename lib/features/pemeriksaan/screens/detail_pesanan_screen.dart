import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/widgets/bar_atas.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/pemeriksaan/models/pesanan.dart';
import 'package:wiji_mobile/features/pemeriksaan/services/pesanan_service.dart';
import 'package:wiji_mobile/features/pemeriksaan/widgets/isian_jadwal.dart';
import 'package:wiji_mobile/features/pemeriksaan/widgets/kartu_jadwal.dart';
import 'package:wiji_mobile/features/pemeriksaan/widgets/lencana_status.dart';
import 'package:wiji_mobile/features/pemeriksaan/widgets/linimasa.dart';
import 'package:wiji_mobile/features/pemeriksaan/widgets/sheet_pesanan.dart';

/// Detail satu pesanan milik pemilik: jadwal, linimasa status, dan aksi
/// (ubah usulan, jadwal ulang, batal) yang muncul sesuai izin dari server.
class DetailPesananScreen extends StatefulWidget {
  const DetailPesananScreen({super.key, required this.id, this.awal});

  final int id;

  /// Pesanan dari daftar, biar kodenya udah bisa tampil selagi detail dimuat.
  final Pesanan? awal;

  @override
  State<DetailPesananScreen> createState() => _DetailPesananScreenState();
}

class _DetailPesananScreenState extends State<DetailPesananScreen> {
  late final _service = PesananService(api: context.read<Sesi>().api);
  Pesanan? _pesanan;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _error = null);
    try {
      final hasil = await _service.detail(widget.id);
      if (mounted) setState(() => _pesanan = hasil);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _kabari(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _batal(Pesanan p) async {
    final hasil = await bukaSheetBatal(context, pesanan: p, service: _service);
    if (hasil == null || !mounted) return;
    setState(() => _pesanan = hasil);
    _kabari('Pesanan ${hasil.kode} dibatalkan.');
  }

  Future<void> _gantiJadwal(Pesanan p, {required bool ulang}) async {
    final hasil = await bukaSheetJadwal(
      context,
      pesanan: p,
      service: _service,
      ulang: ulang,
    );
    if (hasil == null || !mounted) return;
    setState(() => _pesanan = hasil);
    _kabari(
      ulang
          ? 'Permintaan jadwal ulang terkirim. Admin bakal ngabarin jadwal barunya.'
          : 'Usulan jadwal udah diganti.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _pesanan;
    final kode = p?.kode ?? widget.awal?.kode;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BarAtas(label: kode == null ? 'Pesanan' : 'Pesanan $kode'),
            Expanded(
              child: p == null
                  ? (_error == null
                        ? const LoadingView(message: 'Lagi ngambil pesanan...')
                        : ErrorView(message: _error!, onRetry: _muat))
                  : RefreshIndicator(
                      color: WijiColors.moss,
                      onRefresh: _muat,
                      child: _isi(p),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: p == null ? null : _aksi(p),
    );
  }

  Widget _isi(Pesanan p) {
    final batal = p.riwayatBatal;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        WijiSpacing.lg,
        20,
        WijiSpacing.lg,
        WijiSpacing.lg,
      ),
      children: [
        Row(
          children: [
            LencanaStatus(status: p.status, label: p.statusLabel),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Pemeriksaan ${p.namaJenis}',
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: WijiColors.inkSoft, fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(p.namaLahan, style: WijiFont.display(30, tinggi: 1.1)),
        ),
        const SizedBox(height: 20),
        KartuJadwal(pesanan: p),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: WijiSpacing.xs),
          child: Linimasa(pesanan: p),
        ),
        if (p.catatan.isNotEmpty) ...[
          const SizedBox(height: WijiSpacing.lg),
          KotakCatatan(
            ikon: Icons.sticky_note_2_outlined,
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(
                    text: 'Catatan buat petugas: ',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: p.catatan),
                ],
              ),
            ),
          ),
        ],
        if (batal != null && batal.catatan.isNotEmpty) ...[
          const SizedBox(height: 12),
          KotakCatatan(
            latar: WijiColors.brickBg,
            warna: WijiColors.brickDeep,
            child: Text('Alasan batal: ${batal.catatan}'),
          ),
        ],
      ],
    );
  }

  Widget? _aksi(Pesanan p) {
    if (!p.bisaUbahUsulan && !p.bisaJadwalUlang && !p.bisaBatal) return null;
    return SafeArea(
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
            if (p.bisaUbahUsulan)
              FilledButton(
                onPressed: () => _gantiJadwal(p, ulang: false),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                ),
                child: const Text('Ubah usulan jadwal'),
              ),
            if (p.bisaJadwalUlang)
              FilledButton(
                onPressed: () => _gantiJadwal(p, ulang: true),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                ),
                child: const Text('Minta jadwal ulang'),
              ),
            if (p.bisaBatal)
              TextButton(
                onPressed: () => _batal(p),
                style: TextButton.styleFrom(
                  foregroundColor: WijiColors.brick,
                  minimumSize: const Size.fromHeight(48),
                  textStyle: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Batalkan pesanan'),
              ),
          ],
        ),
      ),
    );
  }
}
