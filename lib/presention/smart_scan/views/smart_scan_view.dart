import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/availability/not_available.dart';
import '../../../core/cache/cached_files.dart';
import '../../../core/constans/app_images.dart';
import '../../../core/di/di.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../home/views/client_nav_items.dart';
import '../views_model/smart_scan_picker.dart';

/// Smart Scan (client tab).
///
/// A drop box for any supported file and a panel of five sources: photos,
/// files, PowerPoint, Excel and Word. Each opens the matching system picker.
/// Reading the chosen file isn't designed or connected yet, so the screen then
/// says that it isn't available; a release build says so straight away,
/// without asking for a file first. The bottom bar has Smart Scan selected.
class SmartScanView extends StatelessWidget {
  const SmartScanView({super.key, this.picker});

  /// Replaced in tests.
  final SmartScanPicker? picker;

  /// Lets a test check what a release build does.
  @visibleForTesting
  static bool simulateRelease = false;

  Future<void> _pick(BuildContext context, SmartScanSource source) async {
    if (kReleaseMode || simulateRelease) return showNotAvailable(context);
    final picker = this.picker ?? DeviceSmartScanPicker(getIt<CachedFiles>());
    final chosen = await picker.pick(source);
    if (chosen && context.mounted) showNotAvailable(context);
  }

  /// Figma: the title sits a little lower than the shared app bar puts it.
  static const double _titleDrop = 3;

  /// Figma: space between the app bar and the drop box.
  static const double _top = 25;

  /// Figma: space between the drop box and the panel.
  static const double _panelGap = 92;

  /// Figma: the panel runs on under the bar's rounded top.
  static const double _panelTuck = 40;

  /// Figma: panel side margins (324 wide on a 390 screen).
  static const double _panelInset = 33;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final palette = _ScanPalette.of(context);

    return TcSystemUiRegion(
      navigationBarColor: colors.bgSurfaceRaised,
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        extendBody: true,
        bottomNavigationBar: TcBottomNav(
          items: clientNavItems(),
          currentIndex: ClientNavTab.smartScan,
          onTap: (index) => openClientTab(
            context,
            current: ClientNavTab.smartScan,
            target: index,
          ),
        ),
        body: Builder(
          builder: (context) {
            // With extendBody the bar's height arrives as bottom padding.
            final barHeight = MediaQuery.paddingOf(context).bottom;
            return SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: _titleDrop * scale),
                    child: TcAppBar(title: LocaleKeys.smartScanTitle.tr()),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final top = _top * scale;
                        final bottom = (barHeight - _panelTuck * scale).clamp(
                          0.0,
                          double.infinity,
                        );
                        return SingleChildScrollView(
                          padding: EdgeInsets.only(top: top, bottom: bottom),
                          // The panel fills down to (and under) the bar on
                          // tall screens; on short ones the page scrolls.
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: (constraints.maxHeight - top - bottom)
                                  .clamp(0.0, double.infinity),
                            ),
                            child: IntrinsicHeight(
                              child: TcContentWidth(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Padding(
                                      // Large text would push the box to the
                                      // screen's edges.
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: TcSpacing.s16,
                                      ),
                                      child: Center(
                                        child: _DropBox(
                                          palette: palette,
                                          onTap: () => _pick(
                                              context, SmartScanSource.any),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: _panelGap * scale),
                                    Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          // The sides don't grow with large text, which needs
                                          // the width.
                                          horizontal:
                                              _panelInset * math.min(1, scale),
                                        ),
                                        child: _SourcePanel(
                                          palette: palette,
                                          tuck: _panelTuck * scale,
                                          onPick: (source) =>
                                              _pick(context, source),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Colours the Smart Scan frames use. In light mode they are raw Figma
/// values outside the token set (grey panel, black text and outline);
/// in dark mode they map onto tokens or white.
class _ScanPalette {
  const _ScanPalette({
    required this.panel,
    required this.text,
    required this.hint,
    required this.boxFill,
    required this.boxBorder,
    required this.boxBorderWidth,
  });

  final Color panel;
  final Color text;
  final Color hint;
  final Color boxFill;
  final Color boxBorder;
  final double boxBorderWidth;

  static _ScanPalette of(BuildContext context) {
    final c = context.tcColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return dark
        ? _ScanPalette(
            panel: c.bgSurfaceRaised,
            text: Colors.white,
            hint: Colors.white,
            boxFill: c.bgSurfaceRaised,
            boxBorder: Colors.white,
            boxBorderWidth: 2,
          )
        : _ScanPalette(
            panel: const Color(0xFFDDDDDD),
            text: Colors.black,
            hint: const Color(0xFF777373),
            boxFill: c.bgSurfaceRaised,
            boxBorder: Colors.black,
            boxBorderWidth: 1,
          );
  }
}

/// The 284×220 rounded box with a plus and the supported file types.
class _DropBox extends StatelessWidget {
  const _DropBox({required this.palette, required this.onTap});

  final _ScanPalette palette;
  final VoidCallback onTap;

  static const double _width = 284;
  static const double _height = 220;
  static const double _radius = 48;
  static const double _plus = 28;
  static const double _gap = 14;
  static const double _lower = 3;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;
    final hint = LocaleKeys.smartScanDropHint.tr();
    final radius = BorderRadius.circular(_radius * scale);
    final arabic = context.isRtl;

    return Semantics(
      button: true,
      label: hint.replaceAll('\n', ' '),
      onTap: onTap,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: _width * scale,
            minWidth: _width * scale,
            minHeight: _height * scale,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.boxFill,
              borderRadius: radius,
              border: Border.all(
                color: palette.boxBorder,
                width: palette.boxBorderWidth,
              ),
              boxShadow: const [
                // Figma: drop shadow 0 4 4, black 25%.
                BoxShadow(
                  color: Color(0x40000000),
                  offset: Offset(0, 4),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(
                  // Figma: the plus and text sit 3 below the box's centre.
                  padding: EdgeInsets.fromLTRB(
                    TcSpacing.s16 * scale,
                    (TcSpacing.s16 + _lower) * scale,
                    TcSpacing.s16 * scale,
                    (TcSpacing.s16 - _lower) * scale,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomPaint(
                        size: Size.square(_plus * scale),
                        painter: _PlusPainter(palette.hint),
                      ),
                      SizedBox(height: _gap * scale),
                      Text(
                        hint,
                        textAlign: TextAlign.center,
                        style: context.tcText.caption.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          height: (arabic ? 22 : 17) / 14,
                          color: palette.hint,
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

/// The thin plus in the drop box.
class _PlusPainter extends CustomPainter {
  const _PlusPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    final c = size.center(Offset.zero);
    canvas
      ..drawLine(Offset(c.dx, 0), Offset(c.dx, size.height), paint)
      ..drawLine(Offset(0, c.dy), Offset(size.width, c.dy), paint);
  }

  @override
  bool shouldRepaint(_PlusPainter old) => old.color != color;
}

/// The grey panel with the five sources.
class _SourcePanel extends StatelessWidget {
  const _SourcePanel({
    required this.palette,
    required this.tuck,
    required this.onPick,
  });

  final _ScanPalette palette;

  /// Extra panel below the last row that slides under the bottom bar.
  final double tuck;
  final ValueChanged<SmartScanSource> onPick;

  static const double _radius = 16;

  @override
  Widget build(BuildContext context) {
    final rows = [
      (
        SmartScanSource.photos,
        AppImages.scanPhotos,
        30.0,
        LocaleKeys.smartScanAddPhotos,
      ),
      (
        SmartScanSource.files,
        AppImages.scanFolder,
        24.0,
        LocaleKeys.smartScanAddFiles,
      ),
      (
        SmartScanSource.powerpoint,
        AppImages.scanPowerpoint,
        24.0,
        LocaleKeys.smartScanAddPowerpoint,
      ),
      (
        SmartScanSource.excel,
        AppImages.scanExcel,
        24.0,
        LocaleKeys.smartScanAddExcel,
      ),
      (
        SmartScanSource.word,
        AppImages.scanWord,
        24.0,
        LocaleKeys.smartScanAddWord,
      ),
    ];

    // Once one of the labels has to go under its icon, they all do.
    final scale = context.tcScale;
    final style = _SourceRow.style(context);
    final room = math.min(
          MediaQuery.sizeOf(context).width,
          TcSizes.contentMaxWidth,
        ) -
        (SmartScanView._panelInset + _SourceRow._side) *
            2 *
            math.min(1, scale) -
        _SourceRow._gap * math.min(1, scale);
    final stacked = isLargeText(context) &&
        rows.any(
          (row) =>
              measureText(context, row.$4.tr(), style).word >
              room - row.$3 * scale,
        );

    return Container(
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.only(bottom: tuck),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(_radius),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            for (final (source, icon, size, key) in rows)
              _SourceRow(
                icon: icon,
                iconSize: size,
                stacked: stacked,
                label: key.tr(),
                color: palette.text,
                onTap: () => onPick(source),
              ),
          ],
        ),
      ),
    );
  }
}

/// One "Add …" row: 61 high, icon 16 from the start, label 32 after it.
class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.icon,
    required this.iconSize,
    required this.stacked,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String icon;
  final double iconSize;

  /// The label under the icon instead of beside it.
  final bool stacked;
  final String label;
  final Color color;
  final VoidCallback onTap;

  static const double _height = 61;
  static const double _side = TcSpacing.s16;
  static const double _gap = TcSpacing.s32;

  static TextStyle style(BuildContext context) =>
      context.tcText.bodyLarge.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w400,
        height: (context.isRtl ? 38 : 30) / 24,
      );

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;
    final image = Image.asset(
      icon,
      width: iconSize * scale,
      height: iconSize * scale,
      filterQuality: FilterQuality.medium,
    );
    final text = Text(label, style: style(context).copyWith(color: color));

    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: _height * scale),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: _side * math.min(1, scale),
                vertical: TcSpacing.s8 * scale,
              ),
              child: stacked
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: TcSpacing.s4 * scale,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: image,
                        ),
                        TcWholeWords(child: text),
                      ],
                    )
                  : Row(
                      spacing: _gap * math.min(1, scale),
                      children: [
                        image,
                        Expanded(child: TcWholeWords(child: text)),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
