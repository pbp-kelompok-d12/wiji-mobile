import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/utils/tanggal.dart';
import 'package:wiji_mobile/core/widgets/judul_halaman.dart';
import 'package:wiji_mobile/core/widgets/pilihan_segmen.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/home/menu.dart';
import 'package:wiji_mobile/features/home/widgets/module_scaffold.dart';
import 'package:wiji_mobile/features/pemeriksaan/models/pesanan.dart';
import 'package:wiji_mobile/features/pemeriksaan/screens/detail_tugas_screen.dart';
import 'package:wiji_mobile/features/pemeriksaan/services/pesanan_service.dart';
import 'package:wiji_mobile/features/pemeriksaan/widgets/baris_riwayat.dart';
import 'package:wiji_mobile/features/pemeriksaan/widgets/lencana_status.dart';

enum _Bagian { berjalan, riwayat }

/// Tab Tugas buat petugas: pemeriksaan yang ditugasin ke dia, jadwal
/// terdekat paling atas dan dibikin kartu hijau gelap.
class DaftarTugasScreen extends StatefulWidget {
  const DaftarTugasScreen({super.key});

  @override
  State<DaftarTugasScreen> createState() => _DaftarTugasScreenState();
}

class _DaftarTugasScreenState extends State<DaftarTugasScreen> {
  late final _service = PesananService(api: context.read<Sesi>().api);
  List<Pesanan>? _tugas;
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
      final hasil = await _service.daftarTugas();
      if (mounted) setState(() => _tugas = hasil);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _bukaDetail(Pesanan p) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailTugasScreen(id: p.id, awal: p),
      ),
    );
    if (mounted) await _muat();
  }

  @override
  Widget build(BuildContext context) {
    final tugas = _tugas;
    final berjalan = tugas?.where((p) => p.status.aktif).toList();
    return ModuleScaffold(
      menu: WijiMenu.pemeriksaan,
      judul: 'Tugas',
      label: berjalan == null ? null : '${berjalan.length} tugas berjalan',
      body: tugas == null
          ? (_error == null
                ? const LoadingView(message: 'Lagi ngambil tugas...')
                : ErrorView(message: _error!, onRetry: _muat))
          : _isi(berjalan!, tugas.where((p) => !p.status.aktif).toList()),
    );
  }

  Widget _isi(List<Pesanan> berjalan, List<Pesanan> riwayat) {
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
                ? _daftarBerjalan(berjalan)
                : _daftarRiwayat(riwayat),
          ),
        ),
      ],
    );
  }

  Widget _daftarBerjalan(List<Pesanan> berjalan) {
    if (berjalan.isEmpty) {
      return GulirPenuh(
        child: EmptyView(
          icon: WijiMenu.pemeriksaan.icon,
          title: 'Belum ada tugas',
          message:
              'Pemeriksaan yang ditugasin admin ke kamu bakal muncul di sini.',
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
        for (final (i, p) in berjalan.indexed) ...[
          _KartuTugas(tugas: p, utama: i == 0, onTap: () => _bukaDetail(p)),
          const SizedBox(height: WijiSpacing.md),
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
          message: 'Tugas yang udah selesai atau batal bakal muncul di sini.',
        ),
      );
    }
    // Yang paling baru di atas.
    final urut = [...riwayat]..sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        WijiSpacing.lg,
        WijiSpacing.sm,
        WijiSpacing.lg,
        WijiSpacing.lg,
      ),
      children: [
        for (final (i, p) in urut.indexed)
          BarisRiwayat(
            pesanan: p,
            onTap: () => _bukaDetail(p),
            garisBawah: i < urut.length - 1,
          ),
      ],
    );
  }
}

/// Kartu tugas. Tugas terdekat ([utama]) dibikin hijau gelap plus tombol
/// langkah berikutnya, sisanya kartu putih biasa.
class _KartuTugas extends StatelessWidget {
  const _KartuTugas({
    required this.tugas,
    required this.utama,
    required this.onTap,
  });

  final Pesanan tugas;
  final bool utama;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = tugas;
    final teks = utama ? WijiColors.white : WijiColors.ink;
    final hari = p.jadwalPasti
        ? namaHari(p.tanggal)
        : 'Usulan · ${namaHari(p.tanggal)}';
    final keterangan = '${p.kode} · ${labelSesi(p.sesi)} · ${p.namaJenis}';

    final isi = Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabelKecil(
                      hari,
                      warna: utama ? WijiColors.mint : WijiColors.clay,
                    ),
                    const SizedBox(height: WijiSpacing.xs),
                    Text(
                      tanggalBulan(p.tanggal),
                      style: WijiFont.display(32, warna: teks, tinggi: 1),
                    ),
                  ],
                ),
              ),
              LencanaStatus(status: p.status, label: p.statusLabel),
            ],
          ),
          const SizedBox(height: WijiSpacing.md),
          Text(
            p.namaLahan,
            style: WijiFont.display(21, warna: teks, tinggi: 1.2),
          ),
          const SizedBox(height: 6),
          if (utama) ...[
            Text(
              keterangan,
              style: const TextStyle(color: WijiColors.fog, fontSize: 13.5),
            ),
            const SizedBox(height: 20),
            _PilLangkah(label: p.langkahBerikut?.label ?? 'Lihat detail'),
          ] else
            Row(
              children: [
                Expanded(
                  child: Text(
                    keterangan,
                    style: const TextStyle(
                      color: WijiColors.inkSoft,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                const Text(
                  'Detail',
                  style: TextStyle(
                    color: WijiColors.moss,
                    fontSize: 13.5,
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
    );

    const bentuk = BorderRadius.all(Radius.circular(24));
    return Semantics(
      button: true,
      label:
          '${p.namaLahan}, ${p.statusLabel}, $hari ${tanggalBulan(p.tanggal)}, '
          '$keterangan',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: utama
              ? const BoxDecoration(
                  color: WijiColors.forest,
                  borderRadius: bentuk,
                )
              : WijiTheme.kartu,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(onTap: onTap, borderRadius: bentuk, child: isi),
          ),
        ),
      ),
    );
  }
}

/// Pil daun muda di kartu utama, nunjukin langkah yang nunggu dikerjain.
class _PilLangkah extends StatelessWidget {
  const _PilLangkah({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: const ShapeDecoration(
        color: WijiColors.leaf,
        shape: StadiumBorder(),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: WijiColors.white,
            child: Icon(
              Icons.chevron_right,
              size: 20,
              color: WijiColors.forest,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: WijiColors.forest,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
