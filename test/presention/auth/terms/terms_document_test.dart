import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/presention/auth/terms/terms_data/terms_document.dart';

/// The approved file, written back from the app's asset line by line.
List<String> _asApprovedFile(Map<String, dynamic> json) => [
      '**${json['title']}**',
      json['versionLine'] as String,
      json['effectiveDate'] as String,
      json['lastUpdated'] as String,
      json['welcome'] as String,
      for (final section in (json['sections'] as List).cast<Map>()) ...[
        '**${section['heading']}**',
        for (final block in (section['blocks'] as List).cast<Map>())
          if (block['clause'] != null)
            '**${block['clause']}** ${block['text']}'
          else if (block['bullet'] == true)
            '- ${block['text']}'
          else
            block['text'] as String,
      ],
    ];

void main() {
  for (final (language, file) in const [
    ('en', 'Terms_EN.md'),
    ('ar', 'Terms_AR.md'),
  ]) {
    group('$language terms', () {
      final json = jsonDecode(
        File('assets/legal/terms_$language.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final document = TermsDocument.fromJson(json);

      test('match $file exactly', () {
        final approved = const LineSplitter()
            .convert(File('test/fixtures/terms/$file').readAsStringSync())
            .where((line) => line.isNotEmpty)
            .toList();
        expect(_asApprovedFile(json), approved);
      });

      test('have 22 sections and 71 numbered clauses', () {
        expect(document.sections, hasLength(22));
        expect(TermsDocument.sectionCount, 22);
        final clauses = [
          for (final section in document.sections)
            for (final block in section)
              if (block.clause != null) block.clause!,
        ];
        expect(clauses, hasLength(71));
        expect(clauses.toSet(), hasLength(71));
        // Numbered as in the file: 2.1 in English, ٢-١ in Arabic.
        expect(
          clauses,
          everyElement(
            matches(language == 'ar' ? r'^[٠-٩]+-[٠-٩]+$' : r'^\d+\.\d+$'),
          ),
        );
      });

      test('are the version the app asks to accept', () {
        expect(document.version, TermsDocument.currentVersion);
      });

      test('section 1 starts with the welcome and the effective date', () {
        final first = document.section(1);
        expect(first[0].text, document.welcome);
        expect(first[1].text, document.effectiveDate);
        expect(first[2].clause, language == 'ar' ? '١-١' : '1.1');
        expect(document.section(2), document.sections[1]);
      });
    });
  }
}
