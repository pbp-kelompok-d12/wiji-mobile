import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wiji_mobile/core/api/api_client.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/widgets/pilihan_segmen.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/auth/sesi.dart';
import 'package:wiji_mobile/features/home/menu.dart';
import 'package:wiji_mobile/features/home/widgets/module_scaffold.dart';
import 'package:wiji_mobile/features/lahan/models/lahan.dart';
import 'package:wiji_mobile/features/lahan/screens/detail_lahan_screen.dart';
import 'package:wiji_mobile/features/lahan/screens/tambah_lahan_screen.dart';
import 'package:wiji_mobile/features/lahan/services/lahan_service.dart';
import 'package:wiji_mobile/features/lahan/widgets/gambar_lahan.dart';
import 'package:wiji_mobile/features/lahan/widgets/lencana_status_lahan.dart';

enum _BagianLahan { aktif, arsip }

class DaftarLahanScreen extends StatefulWidget {
  const DaftarLahanScreen({super.key, this.service});

  /// Bisa diisi server palsu pas test. Kalau kosong, pakai `ApiClient` dari sesi.
  final LahanService? service;

  @override
  State<DaftarLahanScreen> createState() => _DaftarLahanScreenState();
}

class _DaftarLahanScreenState extends State<DaftarLahanScreen> {
  late final LahanService _service;
  late final PageController _pageController;
  final _pencarian = TextEditingController();

  _BagianLahan _bagian = _BagianLahan.aktif;

  List<Lahan>? _aktif;
  List<Lahan>? _arsip;
  String? _errorAktif;
  String? _errorArsip;
  String _kataKunci = '';

  Timer? _timerCari;
  int _versiAktif = 0;
  int _versiArsip = 0;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? LahanService(api: context.read<Sesi>().api);
    _pageController = PageController();
    _muat(_BagianLahan.aktif);
  }

  @override
  void dispose() {
    _timerCari?.cancel();
    _pencarian.dispose();
    _pageController.dispose();
    super.dispose();
  }

  String _pesanError(Object error) {
    return error is ApiException
        ? error.message
        : 'Data lahan belum bisa dimuat. Coba lagi.';
  }

  Future<void> _muat(_BagianLahan bagian) async {
    final versi = bagian == _BagianLahan.aktif ? ++_versiAktif : ++_versiArsip;

    setState(() {
      if (bagian == _BagianLahan.aktif) {
        _aktif = null;
        _errorAktif = null;
      } else {
        _arsip = null;
        _errorArsip = null;
      }
    });

    try {
      final data = await _service.daftar(
        arsip: bagian == _BagianLahan.arsip,
        q: _kataKunci,
      );
      if (!mounted) return;

      final masihTerbaru = bagian == _BagianLahan.aktif
          ? versi == _versiAktif
          : versi == _versiArsip;
      if (!masihTerbaru) return;

      setState(() {
        if (bagian == _BagianLahan.aktif) {
          _aktif = data;
        } else {
          _arsip = data;
        }
      });
    } catch (error) {
      if (!mounted) return;

      final masihTerbaru = bagian == _BagianLahan.aktif
          ? versi == _versiAktif
          : versi == _versiArsip;
      if (!masihTerbaru) return;

      setState(() {
        if (bagian == _BagianLahan.aktif) {
          _errorAktif = _pesanError(error);
        } else {
          _errorArsip = _pesanError(error);
        }
      });
    }
  }

  void _cariLahan(String value) {
    final kataKunci = value.trim();
    if (kataKunci == _kataKunci) return;

    setState(() {
      _kataKunci = kataKunci;
      _aktif = null;
      _arsip = null;
      _errorAktif = null;
      _errorArsip = null;
    });
    _muat(_bagian);
  }

  void _onCariBerubah(String value) {
    _timerCari?.cancel();

    // Kalau kolomnya dikosongin, langsung muat ulang tanpa nunggu debounce.
    if (value.trim().isEmpty) {
      _cariLahan('');
      return;
    }

    _timerCari = Timer(
      const Duration(milliseconds: 400),
      () => _cariLahan(value),
    );
  }

  void _kirimCari(String value) {
    _timerCari?.cancel();
    _cariLahan(value);
  }

  void _pilihBagian(_BagianLahan bagian) {
    if (bagian == _bagian) return;
    setState(() => _bagian = bagian);
    _pageController.animateToPage(
      bagian.index,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  void _halamanBerubah(int index) {
    final bagian = _BagianLahan.values[index];
    if (bagian != _bagian) {
      setState(() => _bagian = bagian);
    }

    final data = bagian == _BagianLahan.aktif ? _aktif : _arsip;
    if (data == null) _muat(bagian);
  }

  Future<void> _bukaDetail(Lahan lahan) async {
    final berubah = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DetailLahanScreen(lahanId: lahan.id, service: _service),
      ),
    );
    if (!mounted) return;
    if (berubah == true) {
      await Future.wait([_muat(_BagianLahan.aktif), _muat(_BagianLahan.arsip)]);
    } else {
      await _muat(_bagian);
    }
  }

  Future<void> _bukaTambah() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => TambahLahanScreen(service: _service)),
    );
    if (mounted) _muat(_bagian);
  }

  @override
  Widget build(BuildContext context) {
    final jumlahAktif = _aktif?.length;
    return ModuleScaffold(
      menu: WijiMenu.lahan,
      actions: [
        IconButton.filled(
          onPressed: _bukaTambah,
          tooltip: 'Tambah lahan',
          style: IconButton.styleFrom(
            backgroundColor: WijiColors.forest,
            foregroundColor: WijiColors.white,
            fixedSize: const Size(48, 48),
          ),
          icon: const Icon(Icons.add, size: 24),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              WijiSpacing.lg,
              WijiSpacing.sm,
              WijiSpacing.lg,
              0,
            ),
            child: TextField(
              controller: _pencarian,
              textInputAction: TextInputAction.search,
              onChanged: _onCariBerubah,
              onSubmitted: _kirimCari,
              decoration: const InputDecoration(
                hintText: 'Cari nama atau alamat lahan',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
            ),
          ),
          PilihanSegmen<_BagianLahan>(
            pilihan: [
              (
                _BagianLahan.aktif,
                jumlahAktif == null ? 'Aktif' : 'Aktif · $jumlahAktif',
              ),
              (
                _BagianLahan.arsip,
                _arsip == null ? 'Arsip' : 'Arsip · ${_arsip!.length}',
              ),
            ],
            terpilih: _bagian,
            onPilih: _pilihBagian,
            padding: const EdgeInsets.fromLTRB(
              WijiSpacing.lg,
              WijiSpacing.md,
              WijiSpacing.lg,
              WijiSpacing.md,
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: _halamanBerubah,
              children: [
                _isiDaftar(_BagianLahan.aktif),
                _isiDaftar(_BagianLahan.arsip),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _isiDaftar(_BagianLahan bagian) {
    final diarsipkan = bagian == _BagianLahan.arsip;
    final data = diarsipkan ? _arsip : _aktif;
    final error = diarsipkan ? _errorArsip : _errorAktif;

    if (error != null) {
      return ErrorView(message: error, onRetry: () => _muat(bagian));
    }

    if (data == null) {
      return const LoadingView(message: 'Lagi ngambil lahan...');
    }

    if (data.isEmpty) {
      if (diarsipkan) {
        return const EmptyView(
          icon: Icons.archive_outlined,
          title: 'Arsip masih kosong',
          message: 'Lahan yang diarsipkan akan muncul di sini.',
        );
      }

      if (_kataKunci.isNotEmpty) {
        return EmptyView(
          icon: Icons.search_off,
          title: 'Lahan nggak ditemukan',
          message: 'Coba kata kunci lain atau hapus pencarian.',
          action: OutlinedButton(
            onPressed: () {
              _pencarian.clear();
              _cariLahan('');
            },
            child: const Text('Hapus pencarian'),
          ),
        );
      }

      return EmptyView(
        icon: WijiMenu.lahan.icon,
        title: 'Belum ada lahan',
        message: 'Tambahkan lahan pertamamu untuk mulai mengelolanya.',
        action: FilledButton.icon(
          onPressed: _bukaTambah,
          icon: const Icon(Icons.add),
          label: const Text('Tambah lahan'),
        ),
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        WijiSpacing.lg,
        0,
        WijiSpacing.lg,
        WijiSpacing.lg,
      ),
      itemCount: data.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = data[index];
        return _BarisLahan(lahan: item, onTap: () => _bukaDetail(item));
      },
    );
  }
}

class _BarisLahan extends StatelessWidget {
  const _BarisLahan({required this.lahan, required this.onTap});

  final Lahan lahan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${lahan.nama}, ${lahan.status.label}',
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: WijiSpacing.md),
            child: Row(
              children: [
                GambarLahan(lahan: lahan),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lahan.nama,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: WijiFont.display(15, tinggi: 1.3),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${lahan.labelAlamat} · ${lahan.labelLuas}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: WijiColors.inkSoft,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: WijiSpacing.sm),
                LencanaStatusLahan(status: lahan.status),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
