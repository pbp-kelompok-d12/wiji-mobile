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
    expect(p.namaJenis, 'Dasar');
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

  test('tugas kebaca lengkap sama lokasi dan langkah berikutnya', () {
    final p = Pesanan.fromJson(tugasContoh());

    expect(p.pemilik, 'Sari Rahayu');
    expect(p.alamatLahan, 'Pacet, Cianjur');
    expect(p.latitude, -6.78);
    expect(p.longitude, 107.05);
    expect(p.langkahBerikut?.ke, 'sampel_diambil');
    expect(p.langkahBerikut?.label, 'Tandai sampel diambil');
  });

  test('sesi final kosong dari server dianggap belum ada', () {
    final p = Pesanan.fromJson(pesananContoh()..['sesi_final'] = '');

    expect(p.sesiFinal, isNull);
    expect(p.sesi, 'siang');
  });

  test('label sesi dan inisial nama', () {
    expect(labelSesi('pagi'), 'Pagi');
    expect(inisialNama('Bima Pratama Putra'), 'BP');
    expect(inisialNama('bima'), 'B');
  });

  test('tanggal pendek pakai nama hari dan bulan Indonesia', () {
    expect(tanggalPendek(DateTime(2026, 10, 3)), 'Sab, 3 Okt');
    expect(tanggalPendek(DateTime(2026, 12, 9)), 'Rab, 9 Des');
    expect(tanggalPendek(DateTime(2027, 1, 4)), 'Sen, 4 Jan');
    expect(tanggalPanjang(DateTime(2026, 10, 5)), 'Sen, 5 Okt 2026');
    expect(namaHari(DateTime(2026, 10, 3)), 'Sabtu');
    expect(tanggalApi(DateTime(2026, 1, 5)), '2026-01-05');
  });
}
