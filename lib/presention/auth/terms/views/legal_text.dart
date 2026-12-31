import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../terms_data/terms_document.dart';

/// One clause, bullet or paragraph of the legal text.
///
/// Its email addresses and web address open the mail app or the browser; on a
/// phone without one the address is copied, and a message says so. A
/// screen reader reads the whole clause, then each address as a link. Words
/// stay whole with large text: a long address may continue on the next line
/// after a dot or the @, and what still doesn't fit is drawn smaller.
class LegalText extends StatelessWidget {
  const LegalText(this.block, {super.key});

  final TermsBlock block;

  /// The addresses in the approved text. The page is written without its
  /// scheme, so it is matched by name.
  static final RegExp _address = RegExp(
    r'[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+'
    r'|reportaproblem\.apple\.com',
  );

  static Uri uriFor(String address) => address.contains('@')
      ? Uri(scheme: 'mailto', path: address)
      : Uri.https(address);

  static Future<void> _open(BuildContext context, String address) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = LocaleKeys.termsAddressCopied.tr();
    try {
      if (await launchUrl(
        uriFor(address),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } on Object {
      // No app on the phone can open it, the same as false.
    }
    try {
      await Clipboard.setData(ClipboardData(text: address));
    } on Object {
      // Not copied, so don't say it was. The address stays readable.
      return;
    }
    if (!messenger.mounted) return;
    // Screen readers read it out when it appears.
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// The text in pieces, each an address or not.
  List<({String text, bool link})> _pieces() {
    final text = block.text;
    final pieces = <({String text, bool link})>[];
    var start = 0;
    for (final match in _address.allMatches(text)) {
      pieces
        ..add((text: text.substring(start, match.start), link: false))
        ..add((text: match[0]!, link: true));
      start = match.end;
    }
    return pieces..add((text: text.substring(start), link: false));
  }

  String get _lead => switch (block) {
        TermsBlock(:final clause?) => '$clause ',
        TermsBlock(bullet: true) => '• ',
        _ => '',
      };

  /// The same address with places where it may continue on the next line.
  static String _breakable(String address) =>
      address.replaceAllMapped(RegExp('[.@]'), (m) => '${m[0]}\u200B');

  @override
  Widget build(BuildContext context) {
    final style = context.tcText.bodyMedium.copyWith(
      color: context.tcColors.textPrimary,
      fontWeight: MediaQuery.boldTextOf(context) ? FontWeight.bold : null,
    );
    final direction = Directionality.of(context);
    final pieces = _pieces();
    final links = [
      for (final piece in pieces)
        if (piece.link) piece.text,
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        var scaler = MediaQuery.textScalerOf(context);

        TextSpan span({required bool breakable}) => TextSpan(
              style: style,
              children: [
                TextSpan(
                  text: _lead,
                  style: block.clause == null
                      ? null
                      : const TextStyle(fontWeight: FontWeight.w600),
                ),
                for (final piece in pieces)
                  TextSpan(
                    text: piece.link && breakable
                        ? _breakable(piece.text)
                        : piece.text,
                    style: piece.link
                        ? TextStyle(
                            decoration: TextDecoration.underline,
                            decorationColor: style.color,
                          )
                        : null,
                  ),
              ],
            );

        final painter = TextPainter(
          text: span(breakable: false),
          textDirection: direction,
          textScaler: scaler,
          locale: Localizations.maybeLocaleOf(context),
          // Without a limit, so a word that is too wide is measured whole.
        )..layout();
        var breakable = false;
        if (painter.minIntrinsicWidth > width && links.isNotEmpty) {
          breakable = true;
          painter
            ..text = span(breakable: true)
            ..layout();
        }
        if (painter.minIntrinsicWidth > width) {
          final size = style.fontSize!;
          scaler = TextScaler.linear(
            // A hair less, so rounding can't break the word after all.
            scaler.scale(size) / size * width / painter.minIntrinsicWidth * .99,
          );
          painter.textScaler = scaler;
        }
        // As wide as the text on screen, so Arabic lines start at its right.
        painter.layout(minWidth: width, maxWidth: width);

        final text = ExcludeSemantics(
          child: RichText(
            text: painter.text!,
            textScaler: scaler,
            textDirection: direction,
          ),
        );
        final label = '$_lead${block.text}'.replaceFirst('• ', '');
        if (links.isEmpty) {
          painter.dispose();
          return Semantics(container: true, label: label, child: text);
        }

        // A line of text is lower than a comfortable target, so the area of
        // an address reaches over the lines around it.
        final target = TcSizes.touchMin * math.max(1.0, context.tcScale);
        final height = math.max(painter.height, target);
        final top = (height - painter.height) / 2;
        final areas = <({String address, Rect rect})>[];
        var offset = _lead.length;
        for (final piece in pieces) {
          final length =
              (piece.link && breakable ? _breakable(piece.text) : piece.text)
                  .length;
          if (piece.link) {
            for (final box in painter.getBoxesForSelection(
              TextSelection(baseOffset: offset, extentOffset: offset + length),
            )) {
              areas.add((
                address: piece.text,
                rect: _targetArea(
                  box.toRect().shift(Offset(0, top)),
                  target,
                  Size(width, height),
                ),
              ));
            }
          }
          offset += length;
        }
        painter.dispose();

        return Semantics(
          container: true,
          explicitChildNodes: true,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: (details) {
              final tapped = _nearest(areas, details.localPosition);
              if (tapped != null) _open(context, tapped);
            },
            child: SizedBox(
              width: width,
              height: height,
              child: Stack(
                children: [
                  PositionedDirectional(
                    top: top,
                    start: 0,
                    end: 0,
                    child: text,
                  ),
                  // An address on two lines is one link.
                  for (final address in links.toSet())
                    Positioned.fromRect(
                      rect: areas
                          .where((area) => area.address == address)
                          .map((area) => area.rect)
                          .reduce((a, b) => a.expandToInclude(b)),
                      // For screen readers; touches go to the detector.
                      child: Semantics(
                        container: true,
                        link: true,
                        label: address,
                        onTap: () => _open(context, address),
                        child: const SizedBox.expand(),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// [line] grown to at least [side] each way, inside a text of [size].
  static Rect _targetArea(Rect line, double side, Size size) {
    final width = math.min(math.max(line.width, side), size.width);
    final height = math.max(line.height, side);
    return Rect.fromLTWH(
      (line.center.dx - width / 2).clamp(0, size.width - width),
      (line.center.dy - height / 2).clamp(0, math.max(0, size.height - height)),
      width,
      height,
    );
  }

  /// The address whose area holds [position]; where two overlap, the closer.
  static String? _nearest(
    List<({String address, Rect rect})> areas,
    Offset position,
  ) {
    final hit = areas.where((area) => area.rect.contains(position)).toList()
      ..sort(
        (a, b) => (a.rect.center.dy - position.dy)
            .abs()
            .compareTo((b.rect.center.dy - position.dy).abs()),
      );
    return hit.firstOrNull?.address;
  }
}
