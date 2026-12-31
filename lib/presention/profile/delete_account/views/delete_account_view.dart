import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../api/client/api_error.dart';
import '../../../../core/accessibility/tc_focus_on_open.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/di/di.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../auth/auth_error_text.dart';
import '../../../auth/terms/views/terms_consent.dart';
import '../views_model/delete_account_cubit.dart';
import '../views_model/delete_account_intent.dart';
import '../views_model/delete_account_state.dart';
import 'account_circle.dart';
import 'subscription_note.dart';

/// Delete account (Privacy & permissions → Delete account).
///
/// What deleting does, a checkbox that has to be ticked first, and the choice
/// to delete or keep the account. "Your account is deleted" only opens once
/// the backend confirmed it; until then nothing on the phone changes.
class DeleteAccountView extends StatelessWidget {
  const DeleteAccountView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<DeleteAccountCubit>(),
        child: const _DeleteAccountBody(),
      );
}

class _DeleteAccountBody extends StatefulWidget {
  const _DeleteAccountBody();

  @override
  State<_DeleteAccountBody> createState() => _DeleteAccountBodyState();
}

class _DeleteAccountBodyState extends State<_DeleteAccountBody> {
  /// Design: the size of the bin.
  static const double _icon = 32;

  /// "Wi-Fi" with a word joiner, so that it isn't split over two lines.
  static const _wiFi = 'Wi-\u2060Fi';

  final _errorFocus = FocusNode();

  @override
  void dispose() {
    _errorFocus.dispose();
    super.dispose();
  }

  void _announce(BuildContext context, String text) =>
      SemanticsService.sendAnnouncement(
        View.of(context),
        text,
        Directionality.of(context),
      );

  void _onState(BuildContext context, DeleteAccountState state) {
    if (state.status == DeletionStatus.deleted) {
      // The next screen says it: its title gets the focus.
      Navigator.of(context).pushNamedAndRemoveUntil(
        RouteNames.accountDeleted,
        (_) => false,
      );
    } else if (state.deleting) {
      _announce(context, LocaleKeys.deleteAccountDeleting.tr());
    } else if (state.error case final error?) {
      _announce(context, _message(context, error));
      // The message is the last thing above the buttons: show it and let a
      // screen reader go to it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final message = _errorFocus.context;
        if (message == null || !message.mounted) return;
        Scrollable.ensureVisible(
          message,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
        _errorFocus.requestFocus();
      });
    }
  }

  /// The app's own messages. The ones that only make sense while signing in
  /// become "Something went wrong on our side".
  static String _message(BuildContext context, ApiError error) => authErrorText(
        context,
        switch (error.kind) {
          ApiErrorKind.network ||
          ApiErrorKind.timeout ||
          ApiErrorKind.rateLimited =>
            error,
          _ => null,
        },
        AuthCall.requestCode,
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final cubit = context.read<DeleteAccountCubit>();

    return BlocConsumer<DeleteAccountCubit, DeleteAccountState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: _onState,
      builder: (context, state) => PopScope(
        // The answer is on its way: leaving would hide it.
        canPop: state.status == DeletionStatus.notDeleted,
        child: TcSystemUiRegion(
          child: Scaffold(
            backgroundColor: colors.bgCanvas,
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  TcAppBar(
                    title: LocaleKeys.deleteAccountAppBarTitle.tr(),
                    focusTitle: false,
                  ),
                  Expanded(
                    child: TcPinnedActions(
                      content: SingleChildScrollView(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          TcSpacing.screenMargin * scale,
                          TcSpacing.s12 * scale,
                          TcSpacing.screenMargin * scale,
                          TcSpacing.s20 * scale,
                        ),
                        child: TcContentWidth(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AccountCircle(
                                icon: AppIcons.trash,
                                iconSize: _icon,
                                color: colors.textDanger,
                                background: colors.bgDangerSubtle,
                              ),
                              SizedBox(height: TcSpacing.s12 * scale),
                              TcFocusOnOpen(
                                child: TcWholeWords(
                                  child: Text(
                                    LocaleKeys.deleteAccountTitle.tr(),
                                    textAlign: TextAlign.center,
                                    style: context.tcText.titleLarge.copyWith(
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: TcSpacing.s16 * scale),
                              const _WhatHappens(),
                              if (state.showSubscription) ...[
                                SizedBox(height: TcSpacing.s12 * scale),
                                SubscriptionNote(
                                  storeProduct: cubit.storeProduct,
                                  enabled: !state.deleting,
                                ),
                              ],
                              if (state.error case final error?) ...[
                                SizedBox(height: TcSpacing.s12 * scale),
                                Focus(
                                  focusNode: _errorFocus,
                                  child: Padding(
                                    // Scrolling to it keeps it clear of the
                                    // line above the buttons.
                                    padding: EdgeInsets.only(
                                      bottom: TcSpacing.s12 * scale,
                                    ),
                                    child: Semantics(
                                      liveRegion: true,
                                      child: TcBanner(
                                        type: TcBannerType.error,
                                        title: LocaleKeys.authErrorTitle.tr(),
                                        message: _message(context, error)
                                            .replaceAll('Wi-Fi', _wiFi),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      actions: _Actions(state: state, cubit: cubit),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The card with the three things that happen.
class _WhatHappens extends StatelessWidget {
  const _WhatHappens();

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final style = text.bodyMedium.copyWith(color: colors.textPrimary);

    return Container(
      padding: EdgeInsets.symmetric(
        // The sides don't grow with large text, which needs the width.
        horizontal: TcSpacing.cardPadding * math.min(1, scale),
        vertical: TcSpacing.cardPadding * scale,
      ),
      decoration: BoxDecoration(
        color: colors.bgSurfaceRaised,
        borderRadius: TcRadius.lgAll,
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: TcSpacing.s8 * scale,
        children: [
          Semantics(
            header: true,
            child: TcWholeWords(
              child: Text(
                LocaleKeys.deleteAccountWhatHappens.tr(),
                style: text.labelMedium.copyWith(color: colors.textPrimary),
              ),
            ),
          ),
          for (final line in const [
            LocaleKeys.deleteAccountDataDeleted,
            LocaleKeys.deleteAccountNoSignIn,
            LocaleKeys.deleteAccountDataKept,
          ])
            TcWordRow(
              alignTop: true,
              gap: TcSpacing.s8 * scale,
              leading: ExcludeSemantics(child: Text('•', style: style)),
              child: Text(line.tr(), style: style),
            ),
        ],
      ),
    );
  }
}

/// The checkbox and the two buttons, pinned at the bottom.
class _Actions extends StatelessWidget {
  const _Actions({required this.state, required this.cubit});

  final DeleteAccountState state;
  final DeleteAccountCubit cubit;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final busy = state.status != DeletionStatus.notDeleted;

    return TcStickyActions(
      child: Padding(
        // Design: 28 under the last button.
        padding: EdgeInsets.only(bottom: TcSpacing.s8 * scale),
        child: TcContentWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: TcSpacing.s12 * scale,
            children: [
              TermsConsentRow(
                label: LocaleKeys.deleteAccountUnderstood.tr(),
                checked: state.understood,
                onTap: busy
                    ? null
                    : () => cubit.doIntent(intent: ToggleUnderstoodIntent()),
              ),
              // Design: the button has the red of the danger texts, which is
              // darker in light mode and lighter in dark mode than the token
              // of the danger button.
              Theme(
                data: Theme.of(context).copyWith(
                  extensions: [
                    colors.copyWith(bgDanger: colors.textDanger),
                    context.tcText,
                  ],
                ),
                child: TcButton(
                  label: LocaleKeys.deleteAccountConfirm.tr(),
                  variant: TcButtonVariant.danger,
                  loading: busy,
                  onPressed: state.understood
                      ? () => cubit.doIntent(intent: ConfirmDeletionIntent())
                      : null,
                ),
              ),
              TcButton(
                label: LocaleKeys.deleteAccountKeep.tr(),
                variant: TcButtonVariant.secondary,
                onPressed: busy ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
