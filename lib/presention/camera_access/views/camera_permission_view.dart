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

/// I02 · Camera permission: says why, before the phone's own dialog.
///
/// Opened by `openLiveAssist` while the phone can still ask. Allowed, Live
/// Assist takes this screen's place; refused, "Camera access is off" does.
class CameraPermissionView extends StatelessWidget {
  const CameraPermissionView({super.key, this.title, this.onUploadPhoto});

  /// Shows a top bar with this title and Back.
  final String? title;

  /// Shows "Upload a photo instead", for screens that can also take a photo.
  final VoidCallback? onUploadPhoto;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CameraAccessCubit>(
      create: (_) => getIt<CameraAccessCubit>(),
      child: BlocListener<CameraAccessCubit, CameraAccessState>(
        listenWhen: (_, now) => now.access != null,
        listener: (context, state) =>
            Navigator.of(context).pushReplacementNamed(
          state.access == CameraAccess.allowed
              ? RouteNames.liveAssist
              : RouteNames.cameraOff,
        ),
        child: Builder(
          builder: (context) => CameraAccessLayout(
            appBarTitle: title,
            iconColor: context.tcColors.textBrand,
            circleColor: context.tcColors.bgBrandSubtle,
            title: LocaleKeys.cameraAccessAllowTitle.tr(),
            message: LocaleKeys.cameraAccessAllowMessage.tr(),
            actions: [
              TcButton(
                label: LocaleKeys.cameraAccessAllow.tr(),
                onPressed: () => context
                    .read<CameraAccessCubit>()
                    .doIntent(intent: AskForCameraIntent()),
              ),
              if (onUploadPhoto != null)
                TcButton(
                  label: LocaleKeys.cameraAccessUploadPhoto.tr(),
                  variant: TcButtonVariant.secondary,
                  onPressed: onUploadPhoto,
                ),
              TcButton(
                label: LocaleKeys.cameraAccessNotNow.tr(),
                variant: TcButtonVariant.tertiary,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
