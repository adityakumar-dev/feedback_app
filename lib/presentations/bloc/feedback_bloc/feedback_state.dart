import 'package:flutter/foundation.dart';

@immutable
abstract class FeedbackState {
  const FeedbackState();
}

/// Initial idle state
class FeedbackInitial extends FeedbackState {
  const FeedbackInitial();
}

/// Biometric auth + CSV generation in progress
class FeedbackExporting extends FeedbackState {
  const FeedbackExporting();
}

/// Export completed successfully
class FeedbackExportSuccess extends FeedbackState {
  final String filePath;
  const FeedbackExportSuccess(this.filePath);
}

/// Biometric auth was denied / failed
class FeedbackAuthDenied extends FeedbackState {
  const FeedbackAuthDenied();
}

/// Export failed due to an unexpected error
class FeedbackExportFailure extends FeedbackState {
  final String message;
  const FeedbackExportFailure(this.message);
}
