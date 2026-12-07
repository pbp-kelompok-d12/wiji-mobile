import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/utils/tanggal.dart';
import 'package:wiji_mobile/features/pemeriksaan/models/pesanan.dart';

enum _Keadaan { lewat, sekarang, nanti, batal }

/// Urutan status pesanan dari diajukan sampai selesai. Langkah yang udah lewat
/// dapet centang plus tanggalnya (dari riwayat), langkah sekarang dapet cincin.
class Linimasa extends StatelessWidget {
  const Linimasa({super.key, required this.pesanan});

  final Pesanan pesanan;

  /// Keterangan di bawah langkah yang lagi jalan.
  static String? _petunjuk(StatusPesanan status) => switch (status) {
    StatusPesanan.diajukan => 'nunggu dikonfirmasi admin',
    StatusPesanan.dikonfirmasi => 'nunggu dijadwalin admin',
    StatusPesanan.dijadwalkan => 'nunggu kunjungan petugas',
    StatusPesanan.sampelDiambil => 'sampel dibawa buat diperiksa',
    StatusPesanan.diproses => 'hasilnya lagi disiapin',
    _ => null,
  };

  List<_Langkah> _langkah() {
    final p = pesanan;
    String? tanggal(StatusPesanan s) {
      final waktu = p.waktuStatus(s);
      return waktu == null ? null : tanggalBulan(waktu);
    }

    if (p.status == StatusPesanan.dibatalkan) {
      // Yang tampil cuma langkah yang sempet dilewatin, terus ditutup "Dibatalkan".
      final batal = p.riwayatBatal;
      return [
        for (final s in StatusPesanan.alur)
          if (p.waktuStatus(s) != null)
            _Langkah(s.label, _Keadaan.lewat, tanggal(s)),
        _Langkah(
          StatusPesanan.dibatalkan.label,
          _Keadaan.batal,
          [
            if (batal != null) tanggalBulan(batal.dibuatPada),
            if (batal != null && batal.catatan.isNotEmpty) batal.catatan,
          ].join(' · '),
        ),
      ];
    }

    final sekarang = StatusPesanan.alur.indexOf(p.status);
    return [
      for (final (i, s) in StatusPesanan.alur.indexed)
        if (i < sekarang || p.status == StatusPesanan.selesai)
          _Langkah(s.label, _Keadaan.lewat, tanggal(s))
        else if (i == sekarang)
          _Langkah(
            s.label,
            _Keadaan.sekarang,
            [?tanggal(s), ?_petunjuk(s)].join(' · '),
          )
        else
          _Langkah(s.label, _Keadaan.nanti, null),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final langkah = _langkah();
    return Semantics(
      label: 'Status pesanan',
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, l) in langkah.indexed)
            _BarisLangkah(langkah: l, terakhir: i == langkah.length - 1),
        ],
      ),
    );
  }
}

class _Langkah {
  const _Langkah(this.label, this.keadaan, this.keterangan);

  final String label;
  final _Keadaan keadaan;
  final String? keterangan;
}

class _BarisLangkah extends StatelessWidget {
  const _BarisLangkah({required this.langkah, required this.terakhir});

  final _Langkah langkah;
  final bool terakhir;

  @override
  Widget build(BuildContext context) {
    final keadaan = langkah.keadaan;
    final nanti = keadaan == _Keadaan.nanti;
    final keterangan = langkah.keterangan;
    final ada = keterangan != null && keterangan.isNotEmpty;

    final titik = switch (keadaan) {
      _Keadaan.lewat => const _Titik(warna: WijiColors.moss, ikon: Icons.check),
      _Keadaan.batal => const _Titik(
        warna: WijiColors.brick,
        ikon: Icons.close,
      ),
      _Keadaan.sekarang => const _Titik(
        warna: WijiColors.white,
        garis: Border.fromBorderSide(
          BorderSide(color: WijiColors.moss, width: 3),
        ),
      ),
      _Keadaan.nanti => const _Titik(
        garis: Border.fromBorderSide(
          BorderSide(color: WijiColors.stone, width: 2),
        ),
      ),
    };

    final bacaan = switch (keadaan) {
      _Keadaan.lewat => 'udah lewat',
      _Keadaan.sekarang => 'langkah sekarang',
      _Keadaan.nanti => 'belum',
      _Keadaan.batal => 'pesanan batal',
    };

    return Semantics(
      container: true,
      label: [langkah.label, bacaan, if (ada) keterangan].join(', '),
      child: ExcludeSemantics(
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  titik,
                  if (!terakhir)
                    Expanded(
                      child: Container(
                        width: 2,
                        constraints: BoxConstraints(minHeight: nanti ? 14 : 22),
                        color: keadaan == _Keadaan.lewat
                            ? WijiColors.moss
                            : WijiColors.line,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: terakhir ? 0 : 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        langkah.label,
                        style: TextStyle(
                          fontSize: 14.5,
                          height: 1.3,
                          fontWeight: nanti ? FontWeight.w400 : FontWeight.w700,
                          color: nanti
                              ? WijiColors.inkFaint
                              : keadaan == _Keadaan.batal
                              ? WijiColors.brick
                              : WijiColors.ink,
                        ),
                      ),
                      if (ada)
                        Text(
                          keterangan,
                          style: const TextStyle(
                            color: WijiColors.inkSoft,
                            fontSize: 12.5,
                            height: 1.4,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Titik extends StatelessWidget {
  const _Titik({this.warna, this.garis, this.ikon});

  final Color? warna;
  final BoxBorder? garis;
  final IconData? ikon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: warna,
        shape: BoxShape.circle,
        border: garis,
      ),
      child: ikon == null
          ? null
          : Icon(ikon, size: 12, color: WijiColors.white, weight: 700),
    );
  }
}
