import 'package:material_ui/material_ui.dart';

/// Warna Wiji. Nilainya diambil dari `static/css/wiji.css` di proyek web,
/// biar HP sama web kerasa satu aplikasi.
///
/// Di halaman jangan nulis kode warna langsung, ambil dari sini atau dari
/// `Theme.of(context)` aja.
abstract final class WijiColors {
  // Hijau hutan buat aksi utama dan panel gelap.
  static const forest = Color(0xFF142019);
  static const forestSoft = Color(0xFF2A3A2F);
  // Lingkaran samar sama teks redup di atas latar hutan (layar pembuka).
  static const forestMist = Color(0xFF1D2E23);
  static const sage = Color(0xFF9AA69C);
  // Ikon dan label bar navigasi bawah yang lagi nggak dipilih.
  static const fog = Color(0xFFC3CCC1);

  // Lumut buat aksen, tautan, dan item yang lagi dipilih.
  static const moss = Color(0xFF2F6B3F);
  static const mossDeep = Color(0xFF24552F);
  static const leaf = Color(0xFFE4EEE2);
  static const mint = Color(0xFFCFE2CB);

  // Tanah liat buat aksen kedua.
  static const clay = Color(0xFF8B5A3C);
  static const sand = Color(0xFFF3E8DD);

  // Biru langit buat hal yang nyangkut pemeriksaan (ikon pesan periksa, status dipesan).
  static const sky = Color(0xFFCFDFEC);
  static const skyDeep = Color(0xFF1F4A6E);

  // Latar, garis, dan teks.
  static const paper = Color(0xFFF6F4EE);
  // Kertas yang sedikit lebih gelap, buat wadah pilihan segmen.
  static const paperDeep = Color(0xFFEBE6D9);
  static const line = Color(0xFFE2DCCD);
  // Kotak abu-abu pengganti isi pas lagi loading (skeleton).
  static const skeleton = Color(0xFFE7E1D3);
  static const ink = Color(0xFF1C2620);
  static const inkSoft = Color(0xFF4F5A52);
  static const white = Color(0xFFFFFFFF);

  // Merah bata buat error dan aksi berbahaya (hapus, batal).
  static const brick = Color(0xFFA33A2C);
  static const brickBg = Color(0xFFF7E1DC);
}
