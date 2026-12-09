/// Rapiin angka dari server biar enak dibaca.
///
/// Django ngirim desimal apa adanya, misalnya `"380.000000"`. Nol di belakang
/// koma dibuang dan titiknya jadi koma: `"380.000000"` jadi `380`,
/// `"0.250000"` jadi `0,25`. Bisa dipakai buat String maupun angka.
String angkaRapi(Object nilai) {
  var teks = nilai.toString().trim();
  final desimal = teks.contains('.') && !teks.toLowerCase().contains('e');
  if (desimal) {
    teks = teks
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
  return teks.replaceAll('.', ',');
}
