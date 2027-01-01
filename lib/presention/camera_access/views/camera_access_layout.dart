import 'package:flutter/material.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';

/// What the two camera permission screens share: the camera in a circle, a
/// title and a text in the middle, and the buttons pinned at the bottom.
class CameraAccessLayout extends StatelessWidget {
  const CameraAccessLayout({
    super.key,
    this.appBarTitle,
    required this.iconColor,
    required this.circleColor,
    required this.title,
    required this.message,
    this.messageSemantics,
    required this.actions,
  });

  /// Shows a top bar with Back. Null: no bar.
  final String? appBarTitle;

  final Color iconColor;
  final Color circleColor;
  final String title;
  final String message;

  /// What a screen reader says instead of [message].
  final String? messageSemantics;

  /// From top to bottom.
  final List<Widget> actions;

  /// Design: the camera's size.
  static const double _icon = 44;

  /// Design: the text's lines are no wider than this at 100%.
  static const double _textWidth = 320;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: context.tcColors.bgCanvas,
        body: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    if (appBarTitle case final title?)
                      TcAppBar(title: title, focusTitle: false),
                    Expanded(
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth:
                              (_textWidth + 2 * TcSpacing.screenMargin) * scale,
                        ),
                        // Design: the content sits 4 above the middle.
                        padding: EdgeInsets.only(bottom: TcSpacing.s8 * scale),
                        child: TcStatusMessage(
                          icon: AppIcons.cameraLarge,
                          iconSize: _icon,
                          iconColor: iconColor,
                          circleColor: circleColor,
                          title: title,
                          message: message,
                          messageSemantics: messageSemantics,
                          focusTitle: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            TcStickyActions(
              child: TcContentWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: TcSpacing.s12 * scale,
                  children: actions,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
