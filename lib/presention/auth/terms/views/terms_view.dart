import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/di.dart';
import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../auth_error_text.dart';
import '../views_model/terms_cubit.dart';

/// The terms and conditions from `GET /config/terms`, in the app's language.
/// Opened from the phone screen, before the code is sent. Loading, empty and
/// error-with-retry states; the text is selectable.
class TermsView extends StatelessWidget {
  const TermsView({super.key});

  @override
  Widget build(BuildContext context) {
    final language = AppLanguage.fromLocale(context.locale).code;
    return BlocProvider(
      create: (_) => getIt<TermsCubit>()..load(language),
      child: _TermsBody(language: language),
    );
  }
}

class _TermsBody extends StatelessWidget {
  const _TermsBody({required this.language});

  final String language;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final state = context.watch<TermsCubit>().state;

    return BlocListener<TermsCubit, TermsState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        final message = switch (state.status) {
          TermsStatus.failed => authErrorText(
              context,
              state.error,
              AuthCall.requestCode,
            ),
          TermsStatus.empty => LocaleKeys.termsEmpty.tr(),
          _ => null,
        };
        if (message != null) {
          SemanticsService.sendAnnouncement(
            View.of(context),
            message,
            Directionality.of(context),
          );
        }
      },
      child: TcSystemUiRegion(
        child: Scaffold(
          backgroundColor: colors.bgCanvas,
          body: SafeArea(
            child: Column(
              children: [
                TcAppBar(
                  title: LocaleKeys.termsTitle.tr(),
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      TcSpacing.s24 * scale,
                      TcSpacing.s16 * scale,
                      TcSpacing.s24 * scale,
                      TcSpacing.s24 * scale,
                    ),
                    child: TcContentWidth(child: _content(context, state)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, TermsState state) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    switch (state.status) {
      case TermsStatus.loading:
        return Semantics(
          liveRegion: true,
          label: LocaleKeys.termsLoading.tr(),
          child: Text(
            LocaleKeys.termsLoading.tr(),
            style: text.bodyLarge.copyWith(color: colors.textSecondary),
          ),
        );
      case TermsStatus.loaded:
        return SelectableText(
          state.content!,
          style: text.bodyLarge.copyWith(color: colors.textPrimary),
        );
      case TermsStatus.empty:
      case TermsStatus.failed:
        final message = state.status == TermsStatus.empty
            ? LocaleKeys.termsEmpty.tr()
            : authErrorText(context, state.error, AuthCall.requestCode);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: TcSpacing.s16 * scale,
          children: [
            Semantics(
              liveRegion: true,
              child: TcBanner(
                type: TcBannerType.error,
                title: LocaleKeys.authErrorTitle.tr(),
                message: message,
              ),
            ),
            TcButton(
              label: LocaleKeys.termsRetry.tr(),
              variant: TcButtonVariant.secondary,
              onPressed: () => context.read<TermsCubit>().load(language),
            ),
          ],
        );
    }
  }
}
