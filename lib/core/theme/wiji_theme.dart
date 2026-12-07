import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';

/// Jarak bareng biar padding di semua halaman seragam.
abstract final class WijiSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

/// Font dari desain Figma, sama kayak web. Teks biasa pakai Plus Jakarta Sans
/// (udah jadi bawaan tema), judul sama angka besar pakai Bricolage Grotesque,
/// kata aksen kayak "kamu." pakai Fraunces miring.
abstract final class WijiFont {
  static const teks = 'PlusJakartaSans';
  static const judul = 'BricolageGrotesque';
  static const aksen = 'Fraunces';

  /// Gaya judul tebal. Hurufnya dirapetin dikit dan angkanya sama lebar,
  /// biar tanggal kayak "3 Okt" nggak goyang.
  static TextStyle display(double ukuran, {Color? warna, double? tinggi}) {
    return TextStyle(
      fontFamily: judul,
      fontSize: ukuran,
      fontWeight: FontWeight.w700,
      letterSpacing: ukuran * -0.02,
      height: tinggi,
      color: warna,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Gaya kata aksen. Warnanya ngikut teks di sekitarnya kalau nggak diisi.
  static TextStyle miring({Color? warna}) {
    return TextStyle(
      fontFamily: aksen,
      fontStyle: FontStyle.italic,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      color: warna,
    );
  }
}

/// Tema Material buat seluruh aplikasi. Tombol, kartu, sama input udah ikut
/// warna Wiji dari sini, jadi widget di halaman cukup pakai bawaan.
abstract final class WijiTheme {
  static const radius = BorderRadius.all(Radius.circular(12));

  /// Kotak putih membulat dengan bayangan tipis, kayak kartu di desain Figma.
  static const kartu = BoxDecoration(
    color: WijiColors.white,
    borderRadius: BorderRadius.all(Radius.circular(24)),
    boxShadow: [
      BoxShadow(color: Color(0x0D142019), blurRadius: 2, offset: Offset(0, 1)),
      BoxShadow(color: Color(0x0D142019), blurRadius: 24, offset: Offset(0, 8)),
    ],
  );

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: WijiFont.teks,
      colorScheme: ColorScheme.fromSeed(
        seedColor: WijiColors.moss,
        primary: WijiColors.forest,
        onPrimary: WijiColors.white,
        secondary: WijiColors.moss,
        onSecondary: WijiColors.white,
        tertiary: WijiColors.clay,
        error: WijiColors.brick,
        errorContainer: WijiColors.brickBg,
        surface: WijiColors.white,
        onSurface: WijiColors.ink,
        onSurfaceVariant: WijiColors.inkSoft,
        outline: WijiColors.line,
      ),
      scaffoldBackgroundColor: WijiColors.paper,
      dividerColor: WijiColors.line,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: WijiColors.ink,
        displayColor: WijiColors.ink,
      ),
      // Bar atas halaman detail nyatu sama latar kertas, kayak di desain.
      appBarTheme: const AppBarTheme(
        backgroundColor: WijiColors.paper,
        foregroundColor: WijiColors.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: WijiColors.ink,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: const CardThemeData(
        color: WijiColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: WijiColors.line),
        ),
      ),
      // Tombol bentuk pil, sama kayak semua tombol di desain.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: WijiColors.forest,
          foregroundColor: WijiColors.white,
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: WijiColors.forest,
          backgroundColor: WijiColors.white,
          minimumSize: const Size(64, 48),
          side: const BorderSide(color: WijiColors.line),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: WijiColors.forest,
        foregroundColor: WijiColors.white,
        shape: StadiumBorder(),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: WijiColors.white,
        border: OutlineInputBorder(borderRadius: radius),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: WijiColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: WijiColors.moss, width: 2),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        selectedColor: WijiColors.mossDeep,
        selectedTileColor: WijiColors.leaf,
        iconColor: WijiColors.inkSoft,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: WijiColors.forest,
        contentTextStyle: TextStyle(color: WijiColors.white),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
