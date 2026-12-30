import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/di/di.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/map/map_tile_source.dart';
import '../../../core/theme/theme.dart';
import '../../../core/trips/trip_ending_service.dart';
import '../../../core/widgets/widgets.dart';
import '../../to_pickup/views/pickup_colors.dart';
import '../../trip_map/views/trip_route_map.dart';
import '../../trip_map/views_model/trip_info.dart';
import '../../trip_map/views_model/trip_route.dart';
import '../views_model/in_trip_info.dart';
import 'end_trip_flow.dart';

/// In trip: the route on the map with the time and distance left, the
/// destination, a progress bar, the person on the trip, a call button and
/// "End trip" on a card at the bottom.
///
/// "End trip" asks for confirmation before anything ends (see
/// [startEndTripFlow]). The map is the real, interactive one of the trip map.
/// Until trips come from the API the screen shows the design's sample trip
/// and route.
class InTripView extends StatelessWidget {
  const InTripView({super.key, this.info, this.trip, this.route});

  final InTripInfo? info;

  /// What the map labels say (delay and total time).
  final TripInfo? trip;
  final TripRoute? route;

  /// Figma: the card's rounded top corners show the map beside them, so the
  /// map reaches this far below the top of the card.
  static const double _mapBehindPanel = TcRadius.xl;

  /// Space around the route when the map first shows it: below the Back
  /// button and the delay label, and clear of the card.
  static const double _mapTop = 110;
  static const double _mapMargin = 40;

  /// Where the car is on the sample route (an index into its points): just
  /// past the delay label, as on To pickup.
  static const int _positionIndex = 20;

  /// The card never takes more than this share of the screen's height.
  static const double _panelMaxShare = 0.65;

  /// Figma: the Back button is 44 across and sits 16 from the start and 5
  /// below the status bar; its tap area is 48.
  static const double _backVisual = 44;
  static const double _backStart = 14;
  static const double _backTop = 3;

  @override
  Widget build(BuildContext context) {
    final colors = PickupColors.of(context);
    final scale = context.tcScale;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final info = this.info ?? InTripInfo.designSample();
    final trip = this.trip ?? TripInfo.designSample();
    final route = this.route ?? TripRoute.designSample();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: colors.panel,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: colors.panel,
        body: Column(
          children: [
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    bottom: -_mapBehindPanel,
                    child: TripRouteMap(
                      route: route,
                      trip: trip,
                      tileSource: getIt<MapTileSource>(),
                      palette: isDark
                          ? TripMapPalette.pickupDark
                          : TripMapPalette.pickupLight,
                      positionIndex: _positionIndex,
                      // The Back button is at the start, so the attribution
                      // takes the other top corner.
                      attributionAlignment: context.isRtl
                          ? Alignment.topLeft
                          : Alignment.topRight,
                      padding: EdgeInsets.fromLTRB(
                        _mapMargin,
                        _mapTop * scale + MediaQuery.paddingOf(context).top,
                        _mapMargin,
                        _mapBehindPanel + _mapMargin,
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: 0,
                    start: _backStart * scale,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: EdgeInsets.only(top: _backTop * scale),
                        child: _BackButton(colors: colors),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // With very large text the card scrolls instead of pushing the map
            // off the screen.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * _panelMaxShare,
              ),
              child: SingleChildScrollView(
                child: _TripPanel(info: info, colors: colors),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Back: a round button in the card's colour, over the map.
class _BackButton extends StatelessWidget {
  const _BackButton({required this.colors});

  final PickupColors colors;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;
    return Semantics(
      button: true,
      label: LocaleKeys.commonBack.tr(),
      excludeSemantics: true,
      onTap: () => Navigator.maybePop(context),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.maybePop(context),
        child: SizedBox.square(
          dimension: TcSizes.touchMin * scale,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.panel,
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: SizedBox.square(
                dimension: InTripView._backVisual * scale,
                child: Center(
                  child: TcIcon(
                    AppIcons.chevronLeft,
                    color: colors.ink,
                    matchTextDirection: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The card at the bottom: time and destination, the progress bar, the person
/// with the call button, then "End trip".
class _TripPanel extends StatelessWidget {
  const _TripPanel({required this.info, required this.colors});

  final InTripInfo info;
  final PickupColors colors;

  /// Figma (the frame is 390 wide): 20 from both sides, the time's line starts
  /// 18 below the card's top.
  static const double _side = 20;
  static const double _top = 18;

  /// Figma: the bar is 13 below the distance's line (15 in Arabic), the
  /// person 14 below the bar, and the button 14 below the person.
  static const double _summaryToBar = 13;
  static const double _arabicSummaryToBar = 12.3;
  static const double _barToClient = 14;
  static const double _clientToButton = 14;
  static const double _bottom = 19;

  /// Figma: the primary button is 58 tall.
  static const double _buttonHeight = 58;

  /// Figma: the Arabic label is 16.8, bold.
  static const double _arabicLabelSize = 16.8;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.panel,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(TcRadius.xl),
        ),
      ),
      child: SafeArea(
        top: false,
        child: TcContentWidth(
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              _side * scale,
              _top * scale,
              _side * scale,
              _bottom * scale,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SummaryRow(info: info, colors: colors),
                SizedBox(
                  height:
                      (context.isRtl ? _arabicSummaryToBar : _summaryToBar) *
                          scale,
                ),
                _ProgressBar(info: info, colors: colors),
                SizedBox(height: _barToClient * scale),
                _ClientRow(info: info, colors: colors),
                SizedBox(height: _clientToButton * scale),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => startEndTripFlow(
                      context,
                      tripId: info.tripId,
                      reporterName: info.firstName,
                    ),
                    style: ButtonStyle(
                      minimumSize: WidgetStatePropertyAll(
                        Size(
                          TcSizes.touchPrimary * scale,
                          _buttonHeight * scale,
                        ),
                      ),
                      padding: WidgetStatePropertyAll(
                        EdgeInsetsDirectional.symmetric(
                          horizontal: TcSpacing.s24 * scale,
                          vertical: TcSpacing.s8 * scale,
                        ),
                      ),
                      shape: const WidgetStatePropertyAll(StadiumBorder()),
                      backgroundColor: WidgetStatePropertyAll(colors.primary),
                      foregroundColor: WidgetStatePropertyAll(colors.onPrimary),
                      textStyle: WidgetStatePropertyAll(
                        context.isRtl
                            ? context.tcText.labelLarge.copyWith(
                                fontSize: _arabicLabelSize,
                                fontWeight: FontWeight.w700,
                              )
                            : context.tcText.labelLarge,
                      ),
                      overlayColor: const WidgetStatePropertyAll(
                        Colors.transparent,
                      ),
                      splashFactory: NoSplash.splashFactory,
                      elevation: const WidgetStatePropertyAll(0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      LocaleKeys.inTripEndTrip.tr(),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "26 min" over "11.0 km left" on the start side, "Destination" over the
/// hospital's name on the end side.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.info, required this.colors});

  final InTripInfo info;
  final PickupColors colors;

  /// Figma: the time sits 1 lower in its line than the text style puts it; the
  /// distance is 17.3 on a 22 line.
  static const double _timeNudge = 1;
  static const double _distanceSize = 17.3;
  static const double _distanceLine = 22;

  /// Figma: the Arabic frames set the time in 29 and the distance in 15.2,
  /// on Cairo's own line heights.
  static const double _arabicTimeSize = 29;
  static const double _arabicDistanceSize = 15.2;

  /// Figma: "Destination" is 13.3 on a 16 line and the name 16.2 on a 20
  /// line, bold; the label's line starts 16 below the card's text top.
  static const double _labelSize = 13.3;
  static const double _labelLine = 16;
  static const double _nameSize = 16.2;
  static const double _nameLine = 20;
  static const double _destinationTop = 16;

  /// Figma: the Arabic frames set "Destination" in 11.5 and the name in 12.9,
  /// on Cairo's own line heights, the label's line 14.5 below the text top.
  static const double _arabicLabelSize = 11.5;
  static const double _arabicNameSize = 12.9;
  static const double _arabicDestinationTop = 14.5;

  @override
  Widget build(BuildContext context) {
    final t = context.tcText;
    final scale = context.tcScale;

    final timeText = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: (context.isRtl ? 0 : _timeNudge) * scale,
          ),
          child: Text(
            info.remaining,
            style: t.display.copyWith(
              color: colors.ink,
              letterSpacing: 0,
              fontSize: context.isRtl ? _arabicTimeSize : null,
            ),
          ),
        ),
        Text(
          info.distanceLeft,
          style: t.bodyLarge.copyWith(
            color: colors.ink,
            fontSize: context.isRtl ? _arabicDistanceSize : _distanceSize,
            // Arabic keeps Cairo's own line height.
            height: context.isRtl ? null : _distanceLine / _distanceSize,
          ),
        ),
      ],
    );

    final destination = Padding(
      padding: EdgeInsets.only(
        top: (context.isRtl ? _arabicDestinationTop : _destinationTop) * scale,
      ),
      child: MergeSemantics(
        child: Semantics(
          label:
              '${LocaleKeys.inTripDestinationLabel.tr()}, ${info.destination}',
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  LocaleKeys.inTripDestinationLabel.tr(),
                  style: t.caption.copyWith(
                    color: colors.muted,
                    fontSize: context.isRtl ? _arabicLabelSize : _labelSize,
                    // Arabic keeps Cairo's own line height.
                    height: context.isRtl ? null : _labelLine / _labelSize,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  info.destination,
                  textAlign: TextAlign.end,
                  style: t.bodyMedium.copyWith(
                    color: colors.ink,
                    fontSize: context.isRtl ? _arabicNameSize : _nameSize,
                    height: context.isRtl ? null : _nameLine / _nameSize,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // Long-pressing the time switches the fake "end trip" failure on and off
    // (debug builds only), so the error popup can be tried. Screen readers
    // don't see the gesture.
    final timeBox = MergeSemantics(
      child: Semantics(
        label: info.tripSemantics,
        child: ExcludeSemantics(
          child: kDebugMode
              ? GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onLongPress: () {
                    final failing = FakeTripEndingService.toggleFailing();
                    debugPrint(
                      'Fake end-trip failure: ${failing ? 'ON' : 'off'}',
                    );
                    HapticFeedback.mediumImpact();
                  },
                  child: timeText,
                )
              : timeText,
        ),
      ),
    );

    // Time on the start side, destination on the end side; with larger text
    // the destination moves under the time instead of squeezing it.
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: TcSpacing.s12 * scale,
      runSpacing: TcSpacing.s8 * scale,
      children: [timeBox, destination],
    );
  }
}

/// How much of the trip is done: a track with the done part from the start.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.info, required this.colors});

  final InTripInfo info;
  final PickupColors colors;

  /// Figma: 8 tall, fully rounded.
  static const double _height = 8;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;
    return Semantics(
      value: info.progressSemantics,
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: TcRadius.fullAll,
          child: SizedBox(
            height: _height * scale,
            child: Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: colors.cancelBorder)),
                Positioned.fill(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: info.progress.clamp(0.0, 1.0),
                      heightFactor: 1,
                      // Fills the share of the track (the factors only set
                      // the largest size).
                      child: SizedBox.expand(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: TcRadius.fullAll,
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
    );
  }
}

/// The avatar, the name and the status, and the call button.
class _ClientRow extends StatelessWidget {
  const _ClientRow({required this.info, required this.colors});

  final InTripInfo info;
  final PickupColors colors;

  static const double _avatar = 48;
  static const double _avatarToName = 12;
  static const double _call = 46;

  /// Figma: the name is 18.4 on a 22 line and the status 13.3 on a 16 line;
  /// the pair is centred on the avatar.
  static const double _nameSize = 18.4;
  static const double _nameLine = 22;
  static const double _statusSize = 13.3;
  static const double _statusLine = 16;

  /// Figma: in Arabic the name is 16.7 on a 19.8 line and the status 12.8 on
  /// a 23.3 line (the pair still fits the avatar's 48).
  static const double _arabicNameSize = 16.7;
  static const double _arabicNameLine = 19.8;
  static const double _arabicStatusSize = 12.8;
  static const double _arabicStatusLine = 23.3;
  static const double _arabicDrop = 2.4;

  @override
  Widget build(BuildContext context) {
    final t = context.tcText;
    final scale = context.tcScale;

    return Row(
      spacing: _avatarToName * scale,
      children: [
        Expanded(
          child: MergeSemantics(
            child: Semantics(
              label: info.clientSemantics,
              child: ExcludeSemantics(
                child: Row(
                  spacing: _avatarToName * scale,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.avatar,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(
                        dimension: _avatar * scale,
                        child: Center(
                          child: Text(
                            info.initial,
                            style: t.titleMedium.copyWith(
                              color: colors.onAvatar,
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        // Figma: in Arabic the pair sits 2.4 lower than centred.
                        padding: EdgeInsets.only(
                          top: (context.isRtl ? _arabicDrop * 2 : 0) * scale,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              info.clientName,
                              style: t.bodyLarge.copyWith(
                                color: colors.ink,
                                fontSize:
                                    context.isRtl ? _arabicNameSize : _nameSize,
                                height: context.isRtl
                                    ? _arabicNameLine / _arabicNameSize
                                    : _nameLine / _nameSize,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              info.status,
                              style: t.bodyMedium.copyWith(
                                color: colors.muted,
                                fontSize: context.isRtl
                                    ? _arabicStatusSize
                                    : _statusSize,
                                height: context.isRtl
                                    ? _arabicStatusLine / _arabicStatusSize
                                    : _statusLine / _statusSize,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        _CallButton(colors: colors, size: _call * scale),
      ],
    );
  }
}

/// The round call button.
class _CallButton extends StatelessWidget {
  const _CallButton({required this.colors, required this.size});

  final PickupColors colors;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ring = colors.circleRing;
    return Semantics(
      button: true,
      label: LocaleKeys.toPickupCallSemantics.tr(),
      excludeSemantics: true,
      // Calling isn't linked from here yet.
      onTap: () {},
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: SizedBox.square(
          // The circle is 46; the tap area is at least 48.
          dimension: size < TcSizes.touchMin ? TcSizes.touchMin : size,
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: SizedBox.square(
              dimension: size,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.circle,
                  shape: BoxShape.circle,
                  border: ring == null ? null : Border.all(color: ring),
                ),
                child: Center(
                  child: TcIcon(AppIcons.phone, color: colors.accent),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
