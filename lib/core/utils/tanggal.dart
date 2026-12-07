// Format tanggal pendek bahasa Indonesia, misalnya "Sab, 3 Okt".
// Ditulis sendiri biar nggak perlu nambah paket intl cuma buat ini.

const _hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const _bulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String tanggalPendek(DateTime tanggal) =>
    '${_hari[tanggal.weekday - 1]}, ${tanggal.day} ${_bulan[tanggal.month - 1]}';

const _hariPanjang = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];
const _bulanPanjang = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Singkatan hari aja, misalnya "Sab".
String hariPendek(DateTime tanggal) => _hari[tanggal.weekday - 1];

/// Nama hari lengkap, misalnya "Sabtu".
String namaHari(DateTime tanggal) => _hariPanjang[tanggal.weekday - 1];

/// Nama bulan lengkap, misalnya "Oktober".
String namaBulan(DateTime tanggal) => _bulanPanjang[tanggal.month - 1];

/// Tanggal sama bulan tanpa hari, misalnya "3 Okt".
String tanggalBulan(DateTime tanggal) =>
    '${tanggal.day} ${_bulan[tanggal.month - 1]}';

/// Lengkap sama tahunnya, misalnya "Sen, 5 Okt 2026".
String tanggalPanjang(DateTime tanggal) =>
    '${tanggalPendek(tanggal)} ${tanggal.year}';

/// Format yang diminta API Django, misalnya "2026-10-05".
String tanggalApi(DateTime tanggal) =>
    '${tanggal.year}-${tanggal.month.toString().padLeft(2, '0')}-'
    '${tanggal.day.toString().padLeft(2, '0')}';
