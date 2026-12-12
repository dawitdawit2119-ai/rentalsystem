import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthFinSubmitted>(_onAuthFinSubmitted);
    on<AuthOtpSubmitted>(_onAuthOtpSubmitted);
    on<AuthOtpResendRequested>(_onAuthOtpResendRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Checking existing session...'));
    try {
      final user = await authRepository.getCurrentUser();
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (_) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onAuthFinSubmitted(
    AuthFinSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Verifying Fayda National ID with NIDP...'));
    try {
      final result = await authRepository.initiateFaydaAuth(
        fin: event.fin,
        role: event.role,
      );
      emit(
        AuthFinInitiated(
          transactionId: result.transactionId,
          maskedPhone: result.maskedPhone,
          expiresInSeconds: result.expiresInSeconds,
          rawFin: event.fin,
          role: event.role,
          message: result.message,
        ),
      );
    } catch (e) {
      emit(AuthFailureState(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onAuthOtpSubmitted(
    AuthOtpSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Authenticating 6-digit Fayda OTP...'));
    try {
      final user = await authRepository.verifyFaydaOtp(
        transactionId: event.transactionId,
        otp: event.otp,
        role: event.role,
        rawFin: event.rawFin,
      );
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthFailureState(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onAuthOtpResendRequested(
    AuthOtpResendRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Resending Fayda eKYC code...'));
    try {
      final result = await authRepository.initiateFaydaAuth(
        fin: event.fin,
        role: event.role,
      );
      emit(
        AuthFinInitiated(
          transactionId: result.transactionId,
          maskedPhone: result.maskedPhone,
          expiresInSeconds: result.expiresInSeconds,
          rawFin: event.fin,
          role: event.role,
          message: 'A new 6-digit OTP code has been dispatched.',
        ),
      );
    } catch (e) {
      emit(AuthFailureState(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Securely ending session...'));
    await authRepository.logout();
    emit(AuthUnauthenticated());
  }
}
