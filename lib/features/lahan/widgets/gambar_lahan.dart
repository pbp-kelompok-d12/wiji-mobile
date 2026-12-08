import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/api/api_config.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';
import 'package:wiji_mobile/features/lahan/models/lahan.dart';

/// Foto lahan dari server, atau ikon pengganti kalau fotonya belum ada.
class GambarLahan extends StatelessWidget {
  const GambarLahan({
    super.key,
    required this.lahan,
    this.lebar = 52,
    this.tinggi = 52,
    this.radius = 16,
    this.ukuranIkon = 22,
  });

  final Lahan lahan;
  final double lebar;
  final double tinggi;
  final double radius;
  final double ukuranIkon;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      child: SizedBox(width: lebar, height: tinggi, child: _isi()),
    );
  }

  Widget _isi() {
    final foto = lahan.foto;
    if (foto != null && foto.isNotEmpty) {
      return Image.network(
        urlFotoLahan(foto),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _kotakIkon(),
      );
    }
    return _kotakIkon();
  }

  Widget _kotakIkon() {
    final draf = lahan.status == StatusLahan.draf;
    return ColoredBox(
      color: draf ? WijiColors.sand : WijiColors.paperDeep,
      child: Icon(
        _ikonPenggunaan(lahan.penggunaan),
        size: ukuranIkon,
        color: draf ? WijiColors.clay : WijiColors.inkSoft,
      ),
    );
  }
}

/// Foto dari Django bisa balik sebagai path relatif (`/media/...`), jadi
/// ditempel ke alamat server yang lagi dipakai.
String urlFotoLahan(String foto) {
  if (foto.startsWith('http://') || foto.startsWith('https://')) return foto;

  final dasar = ApiConfig.baseUrl.endsWith('/')
      ? ApiConfig.baseUrl.substring(0, ApiConfig.baseUrl.length - 1)
      : ApiConfig.baseUrl;
  return '$dasar${foto.startsWith('/') ? '' : '/'}$foto';
}

IconData _ikonPenggunaan(String kode) {
  return switch (kode) {
    'sawah' => Icons.grass,
    'kebun' => Icons.park,
    'pekarangan' => Icons.home_outlined,
    'ladang' => Icons.agriculture,
    'tambak' => Icons.water_outlined,
    _ => Icons.place_outlined,
  };
}
