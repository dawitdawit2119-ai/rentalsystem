import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthFinSubmitted extends AuthEvent {
  final String fin;
  final String role;

  const AuthFinSubmitted({
    required this.fin,
    required this.role,
  });

  @override
  List<Object?> get props => [fin, role];
}

class AuthOtpSubmitted extends AuthEvent {
  final String transactionId;
  final String otp;
  final String role;
  final String? rawFin;

  const AuthOtpSubmitted({
    required this.transactionId,
    required this.otp,
    required this.role,
    this.rawFin,
  });

  @override
  List<Object?> get props => [transactionId, otp, role, rawFin];
}

class AuthOtpResendRequested extends AuthEvent {
  final String fin;
  final String role;

  const AuthOtpResendRequested({
    required this.fin,
    required this.role,
  });

  @override
  List<Object?> get props => [fin, role];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
