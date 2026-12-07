import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/utils/tanggal.dart';
import 'package:wiji_mobile/core/widgets/pilihan_segmen.dart';

/// Batas tanggal kunjungan, sama kayak aturan di web: paling cepat besok,
/// paling lambat 30 hari lagi.
const maksHariKeDepan = 30;

bool samaHari(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Label tebal kecil di atas isian, misalnya "Sesi" atau "Jenis pemeriksaan".
class JudulIsian extends StatelessWidget {
  const JudulIsian(this.teks, {super.key});

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Text(
      teks,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
    );
  }
}

/// Deretan kotak tanggal yang bisa digeser, dari besok sampai 30 hari lagi.
class PilihTanggal extends StatefulWidget {
  const PilihTanggal({
    super.key,
    required this.terpilih,
    required this.onPilih,
    this.padding = EdgeInsets.zero,
    this.hariIni,
  });

  final DateTime? terpilih;
  final ValueChanged<DateTime> onPilih;

  /// Jarak kiri-kanan deretan tanggal. Deretannya sengaja mentok ke pinggir layar.
  final EdgeInsets padding;

  /// Buat test. Bawaannya hari ini.
  final DateTime? hariIni;

  @override
  State<PilihTanggal> createState() => _PilihTanggalState();
}

class _PilihTanggalState extends State<PilihTanggal> {
  static const _lebar = 60.0;
  static const _jarak = 10.0;

  late final List<DateTime> _tanggal;
  late final ScrollController _gulir;

  @override
  void initState() {
    super.initState();
    final sekarang = widget.hariIni ?? DateTime.now();
    final awal = DateTime(sekarang.year, sekarang.month, sekarang.day);
    _tanggal = [
      for (var i = 1; i <= maksHariKeDepan; i++)
        DateTime(awal.year, awal.month, awal.day + i),
    ];
    // Kalau udah ada tanggal kepilih (misalnya pas ubah usulan), langsung kegeser ke situ.
    final terpilih = widget.terpilih;
    final posisi = terpilih == null
        ? -1
        : _tanggal.indexWhere((t) => samaHari(t, terpilih));
    _gulir = ScrollController(
      initialScrollOffset: posisi <= 1 ? 0 : (posisi - 1) * (_lebar + _jarak),
    );
  }

  @override
  void dispose() {
    _gulir.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final terpilih = widget.terpilih;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: widget.padding,
          child: JudulIsian(
            'Tanggal · ${namaBulan(terpilih ?? _tanggal.first)}',
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 72,
          child: ListView.separated(
            controller: _gulir,
            scrollDirection: Axis.horizontal,
            padding: widget.padding,
            itemCount: _tanggal.length,
            separatorBuilder: (_, _) => const SizedBox(width: _jarak),
            itemBuilder: (context, i) {
              final t = _tanggal[i];
              return _KotakTanggal(
                tanggal: t,
                dipilih: terpilih != null && samaHari(t, terpilih),
                onTap: () => widget.onPilih(t),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _KotakTanggal extends StatelessWidget {
  const _KotakTanggal({
    required this.tanggal,
    required this.dipilih,
    required this.onTap,
  });

  final DateTime tanggal;
  final bool dipilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: dipilih,
      label:
          '${namaHari(tanggal)} ${tanggal.day} ${namaBulan(tanggal)} '
          '${tanggal.year}',
      child: ExcludeSemantics(
        child: Material(
          color: dipilih ? WijiColors.moss : WijiColors.white,
          borderRadius: const BorderRadius.all(Radius.circular(18)),
          child: InkWell(
            onTap: onTap,
            borderRadius: const BorderRadius.all(Radius.circular(18)),
            child: SizedBox(
              width: 60,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    hariPendek(tanggal),
                    style: TextStyle(
                      fontSize: 12,
                      color: dipilih ? WijiColors.leaf : WijiColors.inkSoft,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${tanggal.day}',
                    style: WijiFont.display(
                      21,
                      warna: dipilih ? WijiColors.white : WijiColors.ink,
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

/// Pilihan sesi kunjungan: pagi atau siang.
class PilihSesi extends StatelessWidget {
  const PilihSesi({super.key, required this.terpilih, required this.onPilih});

  /// `pagi` atau `siang`, sama kayak nilai di server.
  final String terpilih;
  final ValueChanged<String> onPilih;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const JudulIsian('Sesi'),
        const SizedBox(height: 10),
        PilihanSegmen<String>(
          pilihan: const [('pagi', 'Pagi'), ('siang', 'Siang')],
          terpilih: terpilih,
          onPilih: onPilih,
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }
}

/// Kotak catatan abu-abu pakai ikon info, misalnya penjelasan habis ngajuin pesanan.
class KotakCatatan extends StatelessWidget {
  const KotakCatatan({
    super.key,
    required this.child,
    this.ikon = Icons.info_outline,
    this.latar = WijiColors.paperDeep,
    this.warna = WijiColors.bark,
  });

  final Widget child;
  final IconData ikon;
  final Color latar;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: latar,
        borderRadius: const BorderRadius.all(Radius.circular(18)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(ikon, size: 18, color: warna),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DefaultTextStyle.merge(
                style: TextStyle(color: warna, fontSize: 13, height: 1.5),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
