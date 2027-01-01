import 'package:equatable/equatable.dart';

import '../terms_data/terms_document.dart';

class TermsState extends Equatable {
  const TermsState({
    this.document,
    this.openSections = const {},
    this.agreed = false,
    this.saving = false,
    this.accepted = false,
  });

  /// The legal text; null for the moment it takes to read it from the app.
  final TermsDocument? document;

  /// The numbers of the open sections.
  final Set<int> openSections;

  /// Whether the checkbox is checked.
  final bool agreed;
  final bool saving;

  /// "Agree & continue" was saved: the screen closes.
  final bool accepted;

  TermsState copyWith({
    TermsDocument? document,
    Set<int>? openSections,
    bool? agreed,
    bool? saving,
    bool? accepted,
  }) =>
      TermsState(
        document: document ?? this.document,
        openSections: openSections ?? this.openSections,
        agreed: agreed ?? this.agreed,
        saving: saving ?? this.saving,
        accepted: accepted ?? this.accepted,
      );

  @override
  List<Object?> get props => [document, openSections, agreed, saving, accepted];
}
