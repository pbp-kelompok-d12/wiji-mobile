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
