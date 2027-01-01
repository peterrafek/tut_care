import 'package:flutter/material.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import 'counteroffer_sheet.dart';

/// Route `/counterofferSheet`: opens C26 with the design's sample offer over a
/// plain `color/bg/overlay` screen, as the Figma frames show it. It lets the
/// sheet be run and checked on its own; in the app it opens from C23. Closing
/// it continues to C23.
class CounterofferSheetPage extends StatefulWidget {
  const CounterofferSheetPage({super.key});

  @override
  State<CounterofferSheetPage> createState() => _CounterofferSheetPageState();
}

class _CounterofferSheetPageState extends State<CounterofferSheetPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await showCounterofferSheet(
        context,
        args: CounterofferArgs.designSample(),
      );
      // Opened on its own there is no C23 underneath, so closing the sheet
      // (Cancel, Send or a tap outside) continues to C23 · Your request.
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(RouteNames.yourRequest);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: context.tcColors.bgOverlay);
  }
}
