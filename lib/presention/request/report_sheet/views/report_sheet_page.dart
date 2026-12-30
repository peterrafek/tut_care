import 'package:flutter/material.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import 'report_sheet.dart';

/// Route `/reportSheet`: opens C36 with the design's sample over a plain
/// `color/bg/overlay` screen, as the Figma frames show it. It lets the sheet
/// be run and checked on its own; in the app it opens from C28 and C30.
/// Closing it continues to C28.
class ReportSheetPage extends StatefulWidget {
  const ReportSheetPage({super.key});

  @override
  State<ReportSheetPage> createState() => _ReportSheetPageState();
}

class _ReportSheetPageState extends State<ReportSheetPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await showReportSheet(context, args: ReportSheetArgs.designSample());
      // Opened on its own there is nothing underneath, so closing the sheet
      // continues to C28 · Booking confirmed & status.
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(RouteNames.bookingStatus);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: context.tcColors.bgOverlay);
  }
}
