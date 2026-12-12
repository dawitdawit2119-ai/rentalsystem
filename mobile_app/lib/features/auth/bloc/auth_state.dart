import 'package:equatable/equatable.dart';
import '../data/user_model.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {
  final String? message;
  const AuthLoading({this.message});

  @override
  List<Object?> get props => [message];
}

class AuthFinInitiated extends AuthState {
  final String transactionId;
  final String maskedPhone;
  final int expiresInSeconds;
  final String rawFin;
  final String role;
  final String message;

  const AuthFinInitiated({
    required this.transactionId,
    required this.maskedPhone,
    required this.expiresInSeconds,
    required this.rawFin,
    required this.role,
    required this.message,
  });

  @override
  List<Object?> get props => [
        transactionId,
        maskedPhone,
        expiresInSeconds,
        rawFin,
        role,
        message,
      ];
}

class AuthAuthenticated extends AuthState {
  final UserModel user;
  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {}

class AuthFailureState extends AuthState {
  final String message;
  const AuthFailureState(this.message);

  @override
  List<Object?> get props => [message];
}
