import 'package:flutter/foundation.dart';

@immutable
abstract class FeedbackEvent {
  const FeedbackEvent();
}

/// Triggered when the owner taps the CSV export button.
/// The BLoC will first authenticate via biometric, then export.
class ExportCsvRequested extends FeedbackEvent {
  const ExportCsvRequested();
}

/// Reset the bloc back to idle (e.g., after snackbar shown).
class FeedbackEventReset extends FeedbackEvent {
  const FeedbackEventReset();
}
