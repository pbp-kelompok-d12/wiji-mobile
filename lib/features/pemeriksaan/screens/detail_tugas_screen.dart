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
import 'package:wiji_mobile/features/hasil/screens/form_hasil_mandiri_screen.dart';
import 'package:wiji_mobile/features/hasil/services/hasil_service.dart';
import 'package:wiji_mobile/features/hasil/screens/lengkapi_draf_screen.dart';

/// Detail tugas buat petugas: lokasi lahan, catatan pemilik, sama tombol buat
/// majuin status (sampel diambil, mulai proses). Hasilnya diisi di Modul C.
class DetailTugasScreen extends StatefulWidget {
  const DetailTugasScreen({super.key, required this.id, this.awal});

  final int id;
  final Pesanan? awal;

  @override
  State<DetailTugasScreen> createState() => _DetailTugasScreenState();
}

class _DetailTugasScreenState extends State<DetailTugasScreen> {
  late final _service = PesananService(api: context.read<Sesi>().api);
  Pesanan? _tugas;
  String? _error;
  bool _mengirim = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _error = null);
    try {
      final hasil = await _service.detailTugas(widget.id);
      if (mounted) setState(() => _tugas = hasil);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _lanjut(Pesanan p, LangkahBerikut langkah) async {
    setState(() => _mengirim = true);
    final pesan = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    try {
      final hasil = await _service.lanjut(p.id, ke: langkah.ke);
      if (!mounted) return;
      setState(() => _tugas = hasil);
      pesan.showSnackBar(
        SnackBar(
          content: Text('Status ${hasil.kode} jadi ${hasil.statusLabel}.'),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      pesan.showSnackBar(SnackBar(content: Text(e.message)));
      // 409 artinya statusnya udah diubah orang lain, jadi ambil yang terbaru.
      if (e.statusCode == 409) await _muat();
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _tugas;
    final kode = p?.kode ?? widget.awal?.kode;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BarAtas(label: kode == null ? 'Tugas' : 'Tugas $kode'),
            Expanded(
              child: p == null
                  ? (_error == null
                        ? const LoadingView(message: 'Lagi ngambil tugas...')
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
      bottomNavigationBar: p == null ? null : _bawah(p),
    );
  }

  Widget _isi(Pesanan p) {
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
        if (p.pemilik != null) ...[
          const SizedBox(height: 6),
          Text(
            'Pemilik: ${p.pemilik}',
            style: const TextStyle(color: WijiColors.inkSoft, fontSize: 14),
          ),
        ],
        const SizedBox(height: 20),
        KartuJadwal(pesanan: p, tampilPetugas: false),
        const SizedBox(height: 12),
        _KartuLokasi(tugas: p),
        if (p.catatan.isNotEmpty) ...[
          const SizedBox(height: 12),
          KotakCatatan(
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(
                    text: 'Catatan pemilik: ',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: p.catatan),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: WijiSpacing.xs),
          child: Linimasa(pesanan: p),
        ),
      ],
    );
  }

  Future<void> _bukaDraf(Pesanan tugas) async {
    if (_mengirim) return;
    final service = HasilService(api: context.read<Sesi>().api);
    setState(() => _mengirim = true);

    try {
      final draf = await service.ambilDrafPetugas(tugas.id);
      if (!mounted) return;
      int? id = draf?.hasil.id;

      if (id == null) {
        id = await Navigator.of(context).push<int>(
          MaterialPageRoute<int>(
            builder: (_) => FormHasilMandiriScreen(
              service: service,
              pesananId: tugas.id,
              namaLahanTugas: tugas.namaLahan,
            ),
          ),
        );
        if (!mounted || id == null) return;
      }

      final hasilId = id;
      final selesai = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => LengkapiDrafScreen(
            hasilId: hasilId,
            pesananId: tugas.id,
            service: service,
          ),
        ),
      );
      if (!mounted || selesai != true) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hasil final. Pesanan selesai.')),
      );
      await _muat();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException ? error.message : 'Draf hasil gagal dibuka.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }


  Widget? _bawah(Pesanan p) {
    final langkah = p.langkahBerikut;
    final Widget isi;
    if (langkah != null) {
      isi = FilledButton(
        onPressed: _mengirim ? null : () => _lanjut(p, langkah),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
        child: _mengirim
            ? const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: WijiColors.white,
                  semanticsLabel: 'Lagi ngirim',
                ),
              )
            : Text(langkah.label),
      );
    } else if (p.status == StatusPesanan.diproses) {
      isi = FilledButton(
        onPressed: _mengirim ? null : () => _bukaDraf(p),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
        child: Text(_mengirim ? 'Memuat…' : 'Isi hasil'),
      );
    } else {
      return null;
    }
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          WijiSpacing.lg,
          WijiSpacing.sm,
          WijiSpacing.lg,
          WijiSpacing.md,
        ),
        child: isi,
      ),
    );
  }
}

/// Alamat sama titik koordinat lahan, biar petugas tahu harus ke mana.
class _KartuLokasi extends StatelessWidget {
  const _KartuLokasi({required this.tugas});

  final Pesanan tugas;

  // Pakai koma desimal kayak penulisan angka di Indonesia.
  static String _koordinat(double nilai) =>
      nilai.toStringAsFixed(5).replaceAll('.', ',');

  @override
  Widget build(BuildContext context) {
    final p = tugas;
    final alamat = p.alamatLahan;
    final punyaTitik = p.latitude != null && p.longitude != null;
    return MergeSemantics(
      child: Container(
        decoration: WijiTheme.kartu.copyWith(
          borderRadius: const BorderRadius.all(Radius.circular(22)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: WijiColors.sand,
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
              child: const Icon(
                Icons.place_outlined,
                size: 20,
                color: WijiColors.clay,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alamat == null || alamat.isEmpty
                        ? 'Alamat belum diisi'
                        : alamat,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    punyaTitik
                        ? '${_koordinat(p.latitude!)} · ${_koordinat(p.longitude!)}'
                        : 'Titik lokasi belum ditandai',
                    style: const TextStyle(
                      color: WijiColors.inkSoft,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
