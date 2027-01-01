import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// What the report sheet needs to know about the assistant it is about.
class ReportSheetArgs {
  const ReportSheetArgs({required this.assistantName, this.tripId});

  /// Peter, as on C28 and C30. The value is the design's sample until
  /// bookings come from the API.
  factory ReportSheetArgs.designSample() =>
      ReportSheetArgs(assistantName: LocaleKeys.reportSheetSampleName.tr());

  /// First name of the assistant.
  final String assistantName;

  /// The trip the report is about, when it is opened from a trip (after
  /// ending it). Null when it is opened from a booking, as on C28 and C30.
  /// The report forms aren't designed yet, so nothing sends it anywhere; it
  /// is here for the form to submit with the report.
  final String? tripId;
}

/// Opens C36 · Report or block sheet over the current screen.
///
/// Completes when the sheet closes (Cancel or a tap outside).
Future<void> showReportSheet(
  BuildContext context, {
  required ReportSheetArgs args,
}) {
  final colors = context.tcColors;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // The sheet paints its own background from the current theme, so it
    // follows a light/dark switch while it is open.
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: colors.bgOverlay.withValues(alpha: ReportSheet.scrim),
    // Doesn't stretch across a tablet.
    constraints: const BoxConstraints(maxWidth: TcSizes.contentMaxWidth),
    builder: (sheetContext) => ConstrainedBox(
      // Never taller than the space under the status bar, so a tall sheet
      // (large text) scrolls instead of covering it.
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(sheetContext).height -
            MediaQuery.paddingOf(sheetContext).top,
      ),
      child: ReportSheet(args: args),
    ),
  );
}

/// C36 · Report or block sheet.
///
/// Opened from "Report a problem" on C28 and C30. The client picks what went
/// wrong, can block the assistant, or calls support.
class ReportSheet extends StatefulWidget {
  const ReportSheet({super.key, required this.args});

  final ReportSheetArgs args;

  /// How much of `color/bg/overlay` darkens the screen behind the sheet.
  static const double scrim = 0.72;

  @override
  State<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<ReportSheet> {
  static const double _handleWidth = 40;
  static const double _handleHeight = 5;

  /// Figma: space above the handle and below the last button.
  static const double _topPadding = 12;
  static const double _bottomPadding = 32;

  /// Only the switch is shown; blocking needs the API.
  bool _block = false;

  /// The report forms aren't designed yet, and calling needs the support
  /// number: the sheet then says so (a snack bar would be behind it).
  bool _notAvailable = false;

  void _showNotAvailable() => setState(() => _notAvailable = true);

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final name = widget.args.assistantName;

    final reasons = [
      LocaleKeys.reportSheetReasonNoShow.tr(),
      LocaleKeys.reportSheetReasonMoreMoney.tr(),
      LocaleKeys.reportSheetReasonUnsafe.tr(),
      LocaleKeys.reportSheetReasonOther.tr(),
    ];

    return TcSystemUiRegion(
      // The navigation bar continues the sheet.
      navigationBarColor: colors.bgSurfaceRaised,
      child: Material(
        color: colors.bgSurfaceRaised,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(TcRadius.lg)),
        ),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsetsDirectional.fromSTEB(
              TcSpacing.s24 * scale,
              _topPadding * scale,
              TcSpacing.s24 * scale,
              _bottomPadding * scale,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: TcSpacing.s16 * scale,
              children: [
                ExcludeSemantics(
                  child: Center(
                    child: Container(
                      width: _handleWidth * scale,
                      height: _handleHeight * scale,
                      decoration: BoxDecoration(
                        color: colors.borderDefault,
                        borderRadius: TcRadius.fullAll,
                      ),
                    ),
                  ),
                ),
                Semantics(
                  header: true,
                  child: Text(
                    LocaleKeys.reportSheetTitle.tr(args: [name]),
                    style: text.titleLarge.copyWith(color: colors.textPrimary),
                  ),
                ),
                if (_notAvailable)
                  Semantics(
                    liveRegion: true,
                    child: TcBanner(
                      message: LocaleKeys.roleAssistantUnavailableTitle.tr(),
                    ),
                  ),
                // Figma: a 1px card of four 64px rows, a line under each.
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: TcRadius.lgAll,
                    border: Border.all(color: colors.borderSubtle),
                  ),
                  child: Column(
                    children: [
                      for (final reason in reasons)
                        Container(
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: colors.borderSubtle),
                            ),
                          ),
                          child: TcListRow(
                            title: reason,
                            onTap: _showNotAvailable,
                          ),
                        ),
                    ],
                  ),
                ),
                TcListRow(
                  leadingIcon: AppIcons.lock,
                  title: LocaleKeys.reportSheetBlockTitle.tr(args: [name]),
                  subtitle: LocaleKeys.reportSheetBlockSubtitle.tr(),
                  trailing: TcListRowTrailing.toggle,
                  toggleValue: _block,
                  onToggle: (value) => setState(() => _block = value),
                ),
                // Figma: the same red (#DC2626) in light and dark, with the
                // dark-mode label colour; the dark `bg/danger` token is the
                // lighter #F87171.
                Theme(
                  data: Theme.of(context).copyWith(
                    extensions: [
                      colors.copyWith(bgDanger: const Color(0xFFDC2626)),
                      text,
                    ],
                  ),
                  child: TcButton(
                    label: LocaleKeys.reportSheetCallSupport.tr(),
                    variant: TcButtonVariant.danger,
                    icon: AppIcons.phone,
                    onPressed: _showNotAvailable,
                  ),
                ),
                TcButton(
                  label: LocaleKeys.reportSheetCancel.tr(),
                  variant: TcButtonVariant.tertiary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
