import 'dart:convert';

import 'package:flutter/services.dart';

/// The legal text of the terms and conditions in one language, from
/// `assets/legal/terms_<language>.json`.
///
/// The words are the approved ones and must not be edited here or in the
/// asset: a test compares them with the approved files in
/// `test/fixtures/terms/`.
class TermsDocument {
  const TermsDocument({
    required this.version,
    required this.effectiveDate,
    required this.welcome,
    required this.sections,
  });

  factory TermsDocument.fromJson(Map<String, dynamic> json) => TermsDocument(
        version: json['version'] as String,
        effectiveDate: json['effectiveDate'] as String,
        welcome: json['welcome'] as String,
        sections: [
          for (final section in json['sections'] as List<dynamic>)
            [
              for (final block in (section as Map<String, dynamic>)['blocks']
                  as List<dynamic>)
                TermsBlock.fromJson(block as Map<String, dynamic>),
            ],
        ],
      );

  /// The version the app asks people to accept.
  static const String currentVersion = '1.0';

  static const int sectionCount = 22;
  static const int keyPointCount = 6;

  final String version;
  final String effectiveDate;
  final String welcome;

  /// The text of each section, in order. Section 1 is the first.
  final List<List<TermsBlock>> sections;

  /// What opening section [number] shows. The first one starts with the
  /// welcome paragraph and the effective date.
  List<TermsBlock> section(int number) => [
        if (number == 1) ...[
          TermsBlock(text: welcome),
          TermsBlock(text: effectiveDate),
        ],
        ...sections[number - 1],
      ];

  /// The Arabic text is the official one; every other language of the app
  /// gets the English text.
  static Future<TermsDocument> load(
    String languageCode, {
    AssetBundle? bundle,
  }) async {
    final language = languageCode == 'ar' ? 'ar' : 'en';
    final source = await (bundle ?? rootBundle).loadString(
      'assets/legal/terms_$language.json',
    );
    return TermsDocument.fromJson(jsonDecode(source) as Map<String, dynamic>);
  }
}

/// A clause ("2.1 These Terms…"), a bullet or a plain paragraph.
class TermsBlock {
  const TermsBlock({required this.text, this.clause, this.bullet = false});

  factory TermsBlock.fromJson(Map<String, dynamic> json) => TermsBlock(
        text: json['text'] as String,
        clause: json['clause'] as String?,
        bullet: json['bullet'] == true,
      );

  final String text;

  /// The clause number as written ("2.1", "٢-١"), or null.
  final String? clause;
  final bool bullet;
}
