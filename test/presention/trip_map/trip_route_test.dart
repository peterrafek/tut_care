import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/router/app_routes.dart';
import 'package:tut_care/core/router/route_names.dart';
import 'package:tut_care/presention/trip_map/views_model/trip_route.dart';

void main() {
  final route = TripRoute.designSample();

  test('the trip map has its own route, which keeps its name', () {
    expect(RouteNames.tripMap, '/tripMapView');
    final built = AppRoutes.onGenerateRoute(
      const RouteSettings(name: RouteNames.tripMap),
    );
    expect(built, isNotNull);
    expect(built!.settings.name, RouteNames.tripMap);
  });

  test('the segments follow each other along the whole route', () {
    expect(route.segments.first.points.first, route.start);
    expect(route.segments.last.points.last, route.end);
    for (var i = 1; i < route.segments.length; i++) {
      expect(
        route.segments[i].points.first,
        route.segments[i - 1].points.last,
        reason: 'segment $i starts where the one before ends',
      );
    }
    final joined = [for (final s in route.segments) ...s.points];
    // Each shared joint is counted twice.
    expect(joined.length, route.points.length + route.segments.length - 1);
  });

  test('every segment can be drawn as a line', () {
    for (final segment in route.segments) {
      expect(segment.points.length, greaterThanOrEqualTo(2));
    }
  });

  test('it has the design\'s traffic: a heavy stretch among clear ones', () {
    final levels = route.segments.map((s) => s.traffic).toSet();
    expect(levels, containsAll(TrafficLevel.values));
    expect(route.segments.first.traffic, TrafficLevel.clear);
    expect(route.segments.last.traffic, TrafficLevel.clear);
  });

  test('the labels sit on the route, the delay on the heavy stretch', () {
    expect(
      route.trafficLabelIndex,
      inInclusiveRange(0, route.points.length - 1),
    );
    expect(route.totalLabelIndex, inInclusiveRange(0, route.points.length - 1));
    final heavy = route.segments.firstWhere(
      (s) => s.traffic == TrafficLevel.heavy,
    );
    expect(heavy.points, contains(route.points[route.trafficLabelIndex]));
  });

  test('the bounds hold every point', () {
    for (final point in route.points) {
      expect(route.bounds.contains(point), isTrue);
    }
  });

  test('it is a real route in Cairo, a few kilometres long', () {
    expect(route.start.latitude, closeTo(29.98, 0.02));
    expect(route.end.latitude, closeTo(30.04, 0.02));
    expect(route.end.longitude, greaterThan(route.start.longitude));
  });
}
