import 'package:flutter/foundation.dart';

@immutable
abstract class UserStepEvent {
  const UserStepEvent();
}

class ContactInfoChanged extends UserStepEvent {
  final String name;
  final String email;
  final String phone;

  const ContactInfoChanged({
    required this.name,
    required this.email,
    required this.phone,
  });
}

class BugDescriptionChanged extends UserStepEvent {
  final String bugDescription;

  const BugDescriptionChanged(this.bugDescription);
}

class AttachmentAdded extends UserStepEvent {
  final String filepath;

  const AttachmentAdded(this.filepath);
}

class AttachmentRemoved extends UserStepEvent {
  final int index;

  const AttachmentRemoved(this.index);
}

class NextStepRequested extends UserStepEvent {}

class PreviousStepRequested extends UserStepEvent {}

class ResetWizardRequested extends UserStepEvent {}

class SubmitFeedbackRequested extends UserStepEvent {}
