import 'package:feedback_app/data/models/feedback_model.dart';
import 'package:feedback_app/data/repositories/feedback_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'user_step_event.dart';
import 'user_step_state.dart';

class UserStepBloc extends Bloc<UserStepEvent, UserStepState> {
  final FeedbackRepository _feedbackRepository;

  UserStepBloc(this._feedbackRepository) : super(UserStepState.initial()) {
    on<ContactInfoChanged>(_onContactInfoChanged);
    on<BugDescriptionChanged>(_onBugDescriptionChanged);
    on<AttachmentAdded>(_onAttachmentAdded);
    on<AttachmentRemoved>(_onAttachmentRemoved);
    on<NextStepRequested>(_onNextStepRequested);
    on<PreviousStepRequested>(_onPreviousStepRequested);
    on<ResetWizardRequested>(_onResetWizardRequested);
    on<SubmitFeedbackRequested>(_onSubmitFeedbackRequested);
  }

  void _onContactInfoChanged(
    ContactInfoChanged event,
    Emitter<UserStepState> emit,
  ) {
    emit(state.copyWith(
      name: event.name,
      email: event.email,
      phone: event.phone,
    ));
  }

  void _onBugDescriptionChanged(
    BugDescriptionChanged event,
    Emitter<UserStepState> emit,
  ) {
    emit(state.copyWith(bugDescription: event.bugDescription));
  }

  void _onAttachmentAdded(
    AttachmentAdded event,
    Emitter<UserStepState> emit,
  ) {
    final updated = List<String>.from(state.mediaPath)..add(event.filepath);
    emit(state.copyWith(mediaPath: updated));
  }

  void _onAttachmentRemoved(
    AttachmentRemoved event,
    Emitter<UserStepState> emit,
  ) {
    final updated = List<String>.from(state.mediaPath)..removeAt(event.index);
    emit(state.copyWith(mediaPath: updated));
  }

  void _onNextStepRequested(
    NextStepRequested event,
    Emitter<UserStepState> emit,
  ) {
    if (state.currentStep == 1) {
      // Step 1 Validation
      if (state.name.trim().isEmpty) {
        emit(state.copyWith(errorMessage: "Please enter your name"));
        return;
      }
      final email = state.email.trim();
      if (email.isEmpty || !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
        emit(state.copyWith(errorMessage: "Please enter a valid email address"));
        return;
      }
      if (state.phone.trim().isEmpty) {
        emit(state.copyWith(errorMessage: "Please enter your phone number"));
        return;
      }
      emit(state.copyWith(currentStep: 2));
    } else if (state.currentStep == 2) {
      // Step 2 Validation
      if (state.bugDescription.trim().isEmpty) {
        emit(state.copyWith(errorMessage: "Please describe the issue"));
        return;
      }
      emit(state.copyWith(currentStep: 3));
    }
  }

  void _onPreviousStepRequested(
    PreviousStepRequested event,
    Emitter<UserStepState> emit,
  ) {
    if (state.currentStep > 1) {
      emit(state.copyWith(currentStep: state.currentStep - 1));
    }
  }

  void _onResetWizardRequested(
    ResetWizardRequested event,
    Emitter<UserStepState> emit,
  ) {
    emit(UserStepState.initial());
  }

  void _onSubmitFeedbackRequested(
    SubmitFeedbackRequested event,
    Emitter<UserStepState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final now = DateTime.now();
      final feedback = FeedbackModel(
        name: state.name,
        email: state.email,
        phone: state.phone,
        bugDescription: state.bugDescription,
        mediaPath: state.mediaPath.join(','), // Comma-separated list of paths
        createdAt: now,
      );
      final id = await _feedbackRepository.insertFeedback(feedback);
      emit(state.copyWith(
        id: id,
        createdAt: now,
        isSubmitting: false,
        currentStep: 4, // step 4 means thank you / completed
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: "Failed to save feedback: $e",
      ));
    }
  }
}
