import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/availability/not_available.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/di/di.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../views_model/services_card_cubit.dart';
import '../views_model/services_card_intent.dart';
import '../views_model/services_card_state.dart';

/// Upload your Services Card.
///
/// "+ Services Card" chooses a photo of the card from the gallery; "Or scan
/// services Card" takes one with the camera. Continue is pinned below; the
/// step after it isn't designed yet, and it says so.
class ServicesCardView extends StatelessWidget {
  const ServicesCardView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ServicesCardCubit>(
      create: (_) => getIt<ServicesCardCubit>(),
      child: const _ServicesCardBody(),
    );
  }
}

class _ServicesCardBody extends StatelessWidget {
  const _ServicesCardBody();

  /// Figma: the title sits a little lower than the shared app bar puts it.
  static const double _titleDrop = 3;

  /// Figma: space between the app bar and the card (as on the other
  /// settings-style screens), and between the card and Or scan.
  static const double _top = 16;
  static const double _scanGap = TcSpacing.s40;

  /// The same message as on Live Assist.
  static void _showCameraDenied(BuildContext context, ServicesCardCubit cubit) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(LocaleKeys.cameraDenied.tr()),
          action: SnackBarAction(
            label: LocaleKeys.requestPersonSettings.tr(),
            onPressed: () => cubit.doIntent(intent: OpenSettingsIntent()),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final cubit = context.read<ServicesCardCubit>();

    return BlocConsumer<ServicesCardCubit, ServicesCardState>(
      listenWhen: (before, now) => before.cameraDenials != now.cameraDenials,
      listener: (context, _) => _showCameraDenied(context, cubit),
      builder: (context, state) {
        return TcSystemUiRegion(
          child: Scaffold(
            backgroundColor: colors.bgCanvas,
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: _titleDrop * scale),
                    child: TcAppBar(title: LocaleKeys.servicesCardTitle.tr()),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        TcSpacing.s24 * scale,
                        _top * scale,
                        TcSpacing.s24 * scale,
                        TcSpacing.s24 * scale,
                      ),
                      child: TcContentWidth(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _UploadCard(
                              onTap: state.picking
                                  ? null
                                  : () => cubit.doIntent(
                                        intent: UploadCardIntent(),
                                      ),
                            ),
                            SizedBox(height: _scanGap * scale),
                            _ScanButton(
                              onTap: state.picking
                                  ? null
                                  : () =>
                                      cubit.doIntent(intent: ScanCardIntent()),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  TcStickyActions(
                    child: TcContentWidth(
                      child: TcButton(
                        label: LocaleKeys.servicesCardContinue.tr(),
                        // The next step isn't designed yet.
                        onPressed: () => showNotAvailable(context),
                      ),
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
}

/// "+ Services Card": a 150-high `bg/brand` card with its label centred in
/// the canvas colour.
class _UploadCard extends StatelessWidget {
  const _UploadCard({required this.onTap});

  final VoidCallback? onTap;

  /// Figma: the card is 150 high.
  static const double _height = 150;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final label = LocaleKeys.servicesCardUpload.tr();

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: colors.bgBrand,
        borderRadius: TcRadius.lgAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: _height * scale),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: TcSpacing.s16 * scale),
              child: Center(
                child: TcWholeWords(
                  sidePadding: TcSpacing.s16 * scale,
                  minSidePadding: TcSpacing.s8,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: TcSpacing.s8 * scale,
                    children: [
                      TcIcon(AppIcons.plus, color: colors.bgCanvas),
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: text.titleMedium.copyWith(
                            color: colors.bgCanvas,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Or scan services Card": an outlined button, the camera at the start.
class _ScanButton extends StatelessWidget {
  const _ScanButton({required this.onTap});

  final VoidCallback? onTap;

  /// Figma: 64 high; the camera sits 48 from the start edge, 24 before the
  /// text.
  static const double _height = 64;
  static const double _start = 48;
  static const double _iconGap = TcSpacing.s24;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final label = LocaleKeys.servicesCardScan.tr();

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: TcRadius.lgAll,
          // Figma: a 1px outline, thinner than the 1.5 field border.
          side: BorderSide(color: colors.bgBrand),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: _height * scale),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final room = constraints.maxWidth -
                    (_start + TcSizes.icon + _iconGap + TcSpacing.s16) * scale;
                // The camera moves to the edge when a word needs the room.
                final fits =
                    measureText(context, label, text.titleMedium).word <= room;
                return Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    fits ? _start * scale : TcSpacing.s16,
                    TcSpacing.s12 * scale,
                    fits ? TcSpacing.s16 * scale : TcSpacing.s16,
                    TcSpacing.s12 * scale,
                  ),
                  child: TcWordRow(
                    gap: _iconGap * scale,
                    leading: TcIcon(AppIcons.camera, color: colors.bgBrand),
                    child: Text(
                      label,
                      style: text.titleMedium.copyWith(color: colors.bgBrand),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
