import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/di/di.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/map/map_tile_source.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../trip_map/views/trip_route_map.dart';
import '../../trip_map/views_model/trip_info.dart';
import '../../trip_map/views_model/trip_route.dart';
import '../views_model/pickup_info.dart';
import 'pickup_colors.dart';

/// To pickup: the way to the client on the map, with how long it takes, the
/// client, call and message buttons, Cancel and "I've arrived" on a card at
/// the bottom.
///
/// The map is the real, interactive one of the trip map. Until trips come from
/// the API the screen shows the design's sample client and route.
class ToPickupView extends StatelessWidget {
  const ToPickupView({super.key, this.pickup, this.trip, this.route});

  final PickupInfo? pickup;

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

  /// Where the driver is on the sample route (an index into its points):
  /// just past the delay label.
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
    final pickup = this.pickup ?? PickupInfo.designSample();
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
                child: _PickupPanel(pickup: pickup, colors: colors),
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
                dimension: ToPickupView._backVisual * scale,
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

/// The card at the bottom: the time and the two round buttons, the client
/// with Cancel, then the "I've arrived" button.
class _PickupPanel extends StatelessWidget {
  const _PickupPanel({required this.pickup, required this.colors});

  final PickupInfo pickup;
  final PickupColors colors;

  /// Figma (the frame is 390 wide): 20 from both sides, the time's line starts
  /// 18 below the card's top.
  static const double _side = 20;
  static const double _top = 18;

  /// Figma: the round buttons are 50 across, 12 apart, and sit 8 below the
  /// time's line.
  static const double _roundTop = 8;

  /// Figma: in Arabic the round buttons sit 12 below the time's line, and the
  /// client row 15 below the distance's.
  static const double _arabicRoundTop = 12;
  static const double _arabicTimeToClient = 15;
  static const double _roundGap = 12;
  static const double _round = 50;

  /// Figma: the client row starts 13 below the distance's line, and the
  /// button 14 below the avatar.
  static const double _timeToClient = 13;
  static const double _clientToButton = 14;
  static const double _bottom = 19;

  /// Figma: the primary button is 58 tall.
  static const double _buttonHeight = 58;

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
                _TimeRow(pickup: pickup, colors: colors),
                SizedBox(
                  height:
                      (context.isRtl ? _arabicTimeToClient : _timeToClient) *
                          scale,
                ),
                _ClientRow(pickup: pickup, colors: colors),
                SizedBox(height: _clientToButton * scale),
                _FilledPillButton(
                  label: LocaleKeys.toPickupArrived.tr(),
                  colors: colors,
                  minHeight: _buttonHeight,
                  // The trip isn't started from here yet.
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "6 min" over "2.4 km to pickup" on the start side, and the call and message
/// buttons on the end side.
class _TimeRow extends StatelessWidget {
  const _TimeRow({required this.pickup, required this.colors});

  final PickupInfo pickup;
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

  @override
  Widget build(BuildContext context) {
    final t = context.tcText;
    final scale = context.tcScale;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _PickupPanel._roundGap * scale,
      children: [
        Expanded(
          child: MergeSemantics(
            child: Semantics(
              label: pickup.tripSemantics,
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        top: (context.isRtl ? 0 : _timeNudge) * scale,
                      ),
                      child: Text(
                        pickup.eta,
                        style: t.display.copyWith(
                          color: colors.ink,
                          letterSpacing: 0,
                          fontSize: context.isRtl ? _arabicTimeSize : null,
                        ),
                      ),
                    ),
                    Text(
                      pickup.distance,
                      style: t.bodyLarge.copyWith(
                        color: colors.ink,
                        fontSize:
                            context.isRtl ? _arabicDistanceSize : _distanceSize,
                        // Arabic keeps Cairo's own line height.
                        height: context.isRtl
                            ? null
                            : _distanceLine / _distanceSize,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(
            top: (context.isRtl
                    ? _PickupPanel._arabicRoundTop
                    : _PickupPanel._roundTop) *
                scale,
          ),
          child: Row(
            spacing: _PickupPanel._roundGap * scale,
            children: [
              _RoundButton(
                icon: AppIcons.phone,
                label: LocaleKeys.toPickupCallSemantics.tr(),
                colors: colors,
              ),
              _RoundButton(
                icon: AppIcons.message,
                label: LocaleKeys.toPickupMessageSemantics.tr(),
                colors: colors,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A round icon button: call or message.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.colors,
  });

  final String icon;
  final String label;
  final PickupColors colors;

  @override
  Widget build(BuildContext context) {
    final size = _PickupPanel._round * context.tcScale;
    final ring = colors.circleRing;

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      // Call and message aren't linked from here yet.
      onTap: () {},
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: SizedBox.square(
          dimension: size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.circle,
              shape: BoxShape.circle,
              border: ring == null ? null : Border.all(color: ring),
            ),
            child: Center(child: TcIcon(icon, color: colors.accent)),
          ),
        ),
      ),
    );
  }
}

/// The client's avatar, name and rating, and Cancel.
class _ClientRow extends StatelessWidget {
  const _ClientRow({required this.pickup, required this.colors});

  final PickupInfo pickup;
  final PickupColors colors;

  static const double _avatar = 60;
  static const double _avatarToName = 14;

  /// Figma: the star's box is 24 across, its drawn star 20, and the rating
  /// starts 7 after the box; the star's box starts 2 before the name.
  static const double _starNudge = 2;
  static const double _starToRating = 7;

  /// Figma: the name is 22.7 on a 28 line, over the rating's 24.
  static const double _nameSize = 22.7;
  static const double _nameLine = 28;

  /// Figma: in Arabic the name is 20.4, on Cairo's own line height.
  static const double _arabicNameSize = 20.4;

  /// Figma: at 100% the name, the rating's row and Cancel fit beside the
  /// avatar in about 240 (the name 147, Cancel 93); with larger text, or on a
  /// narrow screen, Cancel moves under the client instead of squeezing him.
  static const double _besideWidth = 240;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final cancel = _OutlinedPillButton(
      label: LocaleKeys.toPickupCancel.tr(),
      colors: colors,
      // Cancelling isn't linked from here yet.
      onPressed: () {},
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final needed =
            (_avatar + 2 * _avatarToName) * scale + _besideWidth * textScale;
        if (constraints.maxWidth < needed) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: TcSpacing.s12 * scale,
            children: [
              _client(context),
              Align(alignment: AlignmentDirectional.centerEnd, child: cancel),
            ],
          );
        }
        return Row(
          spacing: _avatarToName * scale,
          children: [Expanded(child: _client(context)), cancel],
        );
      },
    );
  }

  /// The avatar with the name and the rating, read as one thing.
  Widget _client(BuildContext context) {
    final t = context.tcText;
    final scale = context.tcScale;
    final rating = t.titleLarge.copyWith(color: colors.ink, letterSpacing: 0);
    // Arabic keeps Cairo's own taller line: the frame's client row is 12
    // taller than the avatar there, so the button sits 20 below it.
    final name = rating.copyWith(
      fontWeight: FontWeight.w500,
      fontSize: context.isRtl ? _arabicNameSize : _nameSize,
      height: context.isRtl ? null : _nameLine / _nameSize,
    );

    return MergeSemantics(
      child: Semantics(
        label: pickup.clientSemantics,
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
                      pickup.initial,
                      style: t.titleLarge.copyWith(
                        color: colors.onAvatar,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pickup.clientName, style: name),
                    Transform.translate(
                      offset: Offset(
                        (context.isRtl ? 1 : -1) * _starNudge * scale,
                        0,
                      ),
                      child: Row(
                        spacing: _starToRating * scale,
                        children: [
                          TcIcon(AppIcons.starFilled, color: colors.ink),
                          Flexible(child: Text(pickup.rating, style: rating)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cancel: an outlined pill in the danger colour.
class _OutlinedPillButton extends StatelessWidget {
  const _OutlinedPillButton({
    required this.label,
    required this.colors,
    required this.onPressed,
  });

  final String label;
  final PickupColors colors;
  final VoidCallback onPressed;

  /// Figma: 46 tall, 2 outline, 22 from the outline to the text.
  static const double _height = 46;
  static const double _padding = 20;
  static const double _outline = 2;

  /// Figma: the Arabic label is 13.3, bold.
  static const double _arabicLabelSize = 13.3;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;
    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(
          Size(TcSizes.touchMin * scale, _height * scale),
        ),
        padding: WidgetStatePropertyAll(
          EdgeInsetsDirectional.symmetric(horizontal: _padding * scale),
        ),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        side: WidgetStatePropertyAll(
          BorderSide(color: colors.cancelBorder, width: _outline),
        ),
        foregroundColor: WidgetStatePropertyAll(colors.cancelText),
        textStyle: WidgetStatePropertyAll(
          context.isRtl
              ? context.tcText.labelMedium.copyWith(
                  fontSize: _arabicLabelSize,
                  fontWeight: FontWeight.w700,
                )
              : context.tcText.labelMedium,
        ),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        splashFactory: NoSplash.splashFactory,
        // The pill is drawn 46 tall; its tap area is 48.
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      child: Text(label),
    );
  }
}

/// "I've arrived": a filled pill the width of the card.
class _FilledPillButton extends StatelessWidget {
  const _FilledPillButton({
    required this.label,
    required this.colors,
    required this.minHeight,
    required this.onPressed,
  });

  final String label;
  final PickupColors colors;
  final double minHeight;
  final VoidCallback onPressed;

  /// Figma: the Arabic label is 16.8, bold.
  static const double _arabicLabelSize = 16.8;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: onPressed,
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(
            Size(TcSizes.touchPrimary * scale, minHeight * scale),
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
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          elevation: const WidgetStatePropertyAll(0),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
