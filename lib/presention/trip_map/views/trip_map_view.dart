import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/constans/app_images.dart';
import '../../../core/di/di.dart';
import '../../../core/map/map_tile_source.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../views_model/trip_info.dart';
import '../views_model/trip_route.dart';
import 'trip_route_map.dart';

/// The trip map: the driver's route on the map, with the car, the driver and
/// the booking button on a card at the bottom.
///
/// The map is a real, interactive one, described to screen readers by its
/// times. Until trips come from the API it shows the design's sample driver
/// and a sample route.
class TripMapView extends StatelessWidget {
  const TripMapView({super.key, this.trip, this.route});

  final TripInfo? trip;
  final TripRoute? route;

  /// Figma: the card's rounded top corners show the map beside them, so the
  /// map reaches this far below the top of the card.
  static const double _mapBehindPanel = TcRadius.xl;

  /// Space around the route when the map first shows it: below the Back
  /// button and the 9 min label, and clear of the card (and the map's part
  /// behind it).
  static const double _mapTop = 110;
  static const double _mapMargin = 40;

  /// With large text the card may cover this much of the screen; the rest of
  /// its content scrolls above the button.
  static const double _maxPanelShare = .7;

  /// Figma: space between the status bar and the Back button.
  static const double _backTop = 5;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final trip = this.trip ?? TripInfo.designSample();
    final route = this.route ?? TripRoute.designSample();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconBrightness = isDark ? Brightness.light : Brightness.dark;

    // The map is light in both themes, so the status bar keeps dark icons;
    // the navigation bar blends into the card.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: colors.bgSurfaceRaised,
        systemNavigationBarIconBrightness: iconBrightness,
      ),
      child: Scaffold(
        backgroundColor: colors.bgSurfaceRaised,
        body: LayoutBuilder(
          builder: (context, screen) => Column(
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
                      start: TcSpacing.s8 * scale,
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: EdgeInsets.only(top: _backTop * scale),
                          child: const _BackButton(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: screen.maxHeight * _maxPanelShare,
                ),
                child: _TripPanel(trip: trip),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Back, in the map's dark ink (the map is light in both themes).
class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    final size = TcSizes.touchMin * context.tcScale;
    return MergeSemantics(
      child: Semantics(
        label: LocaleKeys.commonBack.tr(),
        child: IconButton(
          onPressed: () => Navigator.maybePop(context),
          padding: EdgeInsets.zero,
          constraints: BoxConstraints.tight(Size.square(size)),
          style: const ButtonStyle(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: TcIcon(
            AppIcons.chevronLeft,
            color: TcColors.light.textPrimary,
            matchTextDirection: true,
          ),
        ),
      ),
    );
  }
}

/// The card at the bottom: plate and car on the first row, the driver under
/// it, then the booking button.
class _TripPanel extends StatelessWidget {
  const _TripPanel({required this.trip});

  final TripInfo trip;

  /// Figma: the light card is see-through at its top edge and turns solid
  /// over this height.
  static const double _fadeHeight = 60;
  static const double _fadeStartOpacity = 0.89;

  /// Figma (the frame is 390 wide): the plate, driver and car sit 17 from the
  /// start, and the car 20 from the end.
  static const double _start = 17;
  static const double _carEnd = 20;
  static const double _carTop = 38;
  static const double _carWidth = 148;
  static const double _carHeight = 78;

  /// Figma: the plate's line starts here (the car's top is [_carTop]).
  static const double _textTop = 41;

  /// Figma: the car row ends 27 above the photo and the photo's row (the
  /// name and rating are 8 taller than the photo, top and bottom) ends 36
  /// above the button.
  static const double _carToDriver = 17;
  static const double _driverToButton = 26;

  /// Figma: the button is 342 wide at x 22 in every language, so it isn't
  /// centred.
  static const double _buttonLeft = 22;
  static const double _buttonRight = 26;
  static const double _bottom = 19;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = c.bgSurfaceRaised;

    return Stack(
      children: [
        Positioned.fill(
          top: _fadeHeight * scale,
          child: ColoredBox(color: color),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: _fadeHeight * scale,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(TcRadius.xl),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color.withValues(alpha: isDark ? 1 : _fadeStartOpacity),
                  color,
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: TcContentWidth(
            child: Padding(
              padding: EdgeInsets.only(bottom: _bottom * scale),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _CarRow(trip: trip),
                          SizedBox(height: _carToDriver * scale),
                          _DriverRow(trip: trip),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: _driverToButton * scale),
                  Padding(
                    padding: EdgeInsets.only(
                      left: _buttonLeft * scale,
                      right: _buttonRight * scale,
                    ),
                    child: TcButton(
                      label: LocaleKeys.tripMapYourBooking.tr(),
                      // The Arabic frames keep this label in English, in
                      // Inter, so it keeps Inter's look and line height.
                      labelStyle: context.isRtl
                          ? TcTextStyles.english.labelLarge
                          : null,
                      onPressed: () => Navigator.of(
                        context,
                      ).pushNamed(RouteNames.bookingStatus),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Plate and make on the start side, the car on the end side.
class _CarRow extends StatelessWidget {
  const _CarRow({required this.trip});

  final TripInfo trip;

  /// Figma: the plate is 30 on a 40 line; the make and colour line is
  /// 20.5 on a 28 line.
  static const double _plateSize = 30;
  static const double _plateLine = 40;
  static const double _vehicleSize = 20.5;
  static const double _vehicleLine = 28;

  /// How much the plate may shrink to stay beside the car.
  static const double _minPlateScale = .8;

  @override
  Widget build(BuildContext context) {
    final t = context.tcText;
    final scale = context.tcScale;
    final ink = _ink(context);

    final plateStyle = t.display.copyWith(
      color: ink,
      fontSize: _plateSize,
      height: _plateLine / _plateSize,
      letterSpacing: 0,
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // A plate number is never split.
        TcWholeWords(
          oneLine: true,
          child: Text(trip.plate, style: plateStyle),
        ),
        TcWholeWords(
          child: Text(
            trip.vehicle,
            style: t.bodyLarge.copyWith(
              color: ink,
              fontSize: _vehicleSize,
              height: _vehicleLine / _vehicleSize,
            ),
          ),
        ),
      ],
    );
    final car = Image.asset(
      AppImages.tripCar,
      width: _TripPanel._carWidth * scale,
      height: _TripPanel._carHeight * scale,
    );

    return MergeSemantics(
      child: Semantics(
        label: trip.carSemantics,
        child: ExcludeSemantics(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final room = constraints.maxWidth -
                  (_TripPanel._start +
                          _TripPanel._carEnd +
                          _TripPanel._carWidth) *
                      scale;
              final plate = measureText(context, trip.plate, plateStyle).line;
              if (room < plate * _minPlateScale) {
                return _stacked(scale, words, car);
              }
              return SizedBox(
                height: (_TripPanel._carTop + _TripPanel._carHeight) * scale,
                child: Stack(
                  children: [
                    PositionedDirectional(
                      start: _TripPanel._start * scale,
                      top: _TripPanel._textTop * scale,
                      end: (_TripPanel._carEnd + _TripPanel._carWidth) * scale,
                      child: words,
                    ),
                    PositionedDirectional(
                      end: _TripPanel._carEnd * scale,
                      top: _TripPanel._carTop * scale,
                      child: car,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// With large text the car goes under the plate.
  Widget _stacked(double scale, Widget words, Widget car) => Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          _TripPanel._start * scale,
          TcSpacing.s16 * scale,
          _TripPanel._carEnd * scale,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: TcSpacing.s8 * scale,
          children: [
            words,
            Align(alignment: AlignmentDirectional.centerEnd, child: car),
          ],
        ),
      );
}

/// The driver's photo, name and rating.
class _DriverRow extends StatelessWidget {
  const _DriverRow({required this.trip});

  final TripInfo trip;

  static const double _photo = 60;
  static const double _star = 36;
  static const double _nameToRating = 7;

  /// Figma: the name and rating sit 2 above the photo's centre.
  static const double _lift = 5;

  @override
  Widget build(BuildContext context) {
    final t = context.tcText;
    final scale = context.tcScale;
    final ink = _ink(context);
    final style = t.titleLarge.copyWith(
      color: ink,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
    );

    return MergeSemantics(
      child: Semantics(
        label: trip.driverSemantics,
        child: ExcludeSemantics(
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: _TripPanel._start * scale,
            ),
            child: TcWordRow(
              gap: TcSpacing.s12 * scale,
              stackedGap: TcSpacing.s8 * scale,
              leading: Image.asset(
                AppImages.tripDriver,
                width: _photo * scale,
                height: _photo * scale,
              ),
              child: Padding(
                padding: EdgeInsets.only(bottom: _lift * scale),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trip.driverName, style: style),
                    SizedBox(height: _nameToRating * scale),
                    Row(
                      spacing: TcSpacing.s8 * scale,
                      children: [
                        TcIcon(AppIcons.starFilled, size: _star, color: ink),
                        Text(trip.rating, style: style),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma sets this card's text in pure black (light) and white (dark), not in
/// `text/primary`.
Color _ink(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black;
