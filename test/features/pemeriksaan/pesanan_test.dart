import 'package:flutter_test/flutter_test.dart';
import 'package:wiji_mobile/core/utils/tanggal.dart';
import 'package:wiji_mobile/features/pemeriksaan/models/pesanan.dart';

import '../../helpers/server_palsu.dart';

void main() {
  test('pesanan kebaca dari JSON server', () {
    final p = Pesanan.fromJson(pesananContoh());

    expect(p.kode, 'WJ-0012');
    expect(p.status, StatusPesanan.dijadwalkan);
    expect(p.namaLahan, 'Kebun Lereng Cibodas');
    expect(p.namaJenis, 'Pemeriksaan dasar');
    // Jadwal final dari admin menang atas usulan pemilik.
    expect(p.tanggal, DateTime(2026, 10, 3));
    expect(p.sesi, 'pagi');
  });

  test('belum ada jadwal final pakai usulan pemilik', () {
    final p = Pesanan.fromJson(
      pesananContoh()
        ..['tanggal_final'] = null
        ..['sesi_final'] = null,
    );

    expect(p.tanggal, DateTime(2026, 10, 2));
    expect(p.sesi, 'siang');
  });

  test('langkah progres ikut urutan status', () {
    expect(StatusPesanan.dariServer('diajukan').langkah, 1);
    expect(StatusPesanan.dariServer('dijadwalkan').langkah, 3);
    expect(StatusPesanan.dariServer('sampel_diambil').langkah, 4);
    expect(StatusPesanan.dariServer('selesai').langkah, 6);
    expect(StatusPesanan.dariServer('dibatalkan').langkah, 0);

    expect(StatusPesanan.diproses.aktif, isTrue);
    expect(StatusPesanan.selesai.aktif, isFalse);
    expect(StatusPesanan.dibatalkan.aktif, isFalse);
  });

  test('tanggal pendek pakai nama hari dan bulan Indonesia', () {
    expect(tanggalPendek(DateTime(2026, 10, 3)), 'Sab, 3 Okt');
    expect(tanggalPendek(DateTime(2026, 12, 9)), 'Rab, 9 Des');
    expect(tanggalPendek(DateTime(2027, 1, 4)), 'Sen, 4 Jan');
  });
}
