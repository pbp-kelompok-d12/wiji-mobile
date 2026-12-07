import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/features/hasil/models/detail_hasil.dart';
import 'package:wiji_mobile/features/hasil/models/hasil_pemeriksaan.dart';
import 'package:wiji_mobile/features/hasil/services/hasil_service.dart';
import 'package:wiji_mobile/features/hasil/widgets/ringkasan_hasil.dart';
import 'package:wiji_mobile/features/home/menu.dart';
import 'package:wiji_mobile/features/home/widgets/module_scaffold.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/hasil/screens/form_hasil_mandiri_screen.dart';
import 'package:wiji_mobile/features/hasil/screens/kelola_unsur_hara_screen.dart';
import 'package:wiji_mobile/features/hasil/screens/kelola_kontaminan_screen.dart';
import 'package:wiji_mobile/core/utils/tanggal.dart';
import 'package:wiji_mobile/features/hasil/screens/lengkapi_draf_screen.dart';
import 'package:wiji_mobile/core/widgets/pilihan_segmen.dart';

class DaftarHasilScreen extends StatefulWidget {
  const DaftarHasilScreen({super.key});

  @override
  State<DaftarHasilScreen> createState() => _DaftarHasilScreenState();
}

class _DaftarHasilScreenState extends State<DaftarHasilScreen> {
  late final _service = HasilService(api: context.read<Sesi>().api);

  List<HasilPemeriksaan> _hasil = [];
  String? _lahanId;
  int? _hasilId;
  Future<DetailHasil>? _detail;
  bool _memuat = false;
  bool _tabAktif = false;
  bool _lihatFinal = false;
  bool _menghapus = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final aktif = TickerMode.valuesOf(context).enabled;
    final baruDibuka = aktif && !_tabAktif;
    _tabAktif = aktif;
    if (baruDibuka) _muat();
  }

  String _pesanError(Object error) {
    return error is ApiException
        ? error.message
        : 'Data belum bisa dimuat. Silakan coba lagi.';
  }

  Future<void> _muat({int? pilihId}) async {
    if (_memuat) return;
    final petugas = context.read<Sesi>().akun?.isPetugas ?? false;

    setState(() {
      _memuat = true;
      _error = null;
    });

    try {
      final data = await _service.daftar(asal: petugas ? 'wiji' : null);
      if (!mounted) return;

      setState(() {
        _hasil = data;
        _memuat = false;

        if (data.isEmpty || petugas) {
          _lahanId = null;
          _hasilId = null;
          _detail = null;
        } else {
          // API mengurutkan hasil dari tanggal pemeriksaan terbaru.
          final pertama = data.firstWhere(
            (hasil) => hasil.id == pilihId,
            orElse: () => data.first,
          );
          _lahanId = pertama.lahanId;
          _hasilId = pertama.id;
          _detail = _service.detail(pertama.id);
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _memuat = false;
        _error = _pesanError(error);
      });
    }
  }

  Future<void> _bukaFormMandiri({DetailHasil? detail}) async {
    final id = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) =>
            FormHasilMandiriScreen(service: _service, detailAwal: detail),
      ),
    );
    if (!mounted || id == null) return;
    await _muat(pilihId: id);
  }

  Future<void> _konfirmasiHapus(DetailHasil detail) async {
    if (_menghapus) return;

    final hasil = detail.hasil;
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus hasil mandiri?'),
        content: Text(
          'Hasil untuk ${hasil.namaLahanTampilan} '
          '(${_labelHasil(hasil)}) akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus hasil'),
          ),
        ],
      ),
    );

    if (!mounted || setuju != true || _menghapus) return;
    setState(() => _menghapus = true);

    try {
      await _service.hapusMandiri(hasil.id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Hasil mandiri dihapus.')));
      await _muat();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_pesanError(error))));
    } finally {
      if (mounted) setState(() => _menghapus = false);
    }
  }

  Future<void> _bukaUnsurHara(DetailHasil detail) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            KelolaUnsurHaraScreen(detail: detail, service: _service),
      ),
    );
    if (!mounted) return;
    await _muat(pilihId: detail.hasil.id);
  }

  Future<void> _bukaKontaminan(DetailHasil detail) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => KelolaKontaminanScreen(
          detail: detail,
          service: _service,
          bolehKelola: detail.bolehUbahMandiri,
        ),
      ),
    );
    if (!mounted) return;
    await _muat(pilihId: detail.hasil.id);
  }

  void _pilihLahan(String id) {
    if (_lahanId == id) return;

    final pertama = _hasil.firstWhere((hasil) => hasil.lahanId == id);

    setState(() {
      _lahanId = id;
      _hasilId = pertama.id;
      _detail = _service.detail(pertama.id);
    });
  }

  void _pilihHasil(int? id) {
    if (id == null || id == _hasilId) return;

    setState(() {
      _hasilId = id;
      _detail = _service.detail(id);
    });
  }

  String _labelHasil(HasilPemeriksaan hasil) {
    final tanggal = hasil.tanggalPemeriksaan;
    return '${tanggal.day}/${tanggal.month}/${tanggal.year}'
        ' · ${hasil.asalLabel} · ${hasil.statusHasilLabel}'
        ' · #${hasil.id}';
  }

  Widget _pesan(String pesan, {VoidCallback? cobaLagi}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.description_outlined,
              size: 44,
              color: WijiColors.moss,
            ),
            const SizedBox(height: 16),
            Text(pesan, textAlign: TextAlign.center),
            if (cobaLagi != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: cobaLagi, child: const Text('Coba lagi')),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pemilik = context.watch<Sesi>().akun?.isPemilik ?? false;
    final petugas = context.watch<Sesi>().akun?.isPetugas ?? false;

    return ModuleScaffold(
      menu: WijiMenu.hasil,
      aksen: petugas ? 'isianmu.' : null,
      actions: [
        if (pemilik)
          IconButton(
            tooltip: 'Tambah hasil mandiri',
            onPressed: _memuat ? null : _bukaFormMandiri,
            icon: const Icon(Icons.add),
          ),
        IconButton(
          tooltip: 'Muat ulang hasil',
          onPressed: _memuat ? null : _muat,
          icon: const Icon(Icons.refresh),
        ),
      ],
      body: petugas ? _isiPetugas() : _isiHalaman(),
    );
  }

  Future<void> _bukaHasilPetugas(HasilPemeriksaan hasil) async {
    final difinalkan = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            LengkapiDrafScreen(hasilId: hasil.id, service: _service),
      ),
    );
    if (!mounted) return;

    if (difinalkan == true) {
      setState(() => _lihatFinal = true);
    }
    await _muat();
  }

  Widget _isiPetugas() {
    if (_memuat) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _pesan(_error!, cobaLagi: _muat);
    }

    final draf = _hasil.where((hasil) => hasil.statusHasil == 'draf').toList();
    final finalisasi = _hasil
        .where((hasil) => hasil.statusHasil == 'final')
        .toList();
    final pilihan = _lihatFinal ? finalisasi : draf;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            PilihanSegmen<bool>(
              padding: EdgeInsets.zero,
              pilihan: [
                (false, 'Draf · ${draf.length}'),
                (true, 'Final · ${finalisasi.length}'),
              ],
              terpilih: _lihatFinal,
              onPilih: (lihatFinal) {
                setState(() => _lihatFinal = lihatFinal);
              },
            ),
            const SizedBox(height: 16),
            if (pilihan.isEmpty)
              _pesan(
                _lihatFinal ? 'Belum ada hasil final.' : 'Belum ada draf. Buka tugas Diproses untuk mengisi hasil.',
              ),
            for (final hasil in pilihan)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 4),
                leading: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: _lihatFinal ? WijiColors.leaf : WijiColors.sun,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.description_outlined,
                    color: _lihatFinal
                        ? WijiColors.mossDeep
                        : WijiColors.sunDeep,
                  ),
                ),
                title: Text(
                  hasil.namaLahanTampilan,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(tanggalPanjang(hasil.tanggalPemeriksaan)),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: ShapeDecoration(
                    color: _lihatFinal ? WijiColors.leaf : WijiColors.sun,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    hasil.statusHasilLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _lihatFinal
                          ? WijiColors.mossDeep
                          : WijiColors.sunDeep,
                    ),
                  ),
                ),
                onTap: () => _bukaHasilPetugas(hasil),
              ),
          ],
        ),
      ),
    );
  }

  Widget _isiHalaman() {
    if (_memuat) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return _pesan(_error!, cobaLagi: _muat);
    }

    if (_hasil.isEmpty) {
      return _pesan('Belum ada hasil pemeriksaan yang bisa ditampilkan. ');
    }

    final lahan = <String, String>{
      for (final hasil in _hasil) hasil.lahanId: hasil.namaLahanTampilan,
    };

    final riwayat = _hasil.where((hasil) => hasil.lahanId == _lahanId).toList();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final item in lahan.entries)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(item.value),
                        selected: _lahanId == item.key,
                        selectedColor: WijiColors.leaf,
                        onSelected: (_) => _pilihLahan(item.key),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Riwayat pemeriksaan',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButton<int>(
              value: _hasilId,
              isExpanded: true,
              items: [
                for (final hasil in riwayat)
                  DropdownMenuItem(
                    value: hasil.id,
                    child: Text(
                      _labelHasil(hasil),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: _pilihHasil,
            ),
            const SizedBox(height: 16),
            FutureBuilder<DetailHasil>(
              key: ValueKey(_hasilId),
              future: _detail,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  return _pesan(
                    _pesanError(snapshot.error!),
                    cobaLagi: () {
                      setState(() {
                        _detail = _service.detail(_hasilId!);
                      });
                    },
                  );
                }

                if (!snapshot.hasData) {
                  return _pesan('Detail hasil tidak tersedia.');
                }

                final detail = snapshot.data!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RingkasanHasil(detail: detail),
                    TextButton(
                      onPressed: _menghapus
                          ? null
                          : () => _bukaKontaminan(detail),
                      child: Text(
                        detail.bolehUbahMandiri
                            ? 'Kelola kontaminan'
                            : 'Lihat temuan kontaminan',
                      ),
                    ),

                    if (detail.bolehUbahMandiri) ...[
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          OutlinedButton(
                            onPressed: _menghapus
                                ? null
                                : () => _bukaUnsurHara(detail),
                            child: const Text('Kelola unsur hara'),
                          ),
                          OutlinedButton(
                            onPressed: _menghapus
                                ? null
                                : () => _bukaFormMandiri(detail: detail),
                            child: const Text('Ubah hasil'),
                          ),
                          TextButton(
                            onPressed: _menghapus
                                ? null
                                : () => _konfirmasiHapus(detail),
                            child: Text(
                              _menghapus ? 'Menghapus…' : 'Hapus hasil',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
