import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/widgets/pilihan_segmen.dart';
import 'package:wiji_mobile/core/widgets/state_views.dart';
import 'package:wiji_mobile/features/home/menu.dart';
import 'package:wiji_mobile/features/home/widgets/module_scaffold.dart';
import 'package:wiji_mobile/features/lahan/models/lahan.dart';
import 'package:wiji_mobile/features/lahan/screens/detail_lahan_screen.dart';
import 'package:wiji_mobile/features/lahan/screens/tambah_lahan_screen.dart';
import 'package:wiji_mobile/features/lahan/widgets/lencana_status_lahan.dart';

enum _BagianLahan { aktif, arsip }

class DaftarLahanScreen extends StatefulWidget {
  const DaftarLahanScreen({super.key, this.daftarLahan = daftarLahanContoh});

  final List<Lahan> daftarLahan;

  @override
  State<DaftarLahanScreen> createState() => _DaftarLahanScreenState();
}

class _DaftarLahanScreenState extends State<DaftarLahanScreen> {
  late final PageController _pageController;
  _BagianLahan _bagian = _BagianLahan.aktif;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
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

  void _bukaDetail(Lahan lahan) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => DetailLahanScreen(lahan: lahan)),
    );
  }

  void _bukaTambah() {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const TambahLahanScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final jumlahAktif = widget.daftarLahan
        .where((lahan) => !lahan.diarsipkan)
        .length;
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
          PilihanSegmen<_BagianLahan>(
            pilihan: [
              (_BagianLahan.aktif, 'Aktif · $jumlahAktif'),
              (_BagianLahan.arsip, 'Arsip'),
            ],
            terpilih: _bagian,
            onPilih: _pilihBagian,
            padding: const EdgeInsets.fromLTRB(
              WijiSpacing.lg,
              WijiSpacing.sm,
              WijiSpacing.lg,
              WijiSpacing.md,
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() => _bagian = _BagianLahan.values[index]);
              },
              children: [
                _isiDaftar(diarsipkan: false),
                _isiDaftar(diarsipkan: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _isiDaftar({required bool diarsipkan}) {
    final lahan = widget.daftarLahan
        .where((item) => item.diarsipkan == diarsipkan)
        .toList();
    if (lahan.isEmpty) {
      return EmptyView(
        icon: diarsipkan ? Icons.archive_outlined : WijiMenu.lahan.icon,
        title: diarsipkan ? 'Arsip masih kosong' : 'Belum ada lahan',
        message: diarsipkan
            ? 'Lahan yang diarsipkan akan muncul di sini.'
            : 'Tambahkan lahan pertamamu untuk mulai mengelolanya.',
        action: diarsipkan
            ? null
            : FilledButton.icon(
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
      itemCount: lahan.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = lahan[index];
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
                _GambarLahan(lahan: lahan),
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
                        '${lahan.lokasi} · ${lahan.luas}',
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

class _GambarLahan extends StatelessWidget {
  const _GambarLahan({required this.lahan});

  final Lahan lahan;

  @override
  Widget build(BuildContext context) {
    final gambar = lahan.gambar;
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: SizedBox(
        width: 52,
        height: 52,
        child: gambar == null
            ? ColoredBox(
                color: lahan.status == StatusLahan.perluTitik
                    ? WijiColors.sand
                    : WijiColors.paperDeep,
                child: Icon(
                  lahan.ikon,
                  size: 22,
                  color: lahan.status == StatusLahan.perluTitik
                      ? WijiColors.clay
                      : WijiColors.inkSoft,
                ),
              )
            : Image.asset(gambar, fit: BoxFit.cover),
      ),
    );
  }
}
