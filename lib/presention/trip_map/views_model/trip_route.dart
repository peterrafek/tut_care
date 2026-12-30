import 'package:flutter_map/flutter_map.dart' show LatLngBounds;
import 'package:latlong2/latlong.dart' show LatLng;

/// How fast traffic moves on a stretch of the route.
enum TrafficLevel { clear, slow, heavy }

/// A stretch of the route with one traffic level.
class TripRouteSegment {
  const TripRouteSegment(this.traffic, this.points);

  final TrafficLevel traffic;
  final List<LatLng> points;
}

/// The driver's route to the client, as the trip map draws it.
///
/// Until trips come from the API and a routing service the screen shows
/// [TripRoute.designSample]: a real road route from the Pyramids Road to
/// Tahrir Square in Cairo, with the design's traffic colours laid over it.
class TripRoute {
  const TripRoute({
    required this.points,
    required this.segments,
    required this.trafficLabelIndex,
    required this.totalLabelIndex,
  });

  factory TripRoute.designSample() {
    // Where the traffic changes, as indexes into [_sample]: blue, heavy red,
    // a slow yellow stretch, blue, yellow again, blue to the end.
    const stretches = [
      (0, 12, TrafficLevel.clear),
      (12, 24, TrafficLevel.heavy),
      (24, 27, TrafficLevel.slow),
      (27, 36, TrafficLevel.clear),
      (36, 38, TrafficLevel.slow),
      (38, 42, TrafficLevel.clear),
    ];
    return TripRoute(
      points: _sample,
      segments: [
        for (final (from, to, level) in stretches)
          TripRouteSegment(level, _sample.sublist(from, to + 1)),
      ],
      trafficLabelIndex: 16,
      totalLabelIndex: 31,
    );
  }

  /// The whole route, from where the driver is to the pickup.
  final List<LatLng> points;

  /// The route split where the traffic changes. Each segment starts where
  /// the one before it ends.
  final List<TripRouteSegment> segments;

  /// Where the traffic delay label is anchored: an index into [points].
  final int trafficLabelIndex;

  /// Where the total time label is anchored: an index into [points].
  final int totalLabelIndex;

  LatLng get start => points.first;
  LatLng get end => points.last;

  LatLngBounds get bounds => LatLngBounds.fromPoints(points);

  static const List<LatLng> _sample = [
    LatLng(29.97590, 31.13779),
    LatLng(29.97554, 31.14097),
    LatLng(29.97742, 31.14275),
    LatLng(29.97772, 31.14402),
    LatLng(29.96695, 31.14664),
    LatLng(29.95380, 31.15508),
    LatLng(29.95484, 31.15492),
    LatLng(29.95576, 31.15727),
    LatLng(29.95721, 31.15953),
    LatLng(29.96014, 31.16277),
    LatLng(29.97588, 31.17384),
    LatLng(29.97778, 31.17553),
    LatLng(29.98095, 31.17743),
    LatLng(29.98285, 31.17898),
    LatLng(29.98448, 31.18127),
    LatLng(29.98528, 31.18326),
    LatLng(29.98666, 31.18871),
    LatLng(29.98689, 31.19173),
    LatLng(29.98654, 31.19404),
    LatLng(29.98485, 31.19852),
    LatLng(29.98432, 31.20147),
    LatLng(29.98466, 31.20542),
    LatLng(29.98590, 31.20922),
    LatLng(29.98561, 31.20966),
    LatLng(29.98336, 31.21088),
    LatLng(29.98595, 31.20986),
    LatLng(29.98843, 31.20936),
    LatLng(30.00489, 31.20873),
    LatLng(30.00658, 31.20910),
    LatLng(30.01351, 31.20913),
    LatLng(30.01467, 31.21008),
    LatLng(30.01543, 31.21255),
    LatLng(30.02024, 31.21632),
    LatLng(30.02448, 31.21662),
    LatLng(30.03015, 31.21633),
    LatLng(30.03991, 31.21992),
    LatLng(30.04052, 31.22226),
    LatLng(30.04345, 31.22746),
    LatLng(30.04429, 31.23470),
    LatLng(30.04404, 31.23580),
    LatLng(30.04445, 31.23616),
    LatLng(30.04479, 31.23572),
    LatLng(30.04432, 31.23531),
  ];
}
