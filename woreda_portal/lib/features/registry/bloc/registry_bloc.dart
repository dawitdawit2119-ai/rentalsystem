import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/models/rental_contract.dart';
import '../../../core/network/portal_api_client.dart';

// Events
abstract class RegistryEvent extends Equatable {
  const RegistryEvent();

  @override
  List<Object?> get props => [];
}

class RegistryLoadRequested extends RegistryEvent {
  final String? subCity;
  final String? woreda;
  final ContractStatus? status;
  final String? searchQuery;

  const RegistryLoadRequested({
    this.subCity,
    this.woreda,
    this.status,
    this.searchQuery,
  });

  @override
  List<Object?> get props => [subCity, woreda, status, searchQuery];
}

class RegistryFilterUpdated extends RegistryEvent {
  final String? subCity;
  final String? woreda;
  final ContractStatus? status;
  final String? searchQuery;

  const RegistryFilterUpdated({
    this.subCity,
    this.woreda,
    this.status,
    this.searchQuery,
  });

  @override
  List<Object?> get props => [subCity, woreda, status, searchQuery];
}

class RegistryContractSealed extends RegistryEvent {
  final String contractId;
  final String clerkBadgeId;
  final String clerkName;
  final String remarks;

  const RegistryContractSealed({
    required this.contractId,
    required this.clerkBadgeId,
    required this.clerkName,
    required this.remarks,
  });

  @override
  List<Object?> get props => [contractId, clerkBadgeId, clerkName, remarks];
}

class RegistryContractFlagged extends RegistryEvent {
  final String contractId;
  final String reason;

  const RegistryContractFlagged({
    required this.contractId,
    required this.reason,
  });

  @override
  List<Object?> get props => [contractId, reason];
}

// States
abstract class RegistryState extends Equatable {
  const RegistryState();

  @override
  List<Object?> get props => [];
}

class RegistryLoading extends RegistryState {}

class RegistryLoaded extends RegistryState {
  final List<RentalContract> contracts;
  final String selectedSubCity;
  final String selectedWoreda;
  final ContractStatus? selectedStatus;
  final String searchQuery;
  final RentalContract? lastUpdatedContract;

  const RegistryLoaded({
    required this.contracts,
    required this.selectedSubCity,
    required this.selectedWoreda,
    this.selectedStatus,
    this.searchQuery = '',
    this.lastUpdatedContract,
  });

  @override
  List<Object?> get props => [
    contracts, selectedSubCity, selectedWoreda, selectedStatus, searchQuery, lastUpdatedContract
  ];

  RegistryLoaded copyWith({
    List<RentalContract>? contracts,
    String? selectedSubCity,
    String? selectedWoreda,
    ContractStatus? selectedStatus,
    bool clearStatus = false,
    String? searchQuery,
    RentalContract? lastUpdatedContract,
  }) {
    return RegistryLoaded(
      contracts: contracts ?? this.contracts,
      selectedSubCity: selectedSubCity ?? this.selectedSubCity,
      selectedWoreda: selectedWoreda ?? this.selectedWoreda,
      selectedStatus: clearStatus ? null : (selectedStatus ?? this.selectedStatus),
      searchQuery: searchQuery ?? this.searchQuery,
      lastUpdatedContract: lastUpdatedContract ?? this.lastUpdatedContract,
    );
  }
}

class RegistryError extends RegistryState {
  final String message;

  const RegistryError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class RegistryBloc extends Bloc<RegistryEvent, RegistryState> {
  final PortalApiClient apiClient;

  RegistryBloc({required this.apiClient}) : super(RegistryLoading()) {
    on<RegistryLoadRequested>(_onLoad);
    on<RegistryFilterUpdated>(_onFilterUpdated);
    on<RegistryContractSealed>(_onContractSealed);
    on<RegistryContractFlagged>(_onContractFlagged);
  }

  Future<void> _onLoad(
    RegistryLoadRequested event,
    Emitter<RegistryState> emit,
  ) async {
    emit(RegistryLoading());
    try {
      final contracts = await apiClient.getContracts(
        subCity: event.subCity,
        woreda: event.woreda,
        status: event.status,
        searchQuery: event.searchQuery,
      );

      emit(RegistryLoaded(
        contracts: contracts,
        selectedSubCity: event.subCity ?? 'Bole',
        selectedWoreda: event.woreda ?? 'Woreda 03',
        selectedStatus: event.status,
        searchQuery: event.searchQuery ?? '',
      ));
    } catch (e) {
      emit(RegistryError(e.toString()));
    }
  }

  Future<void> _onFilterUpdated(
    RegistryFilterUpdated event,
    Emitter<RegistryState> emit,
  ) async {
    final subCity = event.subCity ?? (state is RegistryLoaded ? (state as RegistryLoaded).selectedSubCity : 'Bole');
    final woreda = event.woreda ?? (state is RegistryLoaded ? (state as RegistryLoaded).selectedWoreda : 'Woreda 03');
    final status = event.status;
    final query = event.searchQuery ?? (state is RegistryLoaded ? (state as RegistryLoaded).searchQuery : '');

    try {
      final contracts = await apiClient.getContracts(
        subCity: subCity,
        woreda: woreda,
        status: status,
        searchQuery: query,
      );

      emit(RegistryLoaded(
        contracts: contracts,
        selectedSubCity: subCity,
        selectedWoreda: woreda,
        selectedStatus: status,
        searchQuery: query,
      ));
    } catch (e) {
      emit(RegistryError(e.toString()));
    }
  }

  Future<void> _onContractSealed(
    RegistryContractSealed event,
    Emitter<RegistryState> emit,
  ) async {
    try {
      final updated = await apiClient.registerAndSealContract(
        contractId: event.contractId,
        clerkBadgeId: event.clerkBadgeId,
        clerkName: event.clerkName,
        remarks: event.remarks,
      );

      if (state is RegistryLoaded) {
        final current = state as RegistryLoaded;
        final list = current.contracts.map((c) => c.id == updated.id ? updated : c).toList();
        emit(current.copyWith(contracts: list, lastUpdatedContract: updated));
      }
    } catch (e) {
      emit(RegistryError(e.toString()));
    }
  }

  Future<void> _onContractFlagged(
    RegistryContractFlagged event,
    Emitter<RegistryState> emit,
  ) async {
    try {
      final updated = await apiClient.flagContractViolation(
        contractId: event.contractId,
        reason: event.reason,
      );

      if (state is RegistryLoaded) {
        final current = state as RegistryLoaded;
        final list = current.contracts.map((c) => c.id == updated.id ? updated : c).toList();
        emit(current.copyWith(contracts: list, lastUpdatedContract: updated));
      }
    } catch (e) {
      emit(RegistryError(e.toString()));
    }
  }
}
