import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/map/map_tile_source.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/tc_whole_words.dart';

/// The interactive map of C20's "Where" card.
///
/// A real, draggable and zoomable map (`flutter_map`) with the design's
/// DROPOFF and PICKUP cards laid over it as widgets. The cards and the two
/// pins are placed like the design places them; they aren't anchored to
/// coordinates and their times are the design's sample values until a
/// routing service provides real ones.
///
/// The map is not mirrored in Arabic, as in the design: the overlay keeps its
/// left-to-right layout and English text.
class RequestMap extends StatelessWidget {
  const RequestMap({
    super.key,
    required this.controller,
    required this.tileSource,
    required this.initialCenter,
    this.height = defaultHeight,
  });

  /// Height of the map in the design.
  static const double defaultHeight = 196;

  /// Where the map starts when the user's location isn't known yet.
  /// Dokki, Giza: the area the design's sample location names.
  static const LatLng defaultCenter = LatLng(30.0384, 31.2118);

  static const double _initialZoom = 15;

  final MapController controller;
  final MapTileSource tileSource;
  final LatLng initialCenter;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Tiles carry no information a screen reader can use.
            ExcludeSemantics(
              // A map isn't mirrored: its attribution reads left to right.
              child: Directionality(
                textDirection: ui.TextDirection.ltr,
                child: FlutterMap(
                  mapController: controller,
                  options: MapOptions(
                    initialCenter: initialCenter,
                    initialZoom: _initialZoom,
                    minZoom: 3,
                    maxZoom: 19,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                  ),
                  children: [
                    tileSource.buildLayer(),
                    // Small, as map attributions are; the provider's licence
                    // requires it to stay visible.
                    DefaultTextStyle.merge(
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 9,
                        color: _ink,
                      ),
                      child: SimpleAttributionWidget(
                        source: Text(
                          tileSource.attribution,
                          textScaler: TextScaler.noScaling,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 9,
                            color: _ink,
                          ),
                        ),
                        backgroundColor: const Color(0xB3FFFFFF),
                        alignment: Alignment.bottomLeft,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const IgnorePointer(child: _MapOverlay()),
          ],
        ),
      ),
    );
  }
}

// Colours of the map overlay in the Figma frame. They belong to the map
// picture, not to the app's theme, so they stay the same in dark mode.
const Color _cardColor = Colors.white;
const Color _ink = Color(0xFF1B2733);
const Color _dropoffAccent = Color(0xFF0FA67A);
const Color _dropoffPanel = Color(0xFFE3F8F1);
const Color _dropoffPin = Color(0xFF00CA87);
const Color _pickupAccent = Color(0xFF1B6FD6);
const Color _pickupPanel = Color(0xFFE3F1FE);
const Color _pickupPin = Color(0xFF007CFD);

class _MapOverlay extends StatelessWidget {
  const _MapOverlay();

  static const double _pickupLeft = 180;
  static const double _pickupWidth = 130;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => _overlay(
          // With large text the page's margins make the map narrower: the
          // PICKUP card and its pin move in, so the card isn't cut off.
          isLargeText(context)
              ? math.max(
                  0,
                  _pickupLeft +
                      _pickupWidth +
                      TcSpacing.s8 -
                      constraints.maxWidth,
                )
              : 0,
        ),
      );

  Widget _overlay(double pickupShift) {
    // Positions are measured on the design's 338 × 196 map.
    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(left: 122, top: 52, child: _DropoffPin()),
          Positioned(
            left: 253 - pickupShift,
            top: 66,
            child: const _PickupPin(),
          ),
          Positioned(
            left: 25,
            top: -5,
            child: _MapCard(
              semanticLabel: '${LocaleKeys.requestPersonMapDropoff.tr()} '
                  '${LocaleKeys.requestPersonMapDropoffTime.tr()} '
                  '${LocaleKeys.requestPersonMapTimeSuffix.tr()}',
              caption: LocaleKeys.requestPersonMapDropoff.tr(),
              lead: LocaleKeys.requestPersonMapDropoffTime.tr(),
              suffix: LocaleKeys.requestPersonMapTimeSuffix.tr(),
              options: LocaleKeys.requestPersonMapOptions.tr(),
              accent: _dropoffAccent,
              panel: _dropoffPanel,
              width: 145,
              height: 47,
              leadingWidth: 71,
              topInset: 5,
              tailX: 108,
              tailAtTop: false,
            ),
          ),
          Positioned(
            left: _pickupLeft - pickupShift,
            top: 113,
            child: _MapCard(
              semanticLabel: '${LocaleKeys.requestPersonMapPickup.tr()} '
                  '${LocaleKeys.requestPersonMapPickupMinutes.tr()} '
                  '${LocaleKeys.requestPersonMapMinutesUnit.tr()}',
              caption: LocaleKeys.requestPersonMapPickup.tr(),
              lead: LocaleKeys.requestPersonMapPickupMinutes.tr(),
              suffix: LocaleKeys.requestPersonMapMinutesUnit.tr(),
              options: LocaleKeys.requestPersonMapOptions.tr(),
              accent: _pickupAccent,
              panel: _pickupPanel,
              width: _pickupWidth,
              height: 49,
              leadingWidth: 57,
              topInset: 0,
              tailX: 92,
              tailAtTop: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// A DROPOFF / PICKUP card: a white part with the caption and the time, and a
/// tinted "Options" part, with a small tail pointing at its pin.
class _MapCard extends StatelessWidget {
  const _MapCard({
    required this.semanticLabel,
    required this.caption,
    required this.lead,
    required this.suffix,
    required this.options,
    required this.accent,
    required this.panel,
    required this.width,
    required this.height,
    required this.leadingWidth,
    required this.topInset,
    required this.tailX,
    required this.tailAtTop,
  });

  final String semanticLabel;
  final String caption;
  final String lead;
  final String suffix;
  final String options;
  final Color accent;
  final Color panel;
  final double width;
  final double height;
  final double leadingWidth;

  /// How much of the card's top is above the map's edge (clipped).
  final double topInset;
  final double tailX;
  final bool tailAtTop;

  static const double _radius = 10;
  static const double _tail = 6;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontFamily: 'Inter',
          color: _ink,
          height: 1,
        );
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _cardColor,
                    borderRadius: BorderRadius.circular(_radius),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(_radius),
                    child: Row(
                      children: [
                        SizedBox(
                          width: leadingWidth,
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: 9,
                              top: topInset + 6,
                              right: 4,
                            ),
                            // The card has a fixed size, like the map's other
                            // labels: large text shrinks to fit it instead of
                            // overflowing.
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.topLeft,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    caption,
                                    maxLines: 1,
                                    style: base.copyWith(
                                      color: accent,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lead,
                                        maxLines: 1,
                                        style: base.copyWith(fontSize: 18),
                                      ),
                                      const SizedBox(width: 2),
                                      Padding(
                                        padding: const EdgeInsets.only(top: 1),
                                        child: Text(
                                          suffix,
                                          maxLines: 1,
                                          style: base.copyWith(fontSize: 9),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: ColoredBox(
                            color: panel,
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.only(top: topInset),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    options,
                                    maxLines: 1,
                                    style: base.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: tailX - _tail,
                top: tailAtTop ? -_tail + 1 : null,
                bottom: tailAtTop ? null : -_tail + 1,
                child: CustomPaint(
                  size: const Size(_tail * 2, _tail),
                  painter: _TailPainter(color: panel, pointsUp: tailAtTop),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TailPainter extends CustomPainter {
  const _TailPainter({required this.color, required this.pointsUp});

  final Color color;
  final bool pointsUp;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    if (pointsUp) {
      path
        ..moveTo(0, size.height)
        ..lineTo(size.width / 2, 0)
        ..lineTo(size.width, size.height);
    } else {
      path
        ..moveTo(0, 0)
        ..lineTo(size.width / 2, size.height)
        ..lineTo(size.width, 0);
    }
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TailPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.pointsUp != pointsUp;
}

/// Green DROPOFF pin: a green disc with a white centre.
class _DropoffPin extends StatelessWidget {
  const _DropoffPin();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: _dropoffPin,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 5)],
        ),
        child: Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// Blue PICKUP pin: the user's position, a blue dot with a white ring and a
/// translucent cone showing the direction they face.
class _PickupPin extends StatelessWidget {
  const _PickupPin();

  static const double _dot = 22;
  static const double _cone = 26;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: _dot + _cone,
        height: _dot,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              top: 0,
              child: CustomPaint(
                size: const Size(_cone + _dot / 2, _dot),
                painter: const _ConePainter(),
              ),
            ),
            Positioned(
              left: _cone,
              top: 0,
              child: Container(
                width: _dot,
                height: _dot,
                decoration: BoxDecoration(
                  color: _pickupPin,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: const [
                    BoxShadow(color: Color(0x40000000), blurRadius: 5),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConePainter extends CustomPainter {
  const _ConePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final apex = Offset(size.width, size.height / 2);
    final path = Path()
      ..moveTo(apex.dx, apex.dy)
      ..lineTo(0, 0)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          colors: [
            _pickupPin.withValues(alpha: 0),
            _pickupPin.withValues(alpha: 0.35),
          ],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_ConePainter oldDelegate) => false;
}
