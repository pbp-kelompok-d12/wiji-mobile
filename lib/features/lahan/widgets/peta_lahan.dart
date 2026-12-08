import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiji_mobile/core/theme/wiji_colors.dart';

class PetaLahan extends StatelessWidget {
  const PetaLahan({
    super.key,
    required this.height,
    this.latitude,
    this.longitude,
    this.onTap,
    this.mapKey,
  });

  final double height;
  final double? latitude;
  final double? longitude;
  final ValueChanged<LatLng>? onTap;
  final Key? mapKey;

  @override
  Widget build(BuildContext context) {
    final latitude = this.latitude;
    final longitude = this.longitude;
    final titik = latitude == null || longitude == null
        ? null
        : LatLng(latitude, longitude);

    return SizedBox(
      height: height,
      child: Stack(
        children: [
          FlutterMap(
            key: mapKey,
            options: MapOptions(
              initialCenter: titik ?? const LatLng(-2.5, 118),
              initialZoom: titik == null ? 4.5 : 13,
              onTap: onTap == null ? null : (_, posisi) => onTap!(posisi),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'id.wiji.wiji_mobile',
              ),
              if (titik != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: titik,
                      width: 44,
                      height: 52,
                      alignment: Alignment.topCenter,
                      child: const Icon(
                        Icons.location_pin,
                        color: WijiColors.brick,
                        size: 44,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          Positioned(
            right: 4,
            bottom: 4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: WijiColors.white.withValues(alpha: .92),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                child: Text(
                  '© OpenStreetMap contributors',
                  style: TextStyle(color: WijiColors.ink, fontSize: 10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
