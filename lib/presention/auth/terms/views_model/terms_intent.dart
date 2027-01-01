sealed class TermsIntent {
  const TermsIntent();
}

/// The screen opened: read the legal text in the app's language.
final class LoadTermsIntent extends TermsIntent {
  const LoadTermsIntent(this.languageCode);
  final String languageCode;
}

/// A section's row was tapped.
final class ToggleSectionIntent extends TermsIntent {
  const ToggleSectionIntent(this.number);
  final int number;
}

/// The checkbox was tapped.
final class ToggleAgreedIntent extends TermsIntent {
  const ToggleAgreedIntent();
}

/// "Agree & continue".
final class AcceptTermsIntent extends TermsIntent {
  const AcceptTermsIntent();
}
