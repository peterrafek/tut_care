import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../views_model/role_cubit.dart';
import '../views_model/role_intent.dart';
import '../views_model/role_state.dart';

/// C04 · Role (Figma node 377:51922).
///
/// Dev & a11y notes: cards are radio buttons ("selected, 1 of 2"); choosing
/// "I want to help" continues into the Assistant onboarding.
class RoleView extends StatelessWidget {
  const RoleView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => RoleCubit(), child: const _RoleBody());
  }
}

class _RoleBody extends StatelessWidget {
  const _RoleBody();

  /// Figma: both cards are 200px tall.
  static const double _cardMinHeight = 200;

  /// Natural size of the Figma "I want to help" artwork (24px + stroke).
  static const double _helpIconSize = 25.5;

  String _positionHint(RoleOption role) => LocaleKeys.commonPositionOf.tr(
        args: ['${role.index + 1}', '${RoleOption.values.length}'],
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final cubit = context.read<RoleCubit>();
    final selected = context.select((RoleCubit c) => c.state.selected);
    final cardConstraints = BoxConstraints(minHeight: _cardMinHeight * scale);

    void select(RoleOption role) =>
        cubit.doIntent(intent: SelectRoleIntent(role: role));

    final notice = context.select((RoleCubit c) => c.state.assistantNotice);

    return BlocListener<RoleCubit, RoleState>(
      listenWhen: (previous, current) =>
          current.assistantNotice && !previous.assistantNotice,
      listener: (context, state) => SemanticsService.sendAnnouncement(
        View.of(context),
        '${LocaleKeys.roleAssistantUnavailableTitle.tr()}. '
        '${LocaleKeys.roleAssistantUnavailableMessage.tr()}',
        Directionality.of(context),
      ),
      child: TcSystemUiRegion(
        child: Scaffold(
          backgroundColor: colors.bgCanvas,
          body: Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      TcAppBar(title: LocaleKeys.roleTitle.tr()),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            TcSpacing.s24 * scale,
                            TcSpacing.s16 * scale,
                            TcSpacing.s24 * scale,
                            TcSpacing.s24 * scale,
                          ),
                          child: TcContentWidth(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: TcSpacing.s40 * scale,
                              children: [
                                ConstrainedBox(
                                  constraints: cardConstraints,
                                  child: TcSelectableCard(
                                    title: LocaleKeys.roleNeedAssistance.tr(),
                                    description: LocaleKeys
                                        .roleNeedAssistanceDescription
                                        .tr(),
                                    icon: AppIcons.wheelchair,
                                    selected:
                                        selected == RoleOption.needAssistance,
                                    semanticHint: _positionHint(
                                      RoleOption.needAssistance,
                                    ),
                                    onTap: () =>
                                        select(RoleOption.needAssistance),
                                  ),
                                ),
                                ConstrainedBox(
                                  constraints: cardConstraints,
                                  child: TcSelectableCard(
                                    title: LocaleKeys.roleWantToHelp.tr(),
                                    description: LocaleKeys
                                        .roleWantToHelpDescription
                                        .tr(),
                                    iconBuilder: (color) => TcIcon(
                                      AppIcons.helpHand,
                                      size: _helpIconSize,
                                      color: color,
                                      tintStrokesOnly: true,
                                    ),
                                    selected: selected == RoleOption.wantToHelp,
                                    semanticHint: _positionHint(
                                      RoleOption.wantToHelp,
                                    ),
                                    onTap: () => select(RoleOption.wantToHelp),
                                  ),
                                ),
                                // This app has no assistant screens yet, and the
                                // server allows one role per number, so no code
                                // is requested for this choice.
                                if (notice)
                                  Semantics(
                                    liveRegion: true,
                                    child: TcBanner(
                                      title: LocaleKeys
                                          .roleAssistantUnavailableTitle
                                          .tr(),
                                      message: LocaleKeys
                                          .roleAssistantUnavailableMessage
                                          .tr(),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              TcStickyActions(
                child: TcContentWidth(
                  child: TcButton(
                    label: LocaleKeys.commonContinue.tr(),
                    // "I need assistance" opens C05 · Phone number. "I want to
                    // help" shows a message and stops: the Assistant app isn't
                    // part of this version.
                    onPressed: () {
                      if (selected != RoleOption.needAssistance) {
                        cubit.doIntent(intent: const ContinueIntent());
                        return;
                      }
                      Navigator.of(context).pushNamed(RouteNames.phone);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
