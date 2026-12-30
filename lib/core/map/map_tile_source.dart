import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:injectable/injectable.dart';

/// Where a map gets its picture from. Behind an interface so tests don't go
/// to the network and the provider can be swapped without touching screens.
abstract interface class MapTileSource {
  /// The layer to place first inside a `FlutterMap`.
  Widget buildLayer();

  /// Attribution text the tile provider's licence requires on the map.
  String get attribution;
}

/// OpenStreetMap's public tile server: no API key needed.
///
/// Its usage policy (operations.osmfoundation.org/policies/tiles) limits
/// heavy use and requires a real User-Agent and attribution. Production
/// traffic should use a commercial or self-hosted tile service.
@LazySingleton(as: MapTileSource)
class OpenStreetMapTileSource implements MapTileSource {
  static const String _userAgentPackageName = 'com.example.tut_care';

  @override
  Widget buildLayer() => TileLayer(
    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    userAgentPackageName: _userAgentPackageName,
    maxZoom: 19,
  );

  @override
  String get attribution => 'OpenStreetMap contributors';
}
