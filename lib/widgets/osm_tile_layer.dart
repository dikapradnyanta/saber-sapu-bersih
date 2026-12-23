import 'package:flutter_map/flutter_map.dart';

/// Layer peta OpenStreetMap standar untuk seluruh peta SaBer.
TileLayer saberOsmTileLayer() => TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'com.kelompok4.saber',
    );
