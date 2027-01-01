import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';

/// The 88 circle on Profile and Edit profile: the person's photo, or their
/// initials on `bg/brand-subtle` with a 1px `border/subtle` ring. Without a
/// name, a person icon.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.initials, this.photo});

  final String initials;
  final Uint8List? photo;

  static const double size = 88;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;
    final picture = photo;

    return ExcludeSemantics(
      child: Container(
        width: size * scale,
        height: size * scale,
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.bgBrandSubtle,
          shape: BoxShape.circle,
          border: Border.all(color: c.borderSubtle),
        ),
        child: picture == null
            ? initials.isEmpty
                ? TcIcon(
                    AppIcons.user,
                    size: TcSizes.iconInTile,
                    color: c.textBrand,
                  )
                : Text(
                    initials,
                    style: t.titleLarge.copyWith(color: c.textBrand),
                  )
            : Image.memory(
                picture,
                width: size * scale,
                height: size * scale,
                fit: BoxFit.cover,
                gaplessPlayback: true,
              ),
      ),
    );
  }
}

/// "Ahmed Hassan" → "AH"; Arabic names keep a space between the letters, as
/// in the design ("أحمد حسن" → "أ ح").
String profileInitials(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final letters = [
    for (final w in words.take(2)) String.fromCharCode(w.runes.first),
  ];
  final arabic = RegExp(r'[؀-ۿ]').hasMatch(name);
  return arabic ? letters.join(' ') : letters.join().toUpperCase();
}

/// The number as Profile shows it: the start and the last three digits,
/// the rest hidden ("+20 10 1234 5678" → "+20 10•• ••• 678").
String maskPhone(String phone) {
  final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.length < 7) return phone;
  final plus = phone.trim().startsWith('+') ? '+' : '';
  final last = digits.substring(digits.length - 3);
  return '$plus${digits.substring(0, 2)} ${digits.substring(2, 4)}•• ••• $last';
}
