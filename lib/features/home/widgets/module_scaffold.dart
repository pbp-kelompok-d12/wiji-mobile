import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/widgets/bar_atas.dart';
import 'package:wiji_mobile/core/widgets/judul_halaman.dart';
import 'package:wiji_mobile/features/home/menu.dart';

/// Kerangka halaman utama tiap modul: judul besar ("Lahan _kamu._") udah
/// nyambung, tinggal isi [body]. Halaman ini tampil di atas bar navigasi
/// bawah, jadi halaman detail atau form nggak perlu pakai ini.
class ModuleScaffold extends StatelessWidget {
  const ModuleScaffold({
    super.key,
    required this.menu,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.judul,
    this.aksen,
    this.label,
  });

  final WijiMenu menu;
  final Widget body;

  /// Tombol di kanan judul, misalnya tombol bulat "Tambah lahan".
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  /// Ganti judul bawaan dari [menu], misalnya "Tugas _kamu._" buat petugas.
  final String? judul;
  final String? aksen;

  /// Tulisan kecil di atas judul, misalnya "3 tugas berjalan".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final sisipan = SisipanJudul.maybeOf(context);
    // Kalau halaman modul dibuka di luar bar navigasi (di-push), kasih tombol kembali.
    final bisaKembali = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (bisaKembali) const BarAtas(),
            JudulHalaman(
              judul: judul ?? menu.label,
              aksen: aksen ?? menu.aksen,
              label: label,
              kanan: actions == null
                  ? null
                  : Row(mainAxisSize: MainAxisSize.min, children: actions!),
            ),
            ?sisipan,
            const SizedBox(height: WijiSpacing.md),
            Expanded(child: body),
          ],
        ),
      ),
      floatingActionButton: floatingActionButton,
    );
  }
}

/// Widget tambahan yang ditaruh [ModuleScaffold] di bawah judulnya.
/// Dipakai tab Tanaman buat naruh pilihan Rekomendasi / Rencana / Katalog,
/// jadi halaman modulnya nggak perlu tahu dia ada di dalam tab.
class SisipanJudul extends InheritedWidget {
  const SisipanJudul({super.key, required this.sisipan, required super.child});

  final Widget sisipan;

  static Widget? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SisipanJudul>()?.sisipan;

  @override
  bool updateShouldNotify(SisipanJudul oldWidget) =>
      sisipan != oldWidget.sisipan;
}
