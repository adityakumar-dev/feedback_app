import 'package:flutter/foundation.dart';

@immutable
class UserStepState {
  final int currentStep;
  final int? id;
  final String name;
  final String email;
  final String phone;
  final String bugDescription;
  final List<String> mediaPath;
  final DateTime? createdAt;
  final bool isSubmitting;
  final String? errorMessage;

  const UserStepState({
    required this.currentStep,
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.bugDescription,
    required this.mediaPath,
    this.createdAt,
    required this.isSubmitting,
    this.errorMessage,
  });

  factory UserStepState.initial() {
    return const UserStepState(
      currentStep: 1,
      id: null,
      name: '',
      email: '',
      phone: '',
      bugDescription: '',
      mediaPath: [],
      createdAt: null,
      isSubmitting: false,
    );
  }

  UserStepState copyWith({
    int? currentStep,
    int? id,
    String? name,
    String? email,
    String? phone,
    String? bugDescription,
    List<String>? mediaPath,
    DateTime? createdAt,
    bool? isSubmitting,
    String? errorMessage,
  }) {
    return UserStepState(
      currentStep: currentStep ?? this.currentStep,
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      bugDescription: bugDescription ?? this.bugDescription,
      mediaPath: mediaPath ?? this.mediaPath,
      createdAt: createdAt ?? this.createdAt,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
    );
  }
}
