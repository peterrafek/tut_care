import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// "I have read and agree…", or another [label], with its checkbox. The whole
/// row is the target.
class TermsConsentRow extends StatelessWidget {
  const TermsConsentRow({
    super.key,
    this.label,
    required this.checked,
    required this.onTap,
  });

  /// Null: the consent to the terms.
  final String? label;
  final bool checked;

  /// Null while it can't be changed.
  final VoidCallback? onTap;

  /// Design: a 28 box with radius 6 and a check of 20.
  static const double _box = 28;
  static const double _radius = 6;
  static const double _check = 20;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    return MergeSemantics(
      child: Semantics(
        checked: checked,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: TcRadius.smAll,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: TcSizes.touchMin * scale),
              child: TcWordRow(
                gap: TcSpacing.s12 * scale,
                leading: Container(
                  width: _box * scale,
                  height: _box * scale,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: checked ? colors.bgBrand : colors.bgCanvas,
                    borderRadius: BorderRadius.circular(_radius * scale),
                    border: Border.all(
                      color: checked ? colors.bgBrand : colors.borderDefault,
                      width: TcBorders.medium,
                    ),
                  ),
                  child: checked
                      ? TcIcon(
                          AppIcons.check,
                          size: _check,
                          color: colors.textOnBrand,
                        )
                      : null,
                ),
                child: Text(
                  label ?? LocaleKeys.termsConsent.tr(),
                  style: context.tcText.bodyMedium.copyWith(
                    color: colors.textPrimary,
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
