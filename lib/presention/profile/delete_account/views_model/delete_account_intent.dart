sealed class DeleteAccountIntent {}

/// "I understand this can't be undone" was tapped.
class ToggleUnderstoodIntent extends DeleteAccountIntent {}

/// "Delete my account".
class ConfirmDeletionIntent extends DeleteAccountIntent {}
