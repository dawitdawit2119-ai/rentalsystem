import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/models/clerk_user.dart';
import '../../../core/network/portal_api_client.dart';

// Events
abstract class ClerkAuthEvent extends Equatable {
  const ClerkAuthEvent();

  @override
  List<Object?> get props => [];
}

class ClerkLoginRequested extends ClerkAuthEvent {
  final String badgeId;
  final String password;
  final String subCity;
  final String woreda;

  const ClerkLoginRequested({
    required this.badgeId,
    required this.password,
    required this.subCity,
    required this.woreda,
  });

  @override
  List<Object?> get props => [badgeId, password, subCity, woreda];
}

class ClerkLogoutRequested extends ClerkAuthEvent {
  const ClerkLogoutRequested();
}

class ClerkSessionRestored extends ClerkAuthEvent {
  final ClerkUser clerk;

  const ClerkSessionRestored(this.clerk);

  @override
  List<Object?> get props => [clerk];
}

class ClerkJurisdictionChanged extends ClerkAuthEvent {
  final String subCity;
  final String woreda;

  const ClerkJurisdictionChanged({
    required this.subCity,
    required this.woreda,
  });

  @override
  List<Object?> get props => [subCity, woreda];
}

// States
abstract class ClerkAuthState extends Equatable {
  const ClerkAuthState();

  @override
  List<Object?> get props => [];
}

class ClerkAuthInitial extends ClerkAuthState {}

class ClerkAuthLoading extends ClerkAuthState {}

class ClerkAuthenticated extends ClerkAuthState {
  final ClerkUser clerk;

  const ClerkAuthenticated(this.clerk);

  @override
  List<Object?> get props => [clerk];
}

class ClerkAuthFailure extends ClerkAuthState {
  final String errorMessage;

  const ClerkAuthFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}

// BLoC
class ClerkAuthBloc extends Bloc<ClerkAuthEvent, ClerkAuthState> {
  final PortalApiClient apiClient;

  ClerkAuthBloc({required this.apiClient}) : super(ClerkAuthInitial()) {
    on<ClerkLoginRequested>(_onLoginRequested);
    on<ClerkLogoutRequested>(_onLogoutRequested);
    on<ClerkSessionRestored>(_onSessionRestored);
    on<ClerkJurisdictionChanged>(_onJurisdictionChanged);
  }

  Future<void> _onLoginRequested(
    ClerkLoginRequested event,
    Emitter<ClerkAuthState> emit,
  ) async {
    emit(ClerkAuthLoading());
    try {
      if (event.badgeId.trim().isEmpty) {
        emit(const ClerkAuthFailure('Please enter your official Municipal Clerk Badge ID'));
        return;
      }

      final clerk = await apiClient.loginClerk(
        badgeId: event.badgeId,
        password: event.password,
        subCity: event.subCity,
        woreda: event.woreda,
      );

      emit(ClerkAuthenticated(clerk));
    } catch (e) {
      emit(ClerkAuthFailure(e.toString().replaceAll('Exception: ', '')));
    }
  }

  void _onLogoutRequested(
    ClerkLogoutRequested event,
    Emitter<ClerkAuthState> emit,
  ) {
    apiClient.clearAuthToken();
    emit(ClerkAuthInitial());
  }

  void _onSessionRestored(
    ClerkSessionRestored event,
    Emitter<ClerkAuthState> emit,
  ) {
    apiClient.setAuthToken(event.clerk.token);
    emit(ClerkAuthenticated(event.clerk));
  }

  void _onJurisdictionChanged(
    ClerkJurisdictionChanged event,
    Emitter<ClerkAuthState> emit,
  ) {
    if (state is ClerkAuthenticated) {
      final current = (state as ClerkAuthenticated).clerk;
      final updated = current.copyWith(
        subCity: event.subCity,
        woreda: event.woreda,
      );
      emit(ClerkAuthenticated(updated));
    }
  }
}
