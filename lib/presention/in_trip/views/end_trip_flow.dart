import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/di.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/router/route_names.dart';
import '../../../core/widgets/widgets.dart';
import '../../request/report_sheet/views/report_sheet.dart';
import '../views_model/end_trip_cubit.dart';
import '../views_model/end_trip_intent.dart';
import '../views_model/end_trip_state.dart';

/// What the client chose on the second popup.
enum ProblemChoice { fine, report }

/// "End trip": asks for confirmation, ends the trip, then asks whether
/// anything went wrong.
///
///  1. A popup asks "End this trip?" The trip is not ended yet. "Cancel", a
///     tap outside or Back close it and the trip goes on.
///  2. "End trip" ends the trip (one request at a time, with a spinner). If
///     that fails the popup stays, the trip stays active and it offers "Try
///     again".
///  3. When the trip has ended a second popup asks "Did you have any
///     problem?": "Report a problem" opens the report sheet for [tripId],
///     "No, everything was fine" goes on. Both continue to the service
///     complete screen.
///
/// [reporterName] is the name the report sheet's title uses.
Future<void> startEndTripFlow(
  BuildContext context, {
  required String tripId,
  required String reporterName,
}) async {
  final navigator = Navigator.of(context);
  final cubit = getIt<EndTripCubit>();
  try {
    final ended = await showTcDialog<bool>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _EndTripConfirmDialog(tripId: tripId),
      ),
    );
    if (ended != true || !navigator.mounted) return;

    final choice = await showTcDialog<ProblemChoice>(
      context: navigator.context,
      builder: (_) => const _ProblemDialog(),
    );
    if (choice == null || !navigator.mounted) return;

    if (choice == ProblemChoice.report) {
      await showReportSheet(
        navigator.context,
        args: ReportSheetArgs(assistantName: reporterName, tripId: tripId),
      );
      if (!navigator.mounted) return;
    }
    // The existing post-trip screen.
    await navigator.pushReplacementNamed(RouteNames.serviceComplete);
  } finally {
    await cubit.close();
  }
}

/// Popup 1: "End this trip?", then the request, then (when it fails) the error
/// with "Try again".
class _EndTripConfirmDialog extends StatelessWidget {
  const _EndTripConfirmDialog({required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<EndTripCubit>();

    void end() => cubit.doIntent(intent: ConfirmEndTripIntent(tripId: tripId));

    return BlocConsumer<EndTripCubit, EndTripState>(
      listenWhen: (previous, current) =>
          current.phase == EndTripPhase.ended &&
          previous.phase != EndTripPhase.ended,
      listener: (context, state) => Navigator.of(context).pop(true),
      builder: (context, state) {
        final failed = state.phase == EndTripPhase.failed;
        return TcDialog(
          title: LocaleKeys.endTripConfirmTitle.tr(),
          message: failed
              ? LocaleKeys.endTripError.tr()
              : LocaleKeys.endTripConfirmBody.tr(),
          isAlert: failed,
          busy: state.isEnding,
          primaryLabel: failed
              ? LocaleKeys.endTripRetry.tr()
              : LocaleKeys.endTripConfirmPrimary.tr(),
          onPrimary: end,
          secondaryLabel: LocaleKeys.endTripConfirmSecondary.tr(),
          onSecondary: () => Navigator.of(context).pop(false),
          onDismiss: () => Navigator.of(context).pop(false),
        );
      },
    );
  }
}

/// Popup 2: "Did you have any problem?". The trip has ended, so there is
/// nothing to cancel: the client picks one of the two answers (a tap outside
/// and Back don't close it).
class _ProblemDialog extends StatelessWidget {
  const _ProblemDialog();

  @override
  Widget build(BuildContext context) {
    return TcDialog(
      title: LocaleKeys.endTripProblemTitle.tr(),
      message: LocaleKeys.endTripProblemBody.tr(),
      primaryLabel: LocaleKeys.endTripProblemPrimary.tr(),
      onPrimary: () => Navigator.of(context).pop(ProblemChoice.fine),
      secondaryLabel: LocaleKeys.endTripProblemSecondary.tr(),
      onSecondary: () => Navigator.of(context).pop(ProblemChoice.report),
      dismissible: false,
    );
  }
}
