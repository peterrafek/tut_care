import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../../../core/map/map_tile_source.dart';
import '../../../core/theme/theme.dart';
import '../views_model/trip_info.dart';
import '../views_model/trip_route.dart';

/// Colours of the route, its labels and its markers in the Figma frames. They
/// belong to the map, not to the app's theme: the trip map keeps [standard] in
/// both themes, and the pickup map has a light and a dark set.
@immutable
class TripMapPalette {
  const TripMapPalette({
    required this.clear,
    required this.slow,
    required this.heavy,
    required this.heavyTag,
    required this.totalTag,
    required this.pin,
    required this.pinCentre,
    required this.tagInk,
    required this.startFill,
    required this.startRing,
    required this.startSize,
    required this.startRingWidth,
    this.darkTiles = false,
  });

  /// Route colours: moving freely, slow and heavy traffic.
  final Color clear;
  final Color slow;
  final Color heavy;

  /// Fill of the traffic label and of the total-time label.
  final Color heavyTag;
  final Color totalTag;

  /// The pickup pin and its centre.
  final Color pin;
  final Color pinCentre;

  /// Text and icon on the labels.
  final Color tagInk;

  /// Where the driver starts: the dot, its ring and their sizes.
  final Color startFill;
  final Color startRing;
  final double startSize;
  final double startRingWidth;

  /// Whether the map's own picture is turned dark.
  final bool darkTiles;

  /// The trip map's colours (the same in light and dark).
  static const TripMapPalette standard = TripMapPalette(
    clear: Color(0xFF4C86DB),
    slow: Color(0xFFF9CD39),
    heavy: Color(0xFFEB6C5F),
    heavyTag: Color(0xFFF05954),
    totalTag: Color(0xFF4886DC),
    pin: Color(0xFFF5655C),
    pinCentre: Colors.white,
    tagInk: Colors.white,
    startFill: Color(0xFF4C86DB),
    startRing: Colors.white,
    startSize: 28,
    startRingWidth: 5,
  );

  /// The pickup map in light mode: the trip map's colours, with the pale start
  /// marker of the pickup frames.
  static const TripMapPalette pickupLight = TripMapPalette(
    clear: Color(0xFF4C86DB),
    slow: Color(0xFFF9CD39),
    heavy: Color(0xFFEB6C5F),
    heavyTag: Color(0xFFF05954),
    totalTag: Color(0xFF4886DC),
    pin: Color(0xFFF5655C),
    pinCentre: Colors.white,
    tagInk: Colors.white,
    startFill: Color(0xFFBBD4FC),
    startRing: Colors.white,
    startSize: 36,
    startRingWidth: 7,
  );

  /// The pickup map in dark mode: a dark map with muted route and labels.
  static const TripMapPalette pickupDark = TripMapPalette(
    clear: Color(0xFF4E729F),
    slow: Color(0xFF51380F),
    heavy: Color(0xFFB05F5A),
    heavyTag: Color(0xFFB15F5C),
    totalTag: Color(0xFF5071A0),
    pin: Color(0xFF9F5852),
    pinCentre: Color(0xFF101010),
    tagInk: Color(0xFF14181C),
    startFill: Color(0xFF233B5A),
    startRing: Color(0xFF10171B),
    startSize: 36,
    startRingWidth: 7,
    darkTiles: true,
  );
}

/// The map's picture turned dark: inverted, then hue-rotated back so water,
/// parks and roads keep their colours (the CSS `invert(1) hue-rotate(180deg)`
/// trick), and dimmed a little.
const ColorFilter _darkTiles = ColorFilter.matrix(<double>[
  0.5166, -1.287, -0.1296, 0, 229.5, //
  -0.3834, -0.387, -0.1296, 0, 229.5, //
  -0.3834, -1.287, 0.7704, 0, 229.5, //
  0, 0, 0, 1, 0, //
]);

/// The trip map: a real, draggable and zoomable map (`flutter_map`) with the
/// driver's route on it, coloured by traffic, the pickup pin and the two time
/// labels.
///
/// It first shows the whole route, keeping [padding] clear for the Back
/// button and the card over it. The map isn't mirrored in Arabic, as in the
/// design: its labels keep their left-to-right layout and English text.
class TripRouteMap extends StatefulWidget {
  const TripRouteMap({
    super.key,
    required this.route,
    required this.trip,
    required this.tileSource,
    required this.padding,
    this.palette = TripMapPalette.standard,
    this.positionIndex,
    this.attributionAlignment = Alignment.topRight,
  });

  final TripRoute route;
  final TripInfo trip;
  final MapTileSource tileSource;

  /// Space inside the map that the route stays out of.
  final EdgeInsets padding;

  /// The colours of the route, its labels and its markers.
  final TripMapPalette palette;

  /// Where the driver is on the route (an index into [TripRoute.points]); the
  /// map shows a blue "you are here" dot there. Without it there is no dot.
  final int? positionIndex;

  /// Where the map's attribution sits; a screen puts it in the corner its
  /// Back button doesn't use.
  final Alignment attributionAlignment;

  @override
  State<TripRouteMap> createState() => _TripRouteMapState();
}

class _TripRouteMapState extends State<TripRouteMap> {
  static const double _routeWidth = 8;

  final MapController _controller = MapController();

  TripRoute get route => widget.route;
  TripInfo get trip => widget.trip;
  MapTileSource get tileSource => widget.tileSource;
  TripMapPalette get palette => widget.palette;

  /// Shows the whole route, clear of [TripRouteMap.padding].
  void _showRoute() => _controller.fitCamera(
        CameraFit.bounds(bounds: route.bounds, padding: widget.padding),
      );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final position = widget.positionIndex;
    final tiles = tileSource.buildLayer();

    return Semantics(
      image: true,
      label: trip.routeSemantics,
      // Tiles and labels carry nothing a screen reader can use beyond that.
      child: ExcludeSemantics(
        // A map isn't mirrored: its attribution reads left to right.
        child: Directionality(
          textDirection: ui.TextDirection.ltr,
          child: FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter: route.bounds.center,
              initialZoom: 11,
              // After the first frame, so the tile layer, which listens for the
              // camera moving, is there to load the tiles of the new view.
              onMapReady: () =>
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _showRoute();
              }),
              minZoom: 3,
              maxZoom: 19,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              if (palette.darkTiles)
                ColorFiltered(colorFilter: _darkTiles, child: tiles)
              else
                tiles,
              PolylineLayer(
                polylines: [
                  for (final segment in route.segments)
                    Polyline(
                      points: segment.points,
                      strokeWidth: _routeWidth,
                      color: _colorOf(segment.traffic),
                      strokeCap: StrokeCap.round,
                      strokeJoin: StrokeJoin.round,
                    ),
                ],
              ),
              MarkerLayer(
                markers: [
                  _marker(
                    route.start,
                    _StartDot(palette: palette),
                    size: palette.startSize,
                  ),
                  _marker(
                    route.end,
                    _EndPin(palette: palette),
                    size: _EndPin.size,
                    anchor: Alignment.topCenter,
                  ),
                  if (position != null)
                    _marker(
                      route.points[position],
                      const _PositionDot(),
                      size: _PositionDot.size,
                    ),
                  _tag(
                    route.points[route.totalLabelIndex],
                    _TimeTag(text: trip.totalTime, palette: palette),
                    _TimeTag.width,
                    _TimeTag.height,
                    tailAt: _TimeTag.tailAt,
                  ),
                  _tag(
                    route.points[route.trafficLabelIndex],
                    _TrafficTag(
                      time: trip.trafficTime,
                      label: trip.trafficLabel,
                      palette: palette,
                    ),
                    _TrafficTag.width,
                    _TrafficTag.height,
                    tailAt: _TrafficTag.tailAt,
                  ),
                ],
              ),
              // Small, as map attributions are; the provider's licence
              // requires it to stay visible.
              SimpleAttributionWidget(
                source: Text(
                  tileSource.attribution,
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 9,
                    color: Color(0xFF1B2733),
                  ),
                ),
                backgroundColor: const Color(0xB3FFFFFF),
                alignment: widget.attributionAlignment,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _colorOf(TrafficLevel level) => switch (level) {
        TrafficLevel.clear => palette.clear,
        TrafficLevel.slow => palette.slow,
        TrafficLevel.heavy => palette.heavy,
      };
}

/// Where the driver starts: a dot with a ring.
class _StartDot extends StatelessWidget {
  const _StartDot({required this.palette});

  final TripMapPalette palette;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: palette.startFill,
          shape: BoxShape.circle,
          border: Border.all(
            color: palette.startRing,
            width: palette.startRingWidth,
          ),
          boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 6)],
        ),
      );
}

/// Where the driver is now: a blue dot with a white ring and a soft halo.
class _PositionDot extends StatelessWidget {
  const _PositionDot();

  static const double size = 44;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0x404285F4),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF4285F4),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
            ),
            child: const SizedBox.square(dimension: 28),
          ),
        ),
      );
}

/// The pickup: a pin with a centre.
class _EndPin extends StatelessWidget {
  const _EndPin({required this.palette});

  static const double size = 52;

  final TripMapPalette palette;

  @override
  Widget build(BuildContext context) => Stack(
        alignment: Alignment.topCenter,
        children: [
          Icon(Icons.location_on, size: size, color: palette.pin),
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: palette.pinCentre,
                shape: BoxShape.circle,
              ),
              child: const SizedBox.square(dimension: 14),
            ),
          ),
        ],
      );
}

/// A label on the map: a coloured box with a small tail at its bottom edge.
class _Tag extends StatelessWidget {
  const _Tag({
    required this.color,
    required this.radius,
    required this.tailAt,
    required this.boxHeight,
    required this.child,
  });

  final Color color;
  final double radius;
  final double tailAt;
  final double boxHeight;
  final Widget child;

  static const double tail = 12;

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: boxHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(radius),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: child,
            ),
          ),
          Positioned(
            left: tailAt - tail / 2,
            top: boxHeight - 1,
            child: CustomPaint(
              size: const Size(tail, tail),
              painter: _TailPainter(color),
            ),
          ),
        ],
      );
}

class _TailPainter extends CustomPainter {
  const _TailPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width / 2, size.height)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_TailPainter oldDelegate) => oldDelegate.color != color;
}

TextStyle _labelBase(BuildContext context) => TextStyle(
      // The map itself is always left to right, so the language decides.
      fontFamily: Localizations.localeOf(context).languageCode == 'ar'
          ? TcFonts.arabic
          : TcFonts.english,
      height: 1.1,
    );

/// "9 min" over "Heavy traffic", beside a traffic icon, on red.
class _TrafficTag extends StatelessWidget {
  const _TrafficTag({
    required this.time,
    required this.label,
    required this.palette,
  });

  final String time;
  final String label;
  final TripMapPalette palette;

  static const double width = 168;
  static const double height = 60 + _Tag.tail;
  static const double tailAt = 17;

  @override
  Widget build(BuildContext context) => _Tag(
        color: palette.heavyTag,
        radius: 4,
        tailAt: tailAt,
        boxHeight: 60,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 8, 0),
          child: Row(
            children: [
              Icon(Icons.car_crash_outlined, size: 28, color: palette.tagInk),
              const SizedBox(width: 10),
              // The label has a fixed size, like the map's other labels: longer
              // words shrink to fit it instead of overflowing.
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        time,
                        maxLines: 1,
                        textScaler: TextScaler.noScaling,
                        style: _labelBase(context).copyWith(
                          color: palette.tagInk,
                          fontSize: 26,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        label,
                        maxLines: 1,
                        textScaler: TextScaler.noScaling,
                        style: _labelBase(context).copyWith(
                          color: palette.tagInk,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

/// "40 min" on blue.
class _TimeTag extends StatelessWidget {
  const _TimeTag({required this.text, required this.palette});

  final String text;
  final TripMapPalette palette;

  static const double width = 114;
  static const double height = 46 + _Tag.tail;
  static const double tailAt = 100;

  @override
  Widget build(BuildContext context) => _Tag(
        color: palette.totalTag,
        radius: 2,
        tailAt: tailAt,
        boxHeight: 46,
        // A fixed size too: longer words shrink to fit.
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              maxLines: 1,
              textScaler: TextScaler.noScaling,
              style: _labelBase(context).copyWith(
                color: palette.tagInk,
                fontSize: 26,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      );
}

Marker _marker(
  LatLng point,
  Widget child, {
  required double size,
  Alignment anchor = Alignment.center,
}) =>
    Marker(
      point: point,
      width: size,
      height: size,
      alignment: anchor,
      child: child,
    );

/// A label whose tail (at [tailAt] from its left edge) touches [point].
Marker _tag(
  LatLng point,
  Widget child,
  double width,
  double height, {
  required double tailAt,
}) =>
    Marker(
      point: point,
      width: width,
      height: height,
      alignment: Alignment(1 - 2 * tailAt / width, -1),
      child: child,
    );
