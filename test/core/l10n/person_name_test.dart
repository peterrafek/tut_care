import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/l10n/person_name.dart';

void main() {
  for (final (name, first) in const [
    ('Mona Zaki', 'Mona'),
    ('  Mona   Zaki ', 'Mona'),
    ('Mona', 'Mona'),
    ('عبد الرحمن محمد', 'عبد الرحمن'),
    ('عبدالله علي', 'عبدالله'),
    ('أبو بكر سعيد', 'أبو بكر'),
    ('Abd El Rahman Ali', 'Abd El Rahman'),
    ('Abdel Aziz Ali', 'Abdel Aziz'),
    ('Abdul', 'Abdul'),
    ('', null),
    ('   ', null),
    (null, null),
  ]) {
    test('"$name" → "$first"', () => expect(firstNameOf(name), first));
  }
}
