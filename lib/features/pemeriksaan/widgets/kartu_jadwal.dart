import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/core/theme/wiji_theme.dart';
import 'package:wiji_mobile/core/utils/tanggal.dart';
import 'package:wiji_mobile/core/widgets/judul_halaman.dart';
import 'package:wiji_mobile/features/pemeriksaan/models/pesanan.dart';

/// Kartu jadwal kunjungan: hari dan tanggal besar di kiri, sesi sama petugas
/// di kanan. Kalau admin belum ngejadwalin, yang tampil usulan pemilik.
class KartuJadwal extends StatelessWidget {
  const KartuJadwal({
    super.key,
    required this.pesanan,
    this.tampilPetugas = true,
  });

  final Pesanan pesanan;

  /// Petugas nggak perlu liat namanya sendiri, jadi di detail tugas dimatiin.
  final bool tampilPetugas;

  @override
  Widget build(BuildContext context) {
    final p = pesanan;
    final sesi = p.jadwalPasti
        ? 'Sesi ${p.sesi}'
        : 'Usulan sesi ${p.sesiUsulan}';
    // Habis jadwal ulang petugasnya tetap, tapi jadwalnya nunggu admin lagi.
    final keterangan = !p.jadwalPasti
        ? (tampilPetugas ? 'Nunggu dijadwalin admin' : 'Belum dijadwalin admin')
        : tampilPetugas
        ? p.petugas ?? 'Petugas belum ditentuin'
        : null;

    return MergeSemantics(
      child: Container(
        decoration: WijiTheme.kartu.copyWith(
          borderRadius: const BorderRadius.all(Radius.circular(22)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LabelKecil(namaHari(p.tanggal), warna: WijiColors.inkSoft),
                  const SizedBox(height: 2),
                  Text(
                    tanggalBulan(p.tanggal),
                    style: WijiFont.display(28, tinggi: 1),
                  ),
                ],
              ),
              const SizedBox(width: WijiSpacing.md),
              const VerticalDivider(width: 1, thickness: 1),
              const SizedBox(width: WijiSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      sesi,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (keterangan != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        keterangan,
                        style: const TextStyle(
                          color: WijiColors.inkSoft,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (tampilPetugas && p.jadwalPasti && p.petugas != null)
                ExcludeSemantics(
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: WijiColors.sky,
                    child: Text(
                      inisialNama(p.petugas!),
                      style: const TextStyle(
                        color: WijiColors.skyDeep,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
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
