import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/di.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/permissions/permission_status_service.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../views_model/camera_access_cubit.dart';
import '../views_model/camera_access_intent.dart';
import '../views_model/camera_access_state.dart';
import 'camera_access_layout.dart';

/// I03 · Camera access is off: the way to the phone's Settings.
///
/// Opened after a refusal, or by `openLiveAssist` when the phone won't ask
/// again. Back from Settings with the camera allowed, Live Assist takes this
/// screen's place.
class CameraOffView extends StatelessWidget {
  const CameraOffView({super.key, this.title, this.onUploadPhoto});

  /// Shows a top bar with this title and Back.
  final String? title;

  /// Shows "Upload a photo instead" in place of "Not now", for screens that
  /// can also take a photo.
  final VoidCallback? onUploadPhoto;

  @override
  Widget build(BuildContext context) => BlocProvider<CameraAccessCubit>(
        create: (_) => getIt<CameraAccessCubit>(),
        child: _CameraOffBody(title: title, onUploadPhoto: onUploadPhoto),
      );
}

class _CameraOffBody extends StatefulWidget {
  const _CameraOffBody({this.title, this.onUploadPhoto});

  final String? title;
  final VoidCallback? onUploadPhoto;

  @override
  State<_CameraOffBody> createState() => _CameraOffBodyState();
}

class _CameraOffBodyState extends State<_CameraOffBody> {
  late final CameraAccessCubit _cubit = context.read<CameraAccessCubit>();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => _cubit.doIntent(intent: AppShownIntent()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final message = LocaleKeys.cameraAccessOffMessage.tr();

    return BlocListener<CameraAccessCubit, CameraAccessState>(
      listenWhen: (before, now) =>
          before.access != now.access && now.access == CameraAccess.allowed,
      listener: (context, _) =>
          Navigator.of(context).pushReplacementNamed(RouteNames.liveAssist),
      child: CameraAccessLayout(
        appBarTitle: widget.title,
        iconColor: context.tcColors.textWarning,
        circleColor: context.tcColors.bgWarningSubtle,
        title: LocaleKeys.cameraAccessOffTitle.tr(),
        message: message,
        messageSemantics: _spoken(message),
        actions: [
          TcButton(
            label: LocaleKeys.cameraAccessOpenSettings.tr(),
            onPressed: () => _cubit.doIntent(intent: OpenSettingsIntent()),
          ),
          if (widget.onUploadPhoto case final upload?)
            TcButton(
              label: LocaleKeys.cameraAccessUploadPhoto.tr(),
              variant: TcButtonVariant.secondary,
              onPressed: upload,
            )
          else
            TcButton(
              label: LocaleKeys.cameraAccessNotNow.tr(),
              variant: TcButtonVariant.tertiary,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
        ],
      ),
    );
  }

  /// The arrows of "Settings → Tut Care → Camera" as pauses between steps,
  /// not as the name of a symbol.
  static String _spoken(String message) => message
      .replaceAll(' \u2192 ', ', ') // → in English
      .replaceAll(' \u2190 ', '، '); // ← in Arabic
}
