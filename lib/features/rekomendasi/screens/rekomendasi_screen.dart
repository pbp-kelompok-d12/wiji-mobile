import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/hasil/models/hasil_pemeriksaan.dart';
import 'package:wiji_mobile/features/hasil/services/hasil_service.dart';
import 'package:wiji_mobile/features/home/menu.dart';
import 'package:wiji_mobile/features/home/screens/shell_utama.dart';
import 'package:wiji_mobile/features/home/tab_utama.dart';
import 'package:wiji_mobile/features/home/widgets/module_scaffold.dart';
import 'package:wiji_mobile/features/lahan/models/lahan.dart';
import 'package:wiji_mobile/features/lahan/services/lahan_service.dart';
import 'package:wiji_mobile/features/rekomendasi/models/rekomendasi_data.dart';
import 'package:wiji_mobile/features/rekomendasi/screens/lihat_hasil_pemeriksaan_screen.dart';
import 'package:wiji_mobile/features/rekomendasi/screens/simpan_rencana_sheet.dart';
import 'package:wiji_mobile/features/rekomendasi/services/rekomendasi_service.dart';

class RekomendasiScreen extends StatefulWidget {
  const RekomendasiScreen({
    super.key,
    this.rekomendasiService,
    this.lahanService,
    this.hasilService,
  });

  final RekomendasiService? rekomendasiService;
  final LahanService? lahanService;
  final HasilService? hasilService;

  @override
  State<RekomendasiScreen> createState() => _RekomendasiScreenState();
}

class _RekomendasiScreenState extends State<RekomendasiScreen> {
  late final RekomendasiService _rekomendasiService;
  late final LahanService _lahanService;
  late final HasilService _hasilService;

  List<Lahan> _lahan = [];
  List<TujuanPengelolaan> _tujuan = [];
  List<HasilPemeriksaan> _hasil = [];
  String? _lahanId;
  int? _tujuanId;
  int? _hasilId;
  HasilRekomendasi? _rekomendasi;
  bool _memuat = true;
  bool _memuatHasil = false;
  bool _menghitung = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final api = context.read<Sesi>().api;
    _rekomendasiService =
        widget.rekomendasiService ?? RekomendasiService(api: api);
    _lahanService = widget.lahanService ?? LahanService(api: api);
    _hasilService = widget.hasilService ?? HasilService(api: api);
    WidgetsBinding.instance.addPostFrameCallback((_) => _muatPilihan());
  }

  Future<void> _muatPilihan() async {
    if (!mounted) return;
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final lahan = await _lahanService.daftar();
      final tujuan = await _lahanService.tujuanPengelolaan();
      if (!mounted) return;
      final lahanPilihan = lahan.any((item) => item.id == _lahanId)
          ? _lahanId
          : (lahan.isEmpty ? null : lahan.first.id);
      final tujuanPilihan = tujuan.any((item) => item.id == _tujuanId)
          ? _tujuanId
          : (tujuan.isEmpty ? null : tujuan.first.id);
      setState(() {
        _lahan = lahan;
        _tujuan = tujuan;
        _lahanId = lahanPilihan;
        _tujuanId = tujuanPilihan;
        _memuat = false;
      });
      if (_lahanId != null) await _muatHasil(_lahanId!);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _memuat = false;
        _error = _pesanError(error);
      });
    }
  }

  String _pesanError(Object error) => error is ApiException
      ? error.message
      : 'Pilihan rekomendasi belum bisa dimuat. Coba lagi.';

  Future<void> _muatHasil(String lahanId) async {
    setState(() {
      _memuatHasil = true;
      _hasilId = null;
      _hasil = [];
      _rekomendasi = null;
      _error = null;
    });
    try {
      final data = await _hasilService.daftar(lahanId: lahanId);
      final finalisasi = data
          .where((item) => item.statusHasil == 'final')
          .toList();
      if (!mounted) return;
      setState(() {
        _hasil = finalisasi;
        _hasilId = finalisasi.isEmpty ? null : finalisasi.first.id;
        _memuatHasil = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _memuatHasil = false;
        _error = _pesanError(error);
      });
    }
  }

  Future<void> _pilihLahan(String? id) async {
    if (id == null || id == _lahanId) return;
    setState(() {
      _lahanId = id;
      _error = null;
    });
    await _muatHasil(id);
  }

  Future<void> _hitung() async {
    final lahanId = _lahanId;
    final hasilId = _hasilId;
    final tujuanId = _tujuanId;
    if (lahanId == null || hasilId == null || tujuanId == null) return;

    setState(() {
      _menghitung = true;
      _error = null;
      _rekomendasi = null;
    });
    try {
      final hasil = await _rekomendasiService.hitung(
        lahanId: lahanId,
        hasilId: hasilId,
        tujuanId: tujuanId,
      );
      if (!mounted) return;
      setState(() {
        _rekomendasi = hasil;
        _menghitung = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _menghitung = false;
        _error = _pesanError(error);
      });
    }
  }

  Future<void> _simpan(KandidatRekomendasi kandidat) async {
    final rekomendasi = _rekomendasi;
    if (rekomendasi == null || rekomendasi.risikoTinggi) return;
    final lahan = _lahan.firstWhere((item) => item.id == rekomendasi.lahanId);
    final rencana = await showModalBottomSheet<RencanaTanam>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SimpanRencanaSheet(
        service: _rekomendasiService,
        rekomendasi: rekomendasi,
        kandidat: kandidat,
        maksimumLuasM2: lahan.luasM2,
      ),
    );
    if (!mounted || rencana == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Rencana ${rencana.tanaman.nama} tersimpan.')),
    );
  }

  Future<void> _lihatHasil(int hasilId) => Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) =>
          LihatHasilPemeriksaanScreen(hasilId: hasilId, service: _hasilService),
    ),
  );

  void _bukaLahan() => ShellUtama.pindahKe(context, TabUtama.lahan);
  void _bukaHasilTab() => ShellUtama.pindahKe(context, TabUtama.hasil);

  @override
  Widget build(BuildContext context) {
    return ModuleScaffold(
      menu: WijiMenu.rekomendasi,
      actions: [
        IconButton(
          tooltip: 'Muat ulang pilihan',
          onPressed: _memuat || _menghitung ? null : _muatPilihan,
          icon: const Icon(Icons.refresh),
        ),
      ],
      body: _isiHalaman(),
    );
  }

  Widget _isiHalaman() {
    if (_memuat) return const LoadingView(message: 'Memuat lahan dan tujuan…');
    if (_error != null && _lahan.isEmpty) {
      return ErrorView(message: _error!, onRetry: _muatPilihan);
    }
    if (_lahan.isEmpty) {
      return EmptyView(
        icon: Icons.place_outlined,
        title: 'Belum ada lahan aktif',
        message:
            'Tambahkan lahan terlebih dahulu untuk mencari tanaman yang cocok.',
        action: FilledButton.icon(
          onPressed: _bukaLahan,
          icon: const Icon(Icons.add_location_alt_outlined),
          label: const Text('Buka lahan'),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        Text('Mulai dari kondisi tanah dan tujuan pengelolaanmu.'),
        const SizedBox(height: WijiSpacing.md),
        _pilihanLahan(),
        const SizedBox(height: WijiSpacing.md),
        _pilihanTujuan(),
        const SizedBox(height: WijiSpacing.md),
        _pilihanHasil(),
        const SizedBox(height: WijiSpacing.md),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _bisaHitung && !_menghitung ? _hitung : null,
            icon: _menghitung
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome_outlined),
            label: Text(
              _menghitung ? 'Mencari tanaman…' : 'Tampilkan rekomendasi',
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: WijiSpacing.md),
          _errorCard(_error!),
        ],
        if (_rekomendasi case final hasil?) ...[
          const SizedBox(height: WijiSpacing.lg),
          if (hasil.risikoTinggi)
            _kartuRisiko(hasil)
          else
            _hasilRekomendasi(hasil),
        ],
      ],
    );
  }

  bool get _bisaHitung =>
      _lahanId != null && _tujuanId != null && _hasilId != null;

  Widget _pilihanLahan() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _LabelForm('Pilih lahan'),
      DropdownButtonFormField<String>(
        initialValue: _lahanId,
        isExpanded: true,
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.place_outlined),
        ),
        items: [
          for (final item in _lahan)
            DropdownMenuItem(value: item.id, child: Text(item.nama)),
        ],
        onChanged: _pilihLahan,
      ),
    ],
  );

  Widget _pilihanTujuan() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _LabelForm('Tujuan pengelolaan'),
      DropdownButtonFormField<int>(
        initialValue: _tujuanId,
        isExpanded: true,
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.track_changes_outlined),
        ),
        items: [
          for (final item in _tujuan)
            if (item.id != null)
              DropdownMenuItem(value: item.id, child: Text(item.nama)),
        ],
        onChanged: (id) => setState(() {
          _tujuanId = id;
          _rekomendasi = null;
        }),
      ),
    ],
  );

  Widget _pilihanHasil() {
    if (_memuatHasil) {
      return const LinearProgressIndicator();
    }
    if (_hasil.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(WijiSpacing.md),
        decoration: BoxDecoration(
          color: WijiColors.sun,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Perlu hasil pemeriksaan final',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: WijiSpacing.xs),
            const Text(
              'Rekomendasi memakai hasil final untuk lahan yang dipilih. '
              'Data kontaminan yang belum diketahui tidak dianggap aman.',
            ),
            TextButton.icon(
              onPressed: _bukaHasilTab,
              icon: const Icon(Icons.science_outlined),
              label: const Text('Lihat hasil pemeriksaan'),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _LabelForm('Hasil pemeriksaan final'),
        DropdownButtonFormField<int>(
          initialValue: _hasilId,
          isExpanded: true,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.description_outlined),
          ),
          items: [
            for (final item in _hasil)
              DropdownMenuItem(
                value: item.id,
                child: Text(
                  '${item.tanggalPemeriksaan.day}/'
                  '${item.tanggalPemeriksaan.month}/'
                  '${item.tanggalPemeriksaan.year} · ${item.asalLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (id) => setState(() {
            _hasilId = id;
            _rekomendasi = null;
          }),
        ),
      ],
    );
  }

  Widget _hasilRekomendasi(HasilRekomendasi hasil) {
    if (hasil.kandidat.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const EmptyView(
            icon: Icons.eco_outlined,
            title: 'Belum ada tanaman yang cocok',
            message: 'Periksa kembali tujuan dan data tanaman yang tersedia.',
          ),
          if (hasil.diblokir.isNotEmpty) _tanamanDiblokir(hasil),
        ],
      );
    }

    final terbaik = hasil.kandidat.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${hasil.namaLahan} · ${hasil.namaTujuan}',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: WijiColors.inkSoft,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: WijiSpacing.sm),
        _kartuKandidat(terbaik, terbaik: true),
        const SizedBox(height: WijiSpacing.lg),
        const Text(
          'Pilihan lain',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: WijiSpacing.sm),
        for (final kandidat in hasil.kandidat.skip(1)) ...[
          _kartuAlternatif(kandidat),
          const SizedBox(height: WijiSpacing.sm),
        ],
        if (hasil.diblokir.isNotEmpty) ...[
          const SizedBox(height: WijiSpacing.md),
          _tanamanDiblokir(hasil),
        ],
      ],
    );
  }

  Widget _kartuKandidat(KandidatRekomendasi kandidat, {bool terbaik = false}) {
    return Container(
      padding: const EdgeInsets.all(WijiSpacing.md),
      decoration: BoxDecoration(
        color: WijiColors.leaf,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LencanaSkor(skor: kandidat.skor),
              const SizedBox(width: WijiSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      terbaik ? 'PALING COCOK' : 'ALTERNATIF',
                      style: const TextStyle(
                        fontSize: 10,
                        letterSpacing: .7,
                        fontWeight: FontWeight.w800,
                        color: WijiColors.mossDeep,
                      ),
                    ),
                    Text(kandidat.tanaman.nama, style: WijiFont.display(20)),
                    if (kandidat.tanaman.namaLatin.isNotEmpty)
                      Text(
                        kandidat.tanaman.namaLatin,
                        style: WijiFont.miring(warna: WijiColors.inkSoft),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (kandidat.tanaman.fungsi.isNotEmpty) ...[
            const SizedBox(height: WijiSpacing.sm),
            Text(kandidat.tanaman.fungsi),
          ],
          const SizedBox(height: WijiSpacing.sm),
          for (final alasan in kandidat.alasan.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle_outline, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(alasan, style: const TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: WijiSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _simpan(kandidat),
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Simpan jadi rencana'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuAlternatif(KandidatRekomendasi kandidat) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: WijiSpacing.md,
        vertical: WijiSpacing.xs,
      ),
      leading: _LencanaSkor(skor: kandidat.skor, kecil: true),
      title: Text(
        kandidat.tanaman.nama,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        kandidat.tanaman.namaLatin.isEmpty
            ? kandidat.tanaman.fungsi
            : kandidat.tanaman.namaLatin,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _simpan(kandidat),
    ),
  );

  Widget _tanamanDiblokir(HasilRekomendasi hasil) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    leading: const Icon(Icons.info_outline, color: WijiColors.inkSoft),
    title: const Text('Tanaman yang tidak ditampilkan'),
    subtitle: Text('${hasil.diblokir.length} tanaman perlu ditinjau'),
    children: [
      for (final item in hasil.diblokir)
        ListTile(title: Text(item.tanaman.nama), subtitle: Text(item.alasan)),
    ],
  );

  Widget _kartuRisiko(HasilRekomendasi hasil) => Container(
    padding: const EdgeInsets.all(WijiSpacing.md),
    decoration: BoxDecoration(
      color: WijiColors.brickBg,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.warning_amber_rounded,
          color: WijiColors.brick,
          size: 30,
        ),
        const SizedBox(height: WijiSpacing.sm),
        Text(
          'Ada kontaminan di tanahnya',
          style: WijiFont.display(20, warna: WijiColors.brickDeep),
        ),
        const SizedBox(height: WijiSpacing.xs),
        Text(hasil.ringkasanRisiko),
        const SizedBox(height: WijiSpacing.sm),
        Text(hasil.alasanRisiko),
        if (hasil.sumberRisiko.isNotEmpty) ...[
          const SizedBox(height: WijiSpacing.xs),
          Text(
            'Sumber pemeriksaan: ${hasil.sumberRisiko}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: WijiSpacing.md),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: WijiColors.brickDeep,
            ),
            onPressed: () => _lihatHasil(hasil.hasilId),
            icon: const Icon(Icons.description_outlined),
            label: const Text('Lihat hasil pemeriksaan'),
          ),
        ),
      ],
    ),
  );

  Widget _errorCard(String message) => Container(
    padding: const EdgeInsets.all(WijiSpacing.md),
    decoration: BoxDecoration(
      color: WijiColors.brickBg,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        const Icon(Icons.error_outline, color: WijiColors.brick),
        const SizedBox(width: WijiSpacing.sm),
        Expanded(child: Text(message)),
      ],
    ),
  );
}

class _LabelForm extends StatelessWidget {
  const _LabelForm(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: WijiSpacing.xs),
    child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
  );
}

class _LencanaSkor extends StatelessWidget {
  const _LencanaSkor({required this.skor, this.kecil = false});

  final int skor;
  final bool kecil;

  @override
  Widget build(BuildContext context) => Container(
    width: kecil ? 42 : 50,
    height: kecil ? 42 : 50,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: WijiColors.white,
      shape: BoxShape.circle,
      border: Border.all(color: WijiColors.moss, width: 2),
    ),
    child: Text(
      '$skor',
      style: TextStyle(
        color: WijiColors.mossDeep,
        fontSize: kecil ? 14 : 18,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}
