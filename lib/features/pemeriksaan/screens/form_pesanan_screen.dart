import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/utils/tanggal.dart';
import 'package:wiji_mobile/core/widgets/garis_progres.dart';
import 'package:wiji_mobile/core/widgets/judul_halaman.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/pemeriksaan/models/pesanan.dart';
import 'package:wiji_mobile/features/pemeriksaan/screens/detail_pesanan_screen.dart';
import 'package:wiji_mobile/features/pemeriksaan/services/pesanan_service.dart';
import 'package:wiji_mobile/features/pemeriksaan/widgets/isian_jadwal.dart';

/// Form pesan pemeriksaan tiga langkah: pilih lahan dan jenis, pilih jadwal,
/// terus cek ringkasan. Habis diajukan langsung pindah ke detail pesanannya.
class FormPesananScreen extends StatefulWidget {
  const FormPesananScreen({super.key, this.lahanId});

  /// Lahan yang langsung kepilih, misalnya kalau dibuka dari detail lahan.
  /// Diabaikan kalau lahannya belum bisa dipesan.
  final String? lahanId;

  /// Hasil tutup halaman kalau pemilik belum punya lahan dan mau ke tab Lahan.
  static const keLahan = 'ke-lahan';

  @override
  State<FormPesananScreen> createState() => _FormPesananScreenState();
}

class _FormPesananScreenState extends State<FormPesananScreen> {
  static const _totalLangkah = 3;

  /// Lebih dari ini, daftar lahan dikasih kolom cari dan lahan yang belum
  /// bisa dipesan dilipat biar pilihan jenis nggak kedorong jauh ke bawah.
  static const _batasLahan = 5;

  late final _service = PesananService(api: context.read<Sesi>().api);
  final _catatan = TextEditingController();

  int _langkah = 0;
  List<LahanPilihan>? _daftarLahan;
  List<JenisPemeriksaan>? _daftarJenis;
  String? _errorMuat;

  LahanPilihan? _lahan;
  JenisPemeriksaan? _jenis;
  DateTime? _tanggal;
  String _sesi = 'pagi';

  String _cariLahan = '';
  bool _bukaTerkunci = false;

  bool _mengirim = false;
  String? _errorKirim;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    setState(() => _errorMuat = null);
    try {
      // Future.wait nungguin dua-duanya, jadi error yang kedua nggak nyasar.
      final hasil = await Future.wait([
        _service.pilihanLahan(),
        _service.jenis(),
      ]);
      if (!mounted) return;
      final lahan = hasil[0] as List<LahanPilihan>;
      final jenis = hasil[1] as List<JenisPemeriksaan>;
      final bisa = lahan.where((l) => l.bisaDipesan).toList();
      setState(() {
        _daftarLahan = lahan;
        _daftarJenis = jenis;
        // Lahan dari luar (misalnya detail lahan) menang. Kalau nggak ada dan
        // cuma satu lahan yang bisa dipesan, yang itu langsung kepilih.
        _lahan ??=
            bisa.where((l) => l.id == widget.lahanId).firstOrNull ??
            (bisa.length == 1 ? bisa.single : null);
        _jenis ??= jenis.firstOrNull;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorMuat = e.message);
    }
  }

  bool get _bisaLanjut => switch (_langkah) {
    0 => _lahan != null && _jenis != null,
    1 => _tanggal != null,
    _ => !_mengirim,
  };

  void _mundur() {
    if (_mengirim) return;
    setState(() {
      _langkah--;
      _errorKirim = null;
    });
  }

  Future<void> _lanjut() async {
    if (_langkah < _totalLangkah - 1) {
      setState(() => _langkah++);
      return;
    }
    setState(() {
      _mengirim = true;
      _errorKirim = null;
    });
    try {
      final pesanan = await _service.pesan(
        lahanId: _lahan!.id,
        jenisId: _jenis!.id,
        tanggal: _tanggal!,
        sesi: _sesi,
        catatan: _catatan.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pesanan ${pesanan.kode} udah diajukan.')),
      );
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => DetailPesananScreen(id: pesanan.id, awal: pesanan),
        ),
        result: pesanan,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _mengirim = false;
        _errorKirim = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _langkah == 0 && !_mengirim,
      onPopInvokedWithResult: (sudahPop, _) {
        // Tombol kembali HP di langkah 2 dan 3 mundur satu langkah, bukan nutup form.
        if (!sudahPop && _langkah > 0) _mundur();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Kepala(
                langkah: _langkah,
                total: _totalLangkah,
                onTutup: () => Navigator.of(context).maybePop(),
              ),
              Expanded(child: _isi()),
            ],
          ),
        ),
        bottomNavigationBar: _tombol(),
      ),
    );
  }

  Widget? _tombol() {
    final lahan = _daftarLahan;
    if (lahan == null || lahan.isEmpty) return null;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          WijiSpacing.lg,
          WijiSpacing.sm,
          WijiSpacing.lg,
          WijiSpacing.md,
        ),
        child: _TombolLanjut(
          label: const [
            'Lanjut pilih jadwal',
            'Lanjut ke ringkasan',
            'Ajukan pesanan',
          ][_langkah],
          warna: _langkah == _totalLangkah - 1
              ? WijiColors.moss
              : WijiColors.forest,
          memuat: _mengirim,
          onPressed: _bisaLanjut ? _lanjut : null,
        ),
      ),
    );
  }

  Widget _isi() {
    final lahan = _daftarLahan;
    final jenis = _daftarJenis;
    if (lahan == null || jenis == null) {
      return _errorMuat == null
          ? const LoadingView(message: 'Lagi ngambil lahan kamu...')
          : ErrorView(message: _errorMuat!, onRetry: _muat);
    }
    if (lahan.isEmpty) {
      return EmptyView(
        icon: Icons.place_outlined,
        title: 'Belum ada lahan',
        message:
            'Tambahin lahan dulu di tab Lahan, lengkap sama titik lokasinya, '
            'baru bisa pesan pemeriksaan.',
        action: FilledButton(
          onPressed: () => Navigator.of(context).pop(FormPesananScreen.keLahan),
          child: const Text('Buka tab Lahan'),
        ),
      );
    }
    return switch (_langkah) {
      0 => _langkahLahan(lahan, jenis),
      1 => _langkahJadwal(),
      _ => _langkahRingkasan(),
    };
  }

  Widget _langkahLahan(List<LahanPilihan> lahan, List<JenisPemeriksaan> jenis) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        WijiSpacing.lg,
        30,
        WijiSpacing.lg,
        WijiSpacing.lg,
      ),
      children: [
        const _JudulLangkah('Lahan mana yang mau', 'diperiksa?'),
        const SizedBox(height: 18),
        ..._daftarPilihanLahan(lahan),
        const SizedBox(height: WijiSpacing.md),
        const JudulIsian('Jenis pemeriksaan'),
        const SizedBox(height: 10),
        for (final j in jenis) ...[
          _PilihanJenis(
            jenis: j,
            dipilih: _jenis?.id == j.id,
            onTap: () => setState(() => _jenis = j),
          ),
          const SizedBox(height: WijiSpacing.sm),
        ],
      ],
    );
  }

  /// Lahan yang bisa dipesan selalu di atas. Kalau lahannya banyak, muncul
  /// kolom cari dan lahan yang belum bisa dipesan dilipat jadi satu baris.
  List<Widget> _daftarPilihanLahan(List<LahanPilihan> lahan) {
    final banyak = lahan.length > _batasLahan;
    final cari = _cariLahan.trim().toLowerCase();
    bool cocok(LahanPilihan l) =>
        cari.isEmpty ||
        l.nama.toLowerCase().contains(cari) ||
        (l.alamat ?? '').toLowerCase().contains(cari);

    final bisa = lahan.where((l) => l.bisaDipesan && cocok(l)).toList();
    final terkunci = lahan.where((l) => !l.bisaDipesan && cocok(l)).toList();
    // Pas lagi nyari, lahan terkunci yang cocok langsung kelihatan plus alasannya.
    final tampilTerkunci = !banyak || cari.isNotEmpty || _bukaTerkunci;

    Widget kartu(LahanPilihan l) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _PilihanLahan(
        lahan: l,
        dipilih: _lahan?.id == l.id,
        onTap: () => setState(() => _lahan = l),
      ),
    );

    return [
      if (banyak) ...[
        TextField(
          onChanged: (v) => setState(() => _cariLahan = v),
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Cari nama atau alamat lahan',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 12),
      ],
      ...bisa.map(kartu),
      if (bisa.isEmpty && terkunci.isEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            'Nggak ada lahan yang cocok sama "${_cariLahan.trim()}".',
            style: const TextStyle(color: WijiColors.inkSoft),
          ),
        ),
      if (terkunci.isNotEmpty && banyak && cari.isEmpty)
        _LipatanTerkunci(
          jumlah: terkunci.length,
          terbuka: _bukaTerkunci,
          onTap: () => setState(() => _bukaTerkunci = !_bukaTerkunci),
        ),
      if (tampilTerkunci) ...terkunci.map(kartu),
    ];
  }

  Widget _langkahJadwal() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 30, 0, WijiSpacing.lg),
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: WijiSpacing.lg),
          child: _JudulLangkah('Kapan petugas', 'datang?'),
        ),
        const SizedBox(height: WijiSpacing.lg),
        PilihTanggal(
          terpilih: _tanggal,
          onPilih: (t) => setState(() => _tanggal = t),
          padding: const EdgeInsets.symmetric(horizontal: WijiSpacing.lg),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(WijiSpacing.lg, 8, WijiSpacing.lg, 0),
          child: Text(
            'Paling cepat besok, paling lambat $maksHariKeDepan hari lagi.',
            style: TextStyle(color: WijiColors.inkSoft, fontSize: 12.5),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(WijiSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PilihSesi(
                terpilih: _sesi,
                onPilih: (s) => setState(() => _sesi = s),
              ),
              const SizedBox(height: WijiSpacing.lg),
              // Labelnya di atas kolom kayak di desain, biar nggak kepotong di HP kecil.
              const JudulIsian('Catatan buat petugas (boleh kosong)'),
              const SizedBox(height: WijiSpacing.sm),
              TextField(
                controller: _catatan,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Misalnya patokan lokasi atau tempat parkir',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _langkahRingkasan() {
    final catatan = _catatan.text.trim();
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        WijiSpacing.lg,
        30,
        WijiSpacing.lg,
        WijiSpacing.lg,
      ),
      children: [
        const _JudulLangkah('Udah', 'pas?'),
        const SizedBox(height: 20),
        DecoratedBox(
          decoration: WijiTheme.kartu,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Column(
              children: [
                _BarisRingkas('Lahan', _lahan!.nama),
                _BarisRingkas('Jenis', _jenis!.nama),
                _BarisRingkas('Tanggal usulan', tanggalPanjang(_tanggal!)),
                _BarisRingkas('Sesi', labelSesi(_sesi)),
                _BarisRingkas(
                  'Catatan',
                  catatan.isEmpty ? '–' : catatan,
                  terakhir: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: WijiSpacing.md),
        const KotakCatatan(
          child: Text(
            'Admin bakal ngonfirmasi dan nugasin petugas. '
            'Kabarnya muncul di halaman Pesanan.',
          ),
        ),
        if (_errorKirim != null) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: KotakCatatan(
              ikon: Icons.error_outline,
              latar: WijiColors.brickBg,
              warna: WijiColors.brickDeep,
              child: Text(_errorKirim!),
            ),
          ),
        ],
      ],
    );
  }
}

/// Tombol tutup/kembali, tulisan "Langkah n dari 3", dan garis progres.
class _Kepala extends StatelessWidget {
  const _Kepala({
    required this.langkah,
    required this.total,
    required this.onTutup,
  });

  final int langkah;
  final int total;
  final VoidCallback onTutup;

  @override
  Widget build(BuildContext context) {
    final awal = langkah == 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Row(
        children: [
          IconButton.filled(
            // Di langkah pertama nutup form, setelahnya mundur satu langkah (lewat PopScope).
            onPressed: onTutup,
            tooltip: awal ? 'Tutup' : 'Kembali',
            style: IconButton.styleFrom(
              backgroundColor: WijiColors.white,
              foregroundColor: WijiColors.ink,
              fixedSize: const Size(44, 44),
            ),
            icon: Icon(awal ? Icons.close : Icons.arrow_back, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LabelKecil(
                  'Langkah ${langkah + 1} dari $total',
                  warna: WijiColors.inkSoft,
                ),
                const SizedBox(height: WijiSpacing.sm),
                ExcludeSemantics(
                  child: GarisProgres(
                    langkah: langkah + 1,
                    total: total,
                    warnaNyala: WijiColors.moss,
                    warnaSisa: WijiColors.line,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JudulLangkah extends StatelessWidget {
  const _JudulLangkah(this.judul, this.aksen);

  final String judul;
  final String aksen;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          text: '$judul ',
          children: [TextSpan(text: aksen, style: WijiFont.miring())],
        ),
        style: WijiFont.display(30, tinggi: 1.1),
      ),
    );
  }
}

/// Kartu lahan bentuk radio. Lahan yang belum bisa dipesan dibikin pudar
/// dan nunjukin alasannya.
class _PilihanLahan extends StatelessWidget {
  const _PilihanLahan({
    required this.lahan,
    required this.dipilih,
    required this.onTap,
  });

  final LahanPilihan lahan;
  final bool dipilih;
  final VoidCallback onTap;

  static String _luas(double luas) {
    final bulat = luas.roundToDouble() == luas;
    final angka = bulat
        ? luas.toInt().toString().replaceAllMapped(
            RegExp(r'\B(?=(\d{3})+(?!\d))'),
            (_) => '.',
          )
        : luas.toStringAsFixed(1).replaceAll('.', ',');
    return '$angka m²';
  }

  @override
  Widget build(BuildContext context) {
    final bisa = lahan.bisaDipesan;
    final keterangan = bisa
        ? [
            if (lahan.alamat != null && lahan.alamat!.isNotEmpty) lahan.alamat!,
            if (lahan.luasM2 != null) _luas(lahan.luasM2!),
          ].join(' · ')
        : lahan.alasan ?? 'Belum bisa dipesan';

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: dipilih,
      enabled: bisa,
      label: '${lahan.nama}, $keterangan',
      child: ExcludeSemantics(
        child: Material(
          color: bisa ? WijiColors.white : WijiColors.paperDim,
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(Radius.circular(18)),
            side: dipilih
                ? const BorderSide(color: WijiColors.moss, width: 2)
                : BorderSide.none,
          ),
          child: InkWell(
            onTap: bisa ? onTap : null,
            borderRadius: const BorderRadius.all(Radius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: bisa ? WijiColors.sand : WijiColors.skeleton,
                      borderRadius: const BorderRadius.all(Radius.circular(16)),
                    ),
                    child: Icon(
                      Icons.place_outlined,
                      size: 22,
                      color: bisa ? WijiColors.clay : WijiColors.inkFaint,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lahan.nama,
                          style: TextStyle(
                            color: bisa ? WijiColors.ink : WijiColors.inkFaint,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (keterangan.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            keterangan,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: bisa
                                  ? WijiColors.inkSoft
                                  : WijiColors.inkFaint,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: dipilih
                          ? Border.all(color: WijiColors.moss, width: 7)
                          : Border.all(color: WijiColors.stone, width: 2),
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

/// Baris "N lahan belum bisa dipesan" yang bisa dibuka-tutup.
class _LipatanTerkunci extends StatelessWidget {
  const _LipatanTerkunci({
    required this.jumlah,
    required this.terbuka,
    required this.onTap,
  });

  final int jumlah;
  final bool terbuka;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        expanded: terbuka,
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '$jumlah lahan belum bisa dipesan',
                    style: const TextStyle(
                      color: WijiColors.inkSoft,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  terbuka ? Icons.expand_less : Icons.expand_more,
                  color: WijiColors.inkSoft,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu jenis pemeriksaan. Yang kepilih jadi hijau gelap kayak di desain.
class _PilihanJenis extends StatelessWidget {
  const _PilihanJenis({
    required this.jenis,
    required this.dipilih,
    required this.onTap,
  });

  final JenisPemeriksaan jenis;
  final bool dipilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: dipilih,
      label: '${jenis.nama}, ${jenis.deskripsi}',
      child: ExcludeSemantics(
        child: Material(
          color: dipilih ? WijiColors.forest : WijiColors.white,
          borderRadius: const BorderRadius.all(Radius.circular(18)),
          child: InkWell(
            onTap: onTap,
            borderRadius: const BorderRadius.all(Radius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    jenis.nama,
                    style: TextStyle(
                      color: dipilih ? WijiColors.white : WijiColors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (jenis.deskripsi.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      jenis.deskripsi,
                      style: TextStyle(
                        color: dipilih ? WijiColors.mint : WijiColors.inkSoft,
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarisRingkas extends StatelessWidget {
  const _BarisRingkas(this.judul, this.isi, {this.terakhir = false});

  final String judul;
  final String isi;
  final bool terakhir;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: terakhir
            ? null
            : const BoxDecoration(
                border: Border(bottom: BorderSide(color: WijiColors.line)),
              ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              judul,
              style: const TextStyle(color: WijiColors.inkSoft, fontSize: 14.5),
            ),
            const SizedBox(width: WijiSpacing.md),
            Expanded(
              child: Text(
                isi,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol pil besar dengan bulatan panah di kiri, kayak di desain form pesan.
class _TombolLanjut extends StatelessWidget {
  const _TombolLanjut({
    required this.label,
    required this.warna,
    required this.onPressed,
    this.memuat = false,
  });

  final String label;
  final Color warna;
  final VoidCallback? onPressed;
  final bool memuat;

  @override
  Widget build(BuildContext context) {
    final aktif = onPressed != null;
    return Semantics(
      button: true,
      enabled: aktif,
      label: label,
      child: ExcludeSemantics(
        child: Material(
          color: aktif || memuat ? warna : warna.withValues(alpha: .35),
          shape: const StadiumBorder(),
          child: InkWell(
            onTap: onPressed,
            customBorder: const StadiumBorder(),
            child: SizedBox(
              height: 56,
              child: Row(
                children: [
                  const SizedBox(width: WijiSpacing.sm),
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: WijiColors.leaf,
                    child: memuat
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: WijiColors.forest,
                            ),
                          )
                        : const Icon(
                            Icons.chevron_right,
                            size: 22,
                            color: WijiColors.forest,
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: WijiColors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: WijiSpacing.md),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
