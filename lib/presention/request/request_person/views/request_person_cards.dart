import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' show MapController;
import 'package:latlong2/latlong.dart' show LatLng;

import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/tc_digits.dart';
import '../../../../core/map/map_tile_source.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import 'request_map.dart';

/// Text styles C20 uses that differ from the standard set. Sizes were
/// measured from the Figma frames; the line-height ratio of the current
/// language (taller in Arabic) is kept.
abstract final class RequestPersonStyles {
  /// "What do you need help with?" — Title/Large at 26.
  static TextStyle heading(BuildContext context) =>
      context.tcText.titleLarge.copyWith(fontSize: 26, height: 34 / 26);

  /// The request text — 22 Regular on a 32 line, with Title/Large tracking.
  static TextStyle description(BuildContext context) =>
      context.tcText.titleLarge.copyWith(
        fontSize: 22,
        height: 32 / 22,
        fontWeight: FontWeight.w400,
      );

  /// The app bar title is Body/Large (20 in Arabic), lighter than the
  /// standard bar.
  static TextStyle appBarTitle(BuildContext context) => context.isArabic
      ? context.tcText.bodyLarge.copyWith(fontSize: 20, height: 32 / 20)
      : context.tcText.bodyLarge;

  /// The offered price — 32 Bold on a 40 line (also in Arabic), without
  /// Display's tracking.
  static TextStyle price(BuildContext context) =>
      context.tcText.display.copyWith(letterSpacing: 0, height: 40 / 32);

  /// "Your offer · pay cash after" — English: 14 Regular on a 20 line;
  /// Arabic: the Caption style (14 SemiBold).
  static TextStyle priceCaption(BuildContext context) => context.isArabic
      ? context.tcText.caption
      : context.tcText.bodyMedium.copyWith(fontSize: 14, height: 20 / 14);
}

/// Bordered card used by the three blocks of C20: 2px `border/strong`,
/// radius lg, raised surface.
class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: padding,
      decoration: BoxDecoration(
        color: colors.bgSurfaceRaised,
        borderRadius: TcRadius.lgAll,
        border: Border.all(color: colors.borderStrong, width: TcBorders.medium),
      ),
      child: child,
    );
  }
}

/// "What do you need help with?" — the request text and its Speak button.
///
/// When large text leaves too little room for the longest word of the request,
/// the side padding stops growing with the size, and then the text gets a
/// little smaller, but never smaller than at 100%.
class RequestDescriptionCard extends StatelessWidget {
  const RequestDescriptionCard({
    super.key,
    required this.controller,
    required this.semanticLabel,
    required this.hint,
    required this.speakLabel,
    required this.onSpeak,
  });

  final TextEditingController controller;

  /// Screen-reader name of the text box (the screen's heading).
  final String semanticLabel;

  /// An example of a request, shown while the box is empty.
  final String hint;

  /// "Speak", or "Listening…" while voice input runs.
  final String speakLabel;

  /// Starts voice input, or stops it when it is running.
  final VoidCallback onSpeak;

  /// Figma: padding of the card, and the compact Speak button.
  static const double _padding = 18;
  static const double _paddingVertical = 19;
  static const double _speakPadding = TcSpacing.s16;
  static const double _speakHeight = 52;
  static const double _gap = 11;
  static const double _textInset = 2;
  static const double _rtlCaretShift = 4;

  /// Kept free by Flutter for the caret.
  static const double _caretRoom = 4;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) => _card(context, constraints.maxWidth),
      ),
    );
  }

  Widget _card(BuildContext context, double width) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final style = RequestPersonStyles.description(context);
    final scaler = MediaQuery.textScalerOf(context);

    final longestWord = isLargeText(context)
        ? measureText(
            context,
            controller.text.isEmpty ? hint : controller.text,
            style,
          ).word
        : 0.0;
    double room(double padding) =>
        width -
        (TcBorders.medium + padding) * 2 -
        _textInset * scale -
        _caretRoom;
    final fits = longestWord <= room(_padding * scale);
    final side = fits ? _padding * scale : _padding;
    final textScale = fits
        ? scaler
        : TextScaler.linear(
            math.max(
              1,
              scaler.scale(1) * math.min(1, room(side) / longestWord),
            ),
          );

    return _RequestCard(
      padding: EdgeInsets.symmetric(
        horizontal: side,
        vertical: _paddingVertical * scale,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap * scale,
        children: [
          Semantics(
            label: semanticLabel,
            textField: true,
            // Flutter keeps a few pixels free for the caret on the side the
            // text starts from; in RTL that is the right, so shift the text
            // back to the design's position (as TcTextField does).
            child: Transform.translate(
              offset: Offset(context.isRtl ? _rtlCaretShift * scale : 0, 0),
              child: Padding(
                padding: EdgeInsetsDirectional.only(start: _textInset * scale),
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaler: textScale),
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    style: style.copyWith(color: colors.textPrimary),
                    cursorColor: colors.textBrand,
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: style.copyWith(color: colors.textSecondary),
                      hintMaxLines: 20,
                      isCollapsed: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            // The label changes while listening; announce it.
            child: Semantics(
              // One node: the button, named by its current label, announced
              // when the label changes.
              button: true,
              liveRegion: true,
              label: speakLabel,
              onTap: onSpeak,
              excludeSemantics: true,
              child: TcButton(
                label: speakLabel,
                icon: AppIcons.mic,
                expand: false,
                horizontalPadding: _speakPadding,
                minHeight: _speakHeight,
                onPressed: onSpeak,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Where" — the pickup place, the map and the address field.
///
/// When large text leaves too little room for a word beside the pin, the text
/// goes under it and the side padding stops growing with the size.
class RequestWhereCard extends StatelessWidget {
  const RequestWhereCard({
    super.key,
    required this.title,
    required this.location,
    required this.mapController,
    required this.tileSource,
    required this.mapCenter,
    required this.addressController,
    required this.addressFocus,
    required this.fieldLabel,
    required this.fieldHint,
    required this.listeningLabel,
    required this.stopVoiceInputLabel,
    required this.addressListening,
    required this.currentLocationLabel,
    required this.onVoiceInput,
    required this.onUseCurrentLocation,
  });

  final String title;

  /// "My location · Dokki, Giza", or "My location" until it is known.
  final String location;
  final MapController mapController;
  final MapTileSource tileSource;
  final LatLng mapCenter;
  final TextEditingController addressController;
  final FocusNode addressFocus;
  final String fieldLabel;
  final String fieldHint;

  /// Shown under the field while voice input listens.
  final String listeningLabel;

  /// Screen-reader name of the field's mic button while listening.
  final String stopVoiceInputLabel;
  final bool addressListening;

  /// "Use my current location", or "Finding your location…" while it runs.
  final String currentLocationLabel;

  /// Starts voice input for the address, or stops it when it is running.
  final VoidCallback onVoiceInput;

  /// Null while the location is being looked up.
  final VoidCallback? onUseCurrentLocation;

  static const double _tileSize = 40;

  /// Figma paddings around the header and below the card's last button.
  static const double _headerPadding = 13;
  static const double _bottomPadding = 16;
  static const double _belowMap = 4;
  static const double _fieldGap = 10;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => _card(context, constraints.maxWidth),
      );

  Widget _card(BuildContext context, double width) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    final longestWord = math.max(
      measureText(context, title, text.labelLarge).word,
      measureText(context, location, text.bodyMedium).word,
    );
    final besidePin =
        width - TcBorders.medium * 2 - (TcSpacing.s16 * 3 + _tileSize) * scale;
    final stacked = longestWord > besidePin;
    final side = TcSpacing.s16 * (stacked ? 1 : scale);

    final pin = ExcludeSemantics(
      child: Container(
        width: _tileSize * scale,
        height: _tileSize * scale,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.bgBrandSubtle,
          shape: BoxShape.circle,
        ),
        child: TcIcon(AppIcons.mapPin, color: colors.textBrand),
      ),
    );
    final place = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TcWholeWords(
          child: Text(
            title,
            style: text.labelLarge.copyWith(color: colors.textPrimary),
          ),
        ),
        TcWholeWords(
          child: Text(
            location,
            style: text.bodyMedium.copyWith(color: colors.textSecondary),
          ),
        ),
      ],
    );

    return _RequestCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              side,
              _headerPadding * scale,
              side,
              _headerPadding * scale,
            ),
            child: MergeSemantics(
              child: stacked
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: TcSpacing.s8 * scale,
                      children: [pin, place],
                    )
                  : Row(
                      spacing: TcSpacing.s16 * scale,
                      children: [pin, Expanded(child: place)],
                    ),
            ),
          ),
          RequestMap(
            controller: mapController,
            tileSource: tileSource,
            initialCenter: mapCenter,
          ),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              side,
              _belowMap * scale,
              side,
              _bottomPadding * scale,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _fieldGap * scale,
              children: [
                TcTextField(
                  controller: addressController,
                  focusNode: addressFocus,
                  label: fieldLabel,
                  hint: fieldHint,
                  helperText: addressListening ? listeningLabel : null,
                  keyboardType: TextInputType.streetAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.fullStreetAddress],
                  onMicTap: onVoiceInput,
                  micSemanticLabel:
                      addressListening ? stopVoiceInputLabel : null,
                ),
                TcButton(
                  label: currentLocationLabel,
                  variant: TcButtonVariant.secondary,
                  icon: AppIcons.navigation,
                  onPressed: onUseCurrentLocation,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The offered price with − / + buttons.
///
/// Read by screen readers as one value ("Your offer · pay cash after,
/// 80 EGP"), announced when it changes; the − and + buttons are separate,
/// labelled buttons.
///
/// When large text doesn't fit between the buttons, it goes above them.
class RequestPriceCard extends StatelessWidget {
  const RequestPriceCard({
    super.key,
    required this.price,
    required this.caption,
    required this.decreaseLabel,
    required this.increaseLabel,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String price;
  final String caption;
  final String decreaseLabel;
  final String increaseLabel;

  /// Null when the offer can't go lower.
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => _card(context, constraints.maxWidth),
      );

  Widget _card(BuildContext context, double width) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final priceStyle = RequestPersonStyles.price(context);
    final captionStyle = RequestPersonStyles.priceCaption(context);
    final side = TcSpacing.s12 * scale;
    final vertical = TcSpacing.s16 * scale + 2;
    final button = TcSizes.touchPrimary * scale;
    final gap = TcSpacing.s8 * scale;

    final between = width - (TcBorders.medium + side + button + gap) * 2;
    final stacked = isLargeText(context) &&
        !_fitsBetween(
          context,
          Size(between, button + vertical * 2),
          priceStyle,
          captionStyle,
        );

    final text = Semantics(
      container: true,
      liveRegion: true,
      label: caption,
      value: price,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TcWholeWords(
              oneLine: stacked,
              child: Text(
                price,
                textAlign: TextAlign.center,
                style: priceStyle.copyWith(color: colors.textPrimary),
              ),
            ),
            TcWholeWords(
              child: Text(
                caption,
                textAlign: TextAlign.center,
                style: captionStyle.copyWith(color: colors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
    final minus = _StepButton(
      icon: AppIcons.minus,
      label: decreaseLabel,
      onTap: onDecrease,
    );
    final plus = _StepButton(
      icon: AppIcons.plus,
      label: increaseLabel,
      onTap: onIncrease,
    );

    return _RequestCard(
      padding: EdgeInsets.symmetric(
        horizontal: stacked ? TcSpacing.s12 : side,
        vertical: vertical,
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [
                text,
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: gap,
                  // They share the width when two full-size ones don't fit.
                  children: [Flexible(child: minus), Flexible(child: plus)],
                ),
              ],
            )
          : Row(
              spacing: gap,
              children: [
                minus,
                Expanded(
                  // The price and caption (60) are a little taller than the
                  // buttons (56); as in the design they centre on the buttons
                  // and use the card's padding instead of making the card
                  // taller.
                  child: SizedBox(
                    height: button,
                    child: OverflowBox(
                      maxHeight: double.infinity,
                      child: text,
                    ),
                  ),
                ),
                plus,
              ],
            ),
    );
  }

  /// Whether the price fits on one line and the text isn't taller than the
  /// card, in the [space] between the buttons.
  bool _fitsBetween(
    BuildContext context,
    Size space,
    TextStyle priceStyle,
    TextStyle captionStyle,
  ) {
    if (measureText(context, price, priceStyle).line > space.width ||
        measureText(context, caption, captionStyle).word > space.width) {
      return false;
    }
    final height = measureText(
          context,
          price,
          priceStyle,
          maxWidth: space.width,
        ).height +
        measureText(
          context,
          caption,
          captionStyle,
          maxWidth: space.width,
        ).height;
    return height <= space.height;
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final size = TcSizes.touchPrimary * context.tcScale;
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: enabled ? colors.bgBrandSubtle : colors.bgDisabled,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          // A circle that gets smaller when there isn't room for it.
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: size),
            child: AspectRatio(
              aspectRatio: 1,
              child: Center(
                child: TcIcon(
                  icon,
                  size: TcSizes.iconInTile,
                  color: enabled ? colors.textBrand : colors.textDisabled,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
