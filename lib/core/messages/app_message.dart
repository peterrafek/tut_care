import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../l10n/locale_keys.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';

/// Shows [text] at the bottom of the screen, above the screen's own buttons
/// or tabs and never over them, as on Live Assist. Screen readers read it out
/// when it appears. A new message replaces the one before it.
///
/// With [onSettings] it has a "Settings" button, for a permission that was
/// refused. Flutter would keep such a message up until someone swipes it
/// away; it leaves by itself instead, after enough time to read it and tap
/// Settings.
void showAppMessage(
  BuildContext context,
  String text, {
  VoidCallback? onSettings,
}) {
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(
          TcSpacing.screenMargin,
          0,
          TcSpacing.screenMargin,
          _barHeight(context) + TcSpacing.s8,
        ),
        content: Text(text),
        persist: false,
        duration: Duration(seconds: onSettings == null ? 4 : 10),
        action: onSettings == null
            ? null
            : SnackBarAction(
                label: LocaleKeys.requestPersonSettings.tr(),
                onPressed: onSettings,
              ),
      ),
    );
}

/// How far the pinned buttons or the tabs of the screen at [context] reach up
/// from where a message would otherwise start; 0 without any.
double _barHeight(BuildContext context) {
  final view = View.of(context);
  final height = view.physicalSize.height / view.devicePixelRatio;
  final bottom = height -
      math.max(view.viewInsets.bottom, view.viewPadding.bottom) /
          view.devicePixelRatio;
  var top = bottom;
  var inScaffold = false;

  void visit(Element element) {
    final widget = element.widget;
    // Flutter keeps messages above a Scaffold's own bar by itself.
    if (widget is Scaffold && widget.bottomNavigationBar != null) {
      inScaffold = true;
    }
    if (widget is TcStickyActions || widget is TcBottomNav) {
      final box = element.renderObject;
      if (box is RenderBox && box.attached && box.hasSize) {
        top = math.min(top, box.localToGlobal(Offset.zero).dy);
      }
      return;
    }
    element.visitChildElements(visit);
  }

  ModalRoute.of(context)?.subtreeContext?.visitChildElements(visit);
  if (inScaffold) return 0;
  // Large text can put the buttons in the page, anywhere on the screen. Then
  // the message stays at the bottom, where it has room.
  return top < height / 2 ? 0 : bottom - top;
}
