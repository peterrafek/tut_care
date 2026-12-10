import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Keeps a screen's content at a readable width on tablets, centred, instead
/// of stretching the phone layout. Has no effect on phones.
class TcContentWidth extends StatelessWidget {
  const TcContentWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: TcSizes.contentMaxWidth * context.tcScale,
        ),
        child: child,
      ),
    );
  }
}
