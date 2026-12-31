import 'package:flutter/material.dart';

import '../../../../core/accessibility/tc_focus_on_open.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// The title of the two account deletion screens. A screen reader's focus
/// moves to it, and so reads it, once the screen has opened.
class AccountTitle extends StatefulWidget {
  const AccountTitle(this.title, {super.key});

  final String title;

  @override
  State<AccountTitle> createState() => _AccountTitleState();
}

class _AccountTitleState extends State<AccountTitle> {
  /// Flutter lays a new screen out hidden for one frame, as if it had already
  /// opened. Focus given in that frame is lost, so [TcFocusOnOpen] starts in
  /// the next one and waits for the screen to slide in.
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = TcWholeWords(
      child: Text(
        widget.title,
        textAlign: TextAlign.center,
        style: context.tcText.titleLarge.copyWith(
          color: context.tcColors.textPrimary,
        ),
      ),
    );
    return _shown
        ? TcFocusOnOpen(child: title)
        : Semantics(container: true, header: true, child: title);
  }
}
