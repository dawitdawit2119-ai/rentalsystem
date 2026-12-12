import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/models/compliance_metric.dart';
import '../../../core/models/rental_contract.dart';
import '../../../core/network/portal_api_client.dart';

// Events
abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

class DashboardLoadRequested extends DashboardEvent {
  final String? subCity;
  final String? woreda;

  const DashboardLoadRequested({this.subCity, this.woreda});

  @override
  List<Object?> get props => [subCity, woreda];
}

class DashboardRefreshRequested extends DashboardEvent {
  final String? subCity;
  final String? woreda;

  const DashboardRefreshRequested({this.subCity, this.woreda});

  @override
  List<Object?> get props => [subCity, woreda];
}

// States
abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final DashboardMetrics metrics;
  final List<RentalContract> recentContracts;
  final List<RentalContract> urgentNearBreachContracts;
  final String currentSubCity;
  final String currentWoreda;

  const DashboardLoaded({
    required this.metrics,
    required this.recentContracts,
    required this.urgentNearBreachContracts,
    required this.currentSubCity,
    required this.currentWoreda,
  });

  @override
  List<Object?> get props => [
    metrics, recentContracts, urgentNearBreachContracts, currentSubCity, currentWoreda
  ];
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final PortalApiClient apiClient;

  DashboardBloc({required this.apiClient}) : super(DashboardLoading()) {
    on<DashboardLoadRequested>(_onLoad);
    on<DashboardRefreshRequested>(_onRefresh);
  }

  Future<void> _onLoad(
    DashboardLoadRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(DashboardLoading());
    try {
      final metrics = await apiClient.getDashboardMetrics(
        subCity: event.subCity,
        woreda: event.woreda,
      );

      final contracts = await apiClient.getContracts(
        subCity: event.subCity,
        woreda: event.woreda,
      );

      final nearBreach = contracts.where((c) => c.isNearBreach).toList();

      emit(DashboardLoaded(
        metrics: metrics,
        recentContracts: contracts.take(6).toList(),
        urgentNearBreachContracts: nearBreach,
        currentSubCity: event.subCity ?? 'Bole',
        currentWoreda: event.woreda ?? 'Woreda 03',
      ));
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }

  Future<void> _onRefresh(
    DashboardRefreshRequested event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final metrics = await apiClient.getDashboardMetrics(
        subCity: event.subCity,
        woreda: event.woreda,
      );

      final contracts = await apiClient.getContracts(
        subCity: event.subCity,
        woreda: event.woreda,
      );

      final nearBreach = contracts.where((c) => c.isNearBreach).toList();

      emit(DashboardLoaded(
        metrics: metrics,
        recentContracts: contracts.take(6).toList(),
        urgentNearBreachContracts: nearBreach,
        currentSubCity: event.subCity ?? 'Bole',
        currentWoreda: event.woreda ?? 'Woreda 03',
      ));
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }
}
