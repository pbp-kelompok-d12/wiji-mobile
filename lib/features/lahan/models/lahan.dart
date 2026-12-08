import 'package:material_ui/material_ui.dart';

enum StatusLahan {
  dipesan('Dipesan'),
  siapDipesan('Siap dipesan'),
  perluTitik('Perlu titik'),
  draf('Draf');

  const StatusLahan(this.label);

  final String label;
}

class Lahan {
  const Lahan({
    required this.id,
    required this.nama,
    required this.lokasi,
    required this.luas,
    required this.status,
    this.diarsipkan = false,
    this.gambar,
    this.ikon = Icons.description_outlined,
  });

  final String id;
  final String nama;
  final String lokasi;
  final String luas;
  final StatusLahan status;
  final bool diarsipkan;
  final String? gambar;
  final IconData ikon;
}

const daftarLahanContoh = [
  Lahan(
    id: 'lahan-1',
    nama: 'Kebun Lereng Cibodas',
    lokasi: 'Cianjur',
    luas: '1.200 m²',
    status: StatusLahan.dipesan,
    gambar: 'assets/images/tunas.jpg',
  ),
  Lahan(
    id: 'lahan-2',
    nama: 'Pekarangan Dramaga',
    lokasi: 'Bogor',
    luas: '450 m²',
    status: StatusLahan.siapDipesan,
    gambar: 'assets/images/tanah.jpg',
  ),
  Lahan(
    id: 'lahan-3',
    nama: 'Sawah Tadah Hujan Ciampea',
    lokasi: 'Bogor',
    luas: '2.400 m²',
    status: StatusLahan.perluTitik,
    ikon: Icons.place_outlined,
  ),
  Lahan(
    id: 'lahan-4',
    nama: 'Kebun Belakang Cibinong',
    lokasi: 'Bogor',
    luas: 'belum lengkap',
    status: StatusLahan.draf,
  ),
];
