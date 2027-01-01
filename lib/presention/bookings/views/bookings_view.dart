import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/accessibility/tc_focus_on_open.dart';
import '../../../core/availability/bookings_feature.dart';
import '../../../core/constans/app_icons.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../home/views/client_nav_items.dart';

/// Bookings (the Bookings tab).
///
/// "Request a person", then the client's bookings. Until bookings come from
/// the API it shows the design's one confirmed booking, which opens C28 ·
/// Booking confirmed & status.
class BookingsView extends StatelessWidget {
  const BookingsView({super.key});

  /// Figma: space above the title, below the status bar.
  static const double _top = TcSpacing.s20;

  /// Figma: title → Request a person → booking.
  static const double _titleGap = 13;
  static const double _cardGap = 14;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    return TcSystemUiRegion(
      // The phone's navigation bar continues the bottom nav.
      navigationBarColor: colors.bgSurfaceRaised,
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    TcSpacing.s24 * scale,
                    _top * scale,
                    TcSpacing.s24 * scale,
                    TcSpacing.s24 * scale,
                  ),
                  child: TcContentWidth(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TcFocusOnOpen(
                          child: Text(
                            LocaleKeys.bookingsTitle.tr(),
                            style: context.tcText.titleLarge.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        SizedBox(height: _titleGap * scale),
                        _RequestPersonCard(
                          onTap: () =>
                              openBookings(context, RouteNames.requestPerson),
                        ),
                        // The design's sample booking.
                        if (BookingsFeature.isEnabled) ...[
                          SizedBox(height: _cardGap * scale),
                          _BookingCard(
                            status: LocaleKeys.bookingsConfirmed.tr(),
                            title: LocaleKeys.bookingsSampleTitle.tr(),
                            details: LocaleKeys.bookingsSampleDetails.tr(),
                            onTap: () =>
                                openBookings(context, RouteNames.bookingStatus),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            TcBottomNav(
              items: clientNavItems(),
              currentIndex: ClientNavTab.bookings,
              onTap: (index) => openClientTab(
                context,
                current: ClientNavTab.bookings,
                target: index,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A 152-high `bg/brand` card: "+ Request a person", centred.
class _RequestPersonCard extends StatelessWidget {
  const _RequestPersonCard({required this.onTap});

  final VoidCallback onTap;

  static const double _height = 152;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final label = LocaleKeys.bookingsRequestPerson.tr();

    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: colors.bgBrand,
        borderRadius: TcRadius.lgAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: _height * scale),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: TcSpacing.s16 * scale),
              child: Center(
                child: TcWholeWords(
                  sidePadding: TcSpacing.s16 * scale,
                  minSidePadding: TcSpacing.s8,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: TcSpacing.s8 * scale,
                    children: [
                      TcIcon(AppIcons.plus, color: colors.textOnBrand),
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: context.tcText.labelLarge.copyWith(
                            color: colors.textOnBrand,
                          ),
                        ),
                      ),
                    ],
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

/// One booking: its status, who and when, then what, where and the price.
/// Read and tapped as one element.
class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.status,
    required this.title,
    required this.details,
    required this.onTap,
  });

  final String status;
  final String title;
  final String details;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: TcRadius.lgAll,
            boxShadow: TcShadows.elevation1(c.shadow),
          ),
          child: Material(
            color: c.bgSurfaceRaised,
            shape: RoundedRectangleBorder(
              borderRadius: TcRadius.lgAll,
              side: BorderSide(color: c.borderSubtle),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                // Figma: 16 inside the 1px outline.
                padding: EdgeInsets.all(TcSpacing.s16 * scale + 1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: TcSpacing.s8 * scale,
                  children: [
                    TcStatusChip(
                      icon: AppIcons.check,
                      label: status,
                      background: c.bgSuccessSubtle,
                      foreground: c.textSuccess,
                    ),
                    Text(
                      title,
                      style: t.labelLarge.copyWith(color: c.textPrimary),
                    ),
                    Text(
                      details,
                      style: t.bodyMedium.copyWith(color: c.textSecondary),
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
