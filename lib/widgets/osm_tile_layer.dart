import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Batas zoom maksimal dan area dunia agar peta tidak bisa di-zoom out keluar batas.
const double saberMapMaxZoom = 19.0;

final CameraConstraint saberMapBoundsConstraint = CameraConstraint.contain(
  bounds: LatLngBounds(
    const LatLng(-85.0, -180.0),
    const LatLng(85.0, 180.0),
  ),
);

/// Layer peta OpenStreetMap standar untuk seluruh peta SaBer.
TileLayer saberOsmTileLayer() => TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'com.kelompok4.saber',
      maxZoom: saberMapMaxZoom,
    );
