import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/hasil/screens/daftar_hasil_screen.dart';
import 'package:wiji_mobile/features/lahan/models/cuaca_iklim.dart';
import 'package:wiji_mobile/features/lahan/models/lahan.dart';
import 'package:wiji_mobile/features/lahan/screens/tambah_lahan_screen.dart';
import 'package:wiji_mobile/features/lahan/services/lahan_service.dart';
import 'package:wiji_mobile/features/lahan/widgets/arsipkan_lahan_sheet.dart';
import 'package:wiji_mobile/features/lahan/widgets/gambar_lahan.dart';
import 'package:wiji_mobile/features/lahan/widgets/lencana_status_lahan.dart';
import 'package:wiji_mobile/features/lahan/widgets/peta_lahan.dart';
import 'package:wiji_mobile/features/pemeriksaan/screens/form_pesanan_screen.dart';
import 'package:wiji_mobile/features/rekomendasi/screens/rekomendasi_screen.dart';

class DetailLahanScreen extends StatefulWidget {
  const DetailLahanScreen({super.key, required this.lahanId, this.service});

  final String lahanId;

  /// Bisa diisi server palsu pas test. Kalau kosong, pakai `ApiClient` dari sesi.
  final LahanService? service;

  @override
  State<DetailLahanScreen> createState() => _DetailLahanScreenState();
}

class _DetailLahanScreenState extends State<DetailLahanScreen> {
  late final LahanService _service;

  Lahan? _lahan;
  CuacaIklimLahan? _cuacaIklim;
  String? _error;
  String? _errorCuacaIklim;
  bool _memuatCuacaIklim = false;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? LahanService(api: context.read<Sesi>().api);
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _lahan = null;
      _cuacaIklim = null;
      _error = null;
      _errorCuacaIklim = null;
      _memuatCuacaIklim = false;
    });

    try {
      final data = await _service.detail(widget.lahanId);
      if (!mounted) return;
      setState(() => _lahan = data);
      await _muatCuacaIklim(data);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Detail lahan belum bisa dimuat. Coba lagi.');
    }
  }

  Future<void> _muatCuacaIklim(Lahan lahan) async {
    final latitude = lahan.latitude;
    final longitude = lahan.longitude;
    if (latitude == null || longitude == null) return;

    setState(() {
      _memuatCuacaIklim = true;
      _errorCuacaIklim = null;
    });
    try {
      final data = await _service.cuacaIklim(
        latitude: latitude,
        longitude: longitude,
      );
      if (!mounted) return;
      setState(() {
        _cuacaIklim = data;
        _memuatCuacaIklim = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _memuatCuacaIklim = false;
        _errorCuacaIklim = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _memuatCuacaIklim = false;
        _errorCuacaIklim = 'Data cuaca dan iklim belum bisa dimuat.';
      });
    }
  }

  Future<void> _konfirmasiArsip(Lahan lahan) async {
    final berhasil = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: WijiColors.paper,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => ArsipkanLahanSheet(
        lahan: lahan,
        onConfirm: () => _service.arsipkan(lahan.id),
      ),
    );

    if (berhasil == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _bukaEdit(Lahan lahan) async {
    final berhasil = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TambahLahanScreen(lahan: lahan, service: _service),
      ),
    );
    if (berhasil == true && mounted) await _muat();
  }

  Future<void> _konfirmasiHapus(Lahan lahan) async {
    if (lahan.status != StatusLahan.draf || !lahan.dapatDihapus) {
      _beriTahu('Hanya lahan draf tanpa riwayat yang bisa dihapus.');
      return;
    }

    final setuju = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus lahan?'),
        content: Text(
          'Lahan "${lahan.nama}" akan dihapus permanen dan tidak bisa dipulihkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (setuju != true) return;

    try {
      await _service.hapus(lahan.id);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) _beriTahu(error.message);
    } catch (_) {
      if (mounted) _beriTahu('Lahan belum bisa dihapus. Coba lagi.');
    }
  }

  Future<void> _konfirmasiPulihkan(Lahan lahan) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pulihkan lahan?'),
        content: Text('Lahan "${lahan.nama}" akan kembali ke daftar aktif.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Pulihkan'),
          ),
        ],
      ),
    );
    if (setuju != true) return;

    try {
      await _service.pulihkan(lahan.id);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) _beriTahu(error.message);
    } catch (_) {
      if (mounted) _beriTahu('Lahan belum bisa dipulihkan. Coba lagi.');
    }
  }

  void _beriTahu(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  void _bukaPeta(Lahan lahan) {
    final latitude = lahan.latitude;
    final longitude = lahan.longitude;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Lokasi lahan'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (latitude != null && longitude != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: PetaLahan(
                    mapKey: const Key('peta-detail-lahan'),
                    height: 220,
                    latitude: latitude,
                    longitude: longitude,
                  ),
                ),
                const SizedBox(height: WijiSpacing.sm),
              ] else
                const Padding(
                  padding: EdgeInsets.only(bottom: WijiSpacing.sm),
                  child: Text('Titik peta belum tersedia untuk lahan ini.'),
                ),
              Text(lahan.labelAlamat),
              const SizedBox(height: WijiSpacing.xs),
              Text(lahan.labelKoordinat),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _bukaPesanan(Lahan lahan) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => FormPesananScreen(lahanId: lahan.id)),
    );
  }

  void _bukaHasil() {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const DaftarHasilScreen()));
  }

  void _bukaRekomendasi() {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const RekomendasiScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final lahan = _lahan;
    return Scaffold(
      backgroundColor: WijiColors.paper,
      body: Column(
        children: [
          Expanded(child: _isi()),
          if (lahan != null && _error == null) _aksiBawah(lahan),
        ],
      ),
    );
  }

  Widget _isi() {
    final error = _error;
    if (error != null) {
      return SafeArea(
        child: ErrorView(message: error, onRetry: _muat),
      );
    }

    final lahan = _lahan;
    if (lahan == null) {
      return const SafeArea(
        child: LoadingView(message: 'Lagi ngambil detail lahan...'),
      );
    }

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _HeaderLahan(
          lahan: lahan,
          onPeta: () => _bukaPeta(lahan),
          onEdit: () => _bukaEdit(lahan),
          onDelete: () => _konfirmasiHapus(lahan),
        ),
        Transform.translate(
          offset: const Offset(0, -24),
          child: Container(
            decoration: const BoxDecoration(
              color: WijiColors.paper,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                WijiSpacing.lg,
                WijiSpacing.lg,
                WijiSpacing.lg,
                WijiSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _RingkasanLahan(lahan: lahan),
                  const SizedBox(height: WijiSpacing.lg),
                  _AksiModul(
                    onPesanan: () => _bukaPesanan(lahan),
                    onHasil: _bukaHasil,
                    onRekomendasi: _bukaRekomendasi,
                  ),
                  const SizedBox(height: WijiSpacing.lg),
                  _CuacaLahan(
                    data: _cuacaIklim,
                    memuat: _memuatCuacaIklim,
                    error: _errorCuacaIklim,
                    punyaKoordinat:
                        lahan.latitude != null && lahan.longitude != null,
                    onCobaLagi: () => _muatCuacaIklim(lahan),
                  ),
                  const Divider(height: WijiSpacing.lg),
                  _TentangLahan(lahan: lahan),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _aksiBawah(Lahan lahan) {
    return SafeArea(
      top: false,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: WijiColors.paper,
          border: Border(top: BorderSide(color: WijiColors.line)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            WijiSpacing.md,
            WijiSpacing.sm,
            WijiSpacing.md,
            WijiSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: lahan.diarsipkan
                      ? () => _konfirmasiPulihkan(lahan)
                      : () => _konfirmasiArsip(lahan),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  icon: Icon(
                    lahan.diarsipkan
                        ? Icons.unarchive_outlined
                        : Icons.archive_outlined,
                    size: 18,
                  ),
                  label: Text(lahan.diarsipkan ? 'Pulihkan' : 'Arsipkan'),
                ),
              ),
              const SizedBox(width: WijiSpacing.xs),
              TextButton.icon(
                onPressed: () => _konfirmasiHapus(lahan),
                style: TextButton.styleFrom(
                  foregroundColor: WijiColors.brick,
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Delete'),
              ),
              const SizedBox(width: WijiSpacing.xs),
              FilledButton.icon(
                onPressed: () => _bukaEdit(lahan),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderLahan extends StatelessWidget {
  const _HeaderLahan({
    required this.lahan,
    required this.onPeta,
    required this.onEdit,
    required this.onDelete,
  });

  final Lahan lahan;
  final VoidCallback onPeta;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + WijiSpacing.md;
    return SizedBox(
      height: 270,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GambarLahan(
            lahan: lahan,
            lebar: double.infinity,
            tinggi: 270,
            radius: 0,
            ukuranIkon: 64,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  WijiColors.forest.withValues(alpha: .4),
                  Colors.transparent,
                ],
                stops: const [0, .6],
              ),
            ),
          ),
          Positioned(
            top: top,
            left: WijiSpacing.md,
            child: IconButton.filled(
              onPressed: () => Navigator.of(context).maybePop(),
              tooltip: 'Kembali',
              style: IconButton.styleFrom(
                backgroundColor: WijiColors.white,
                foregroundColor: WijiColors.ink,
                fixedSize: const Size(44, 44),
              ),
              icon: const Icon(Icons.arrow_back, size: 20),
            ),
          ),
          Positioned(
            top: top,
            right: WijiSpacing.md,
            child: PopupMenuButton<String>(
              tooltip: 'Lainnya',
              onSelected: (aksi) => aksi == 'edit' ? onEdit() : onDelete(),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
              child: const CircleAvatar(
                radius: 22,
                backgroundColor: WijiColors.white,
                foregroundColor: WijiColors.ink,
                child: Icon(Icons.more_horiz),
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            right: WijiSpacing.md,
            child: Material(
              color: WijiColors.forest.withValues(alpha: .78),
              borderRadius: const BorderRadius.all(Radius.circular(24)),
              child: InkWell(
                onTap: onPeta,
                borderRadius: const BorderRadius.all(Radius.circular(24)),
                child: const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: WijiSpacing.md,
                    vertical: WijiSpacing.sm,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.map_outlined,
                        color: WijiColors.white,
                        size: 16,
                      ),
                      SizedBox(width: WijiSpacing.xs),
                      Text(
                        'Peta',
                        style: TextStyle(
                          color: WijiColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingkasanLahan extends StatelessWidget {
  const _RingkasanLahan({required this.lahan});

  final Lahan lahan;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${lahan.labelAlamat} · ${lahan.labelLuas}'.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: WijiColors.moss,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(width: WijiSpacing.sm),
            LencanaStatusLahan(status: lahan.status),
          ],
        ),
        const SizedBox(height: WijiSpacing.sm),
        Text(lahan.nama, style: WijiFont.display(26, tinggi: 1.15)),
      ],
    );
  }
}

class _AksiModul extends StatelessWidget {
  const _AksiModul({
    required this.onPesanan,
    required this.onHasil,
    required this.onRekomendasi,
  });

  final VoidCallback onPesanan;
  final VoidCallback onHasil;
  final VoidCallback onRekomendasi;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _AksiModulItem(
            label: 'Pesanan',
            icon: Icons.science_outlined,
            warna: WijiColors.sky,
            ikonWarna: WijiColors.skyDeep,
            onTap: onPesanan,
          ),
        ),
        Expanded(
          child: _AksiModulItem(
            label: 'Hasil tanah',
            icon: Icons.description_outlined,
            warna: WijiColors.sand,
            ikonWarna: WijiColors.clay,
            onTap: onHasil,
          ),
        ),
        Expanded(
          child: _AksiModulItem(
            label: 'Rekomendasi',
            icon: Icons.eco_outlined,
            warna: WijiColors.leaf,
            ikonWarna: WijiColors.mossDeep,
            onTap: onRekomendasi,
          ),
        ),
      ],
    );
  }
}

class _AksiModulItem extends StatelessWidget {
  const _AksiModulItem({
    required this.label,
    required this.icon,
    required this.warna,
    required this.ikonWarna,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color warna;
  final Color ikonWarna;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: WijiTheme.radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: WijiSpacing.xs),
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: warna,
                    borderRadius: const BorderRadius.all(Radius.circular(20)),
                  ),
                  child: Icon(icon, color: ikonWarna, size: 24),
                ),
                const SizedBox(height: WijiSpacing.xs),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CuacaLahan extends StatelessWidget {
  const _CuacaLahan({
    required this.data,
    required this.memuat,
    required this.error,
    required this.punyaKoordinat,
    required this.onCobaLagi,
  });

  final CuacaIklimLahan? data;
  final bool memuat;
  final String? error;
  final bool punyaKoordinat;
  final VoidCallback onCobaLagi;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: WijiColors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.wb_sunny_outlined, color: WijiColors.ink),
            ),
            const SizedBox(width: WijiSpacing.md),
            Text('Cuaca dan iklim', style: WijiFont.display(15)),
          ],
        ),
        const SizedBox(height: WijiSpacing.sm),
        if (memuat)
          const LinearProgressIndicator()
        else if (error != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                error!,
                style: const TextStyle(
                  color: WijiColors.inkSoft,
                  fontSize: 13,
                ),
              ),
              TextButton.icon(
                onPressed: onCobaLagi,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          )
        else if (!punyaKoordinat)
          const Text(
            'Pilih titik lokasi lahan untuk melihat data cuaca dan iklim.',
            style: TextStyle(color: WijiColors.inkSoft, fontSize: 13),
          )
        else if (data != null) ...[
          _DataCuaca(data: data!.cuaca),
          const Divider(height: WijiSpacing.lg),
          _DataIklim(data: data!.iklim),
        ],
      ],
    );
  }
}

class _DataCuaca extends StatelessWidget {
  const _DataCuaca({required this.data});

  final CuacaTerkini data;

  @override
  Widget build(BuildContext context) {
    final tersedia = data.status == 'available';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cuaca terkini · ${data.source}',
          style: const TextStyle(
            color: WijiColors.inkSoft,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: WijiSpacing.xs),
        if (!tersedia)
          Text(
            data.message,
            style: const TextStyle(color: WijiColors.inkSoft, fontSize: 13),
          )
        else ...[
          Text(
            data.description ?? 'Kondisi cuaca saat ini',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: WijiSpacing.xs),
          Wrap(
            spacing: WijiSpacing.md,
            runSpacing: WijiSpacing.xs,
            children: [
              _NilaiCuaca(
                label: 'Suhu',
                value: _formatNilai(data.temperature, data.temperatureUnit),
              ),
              _NilaiCuaca(
                label: 'Kelembapan',
                value: _formatNilai(data.humidity, data.humidityUnit),
              ),
              _NilaiCuaca(
                label: 'Hujan',
                value: _formatNilai(
                  data.precipitation,
                  data.precipitationUnit,
                ),
              ),
              _NilaiCuaca(
                label: 'Angin',
                value: _formatNilai(data.windSpeed, data.windSpeedUnit),
              ),
            ],
          ),
          if (data.time != null) ...[
            const SizedBox(height: WijiSpacing.xs),
            Text(
              'Pembaruan ${data.time}${data.timezone == null ? '' : ' · ${data.timezone}'}',
              style: const TextStyle(
                color: WijiColors.inkSoft,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _DataIklim extends StatelessWidget {
  const _DataIklim({required this.data});

  final IklimHistoris data;

  @override
  Widget build(BuildContext context) {
    final tersedia = data.status == 'available';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Iklim historis · ${data.source}',
          style: const TextStyle(
            color: WijiColors.inkSoft,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: WijiSpacing.xs),
        if (!tersedia)
          Text(
            data.message,
            style: const TextStyle(color: WijiColors.inkSoft, fontSize: 13),
          )
        else ...[
          _NilaiCuaca(
            label: 'Curah hujan 30 hari',
            value: _formatNilai(data.rainfall30d, data.rainfall30dUnit),
          ),
          const SizedBox(height: WijiSpacing.xs),
          _NilaiCuaca(
            label: 'Curah hujan 365 hari',
            value: _formatNilai(data.rainfallAnnual, data.rainfallAnnualUnit),
          ),
          if (data.latestDataDate != null) ...[
            const SizedBox(height: WijiSpacing.xs),
            Text(
              'Data terbaru ${data.latestDataDate}',
              style: const TextStyle(
                color: WijiColors.inkSoft,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _NilaiCuaca extends StatelessWidget {
  const _NilaiCuaca({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text('$label: $value', style: const TextStyle(fontSize: 13));
  }
}

String _formatNilai(double? nilai, String? satuan) {
  if (nilai == null) return 'Belum tersedia';
  final angka = nilai == nilai.roundToDouble()
      ? nilai.toStringAsFixed(0)
      : nilai.toStringAsFixed(1);
  return '${angka.replaceAll('.', ',')} ${satuan ?? ''}'.trim();
}

class _TentangLahan extends StatelessWidget {
  const _TentangLahan({required this.lahan});

  final Lahan lahan;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: WijiTheme.kartu,
      child: Padding(
        padding: const EdgeInsets.all(WijiSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'TENTANG LAHAN',
              style: TextStyle(
                color: WijiColors.inkSoft,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const Divider(height: WijiSpacing.md),
            _BarisDetail(label: 'Penggunaan', value: lahan.penggunaanLabel),
            const Divider(height: WijiSpacing.md),
            _BarisDetail(label: 'Kondisi umum', value: lahan.labelKondisi),
            const Divider(height: WijiSpacing.md),
            _BarisDetail(label: 'Tujuan pengelolaan', value: lahan.labelTujuan),
          ],
        ),
      ),
    );
  }
}

class _BarisDetail extends StatelessWidget {
  const _BarisDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WijiSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: WijiColors.inkSoft, fontSize: 13),
            ),
          ),
          const SizedBox(width: WijiSpacing.md),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
