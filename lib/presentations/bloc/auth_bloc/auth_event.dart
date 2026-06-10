import 'package:flutter/foundation.dart';

@immutable
abstract class AuthEvent {
  const AuthEvent();
}

class LoginRequested extends AuthEvent {}

class LogoutRequested extends AuthEvent {}
