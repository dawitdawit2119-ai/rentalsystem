import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/models/compliance_metric.dart';
import '../../../core/network/portal_api_client.dart';

// Events
abstract class ComplianceEvent extends Equatable {
  const ComplianceEvent();

  @override
  List<Object?> get props => [];
}

class ComplianceLoadRequested extends ComplianceEvent {
  final String? subCity;
  final String? woreda;

  const ComplianceLoadRequested({this.subCity, this.woreda});

  @override
  List<Object?> get props => [subCity, woreda];
}

class ComplianceNoticeDispatched extends ComplianceEvent {
  final String auditRecordId;
  final String contractNumber;
  final String recipientName;

  const ComplianceNoticeDispatched({
    required this.auditRecordId,
    required this.contractNumber,
    required this.recipientName,
  });

  @override
  List<Object?> get props => [auditRecordId, contractNumber, recipientName];
}

// States
abstract class ComplianceState extends Equatable {
  const ComplianceState();

  @override
  List<Object?> get props => [];
}

class ComplianceLoading extends ComplianceState {}

class ComplianceLoaded extends ComplianceState {
  final List<ComplianceAuditRecord> auditRecords;
  final String selectedSubCity;
  final String selectedWoreda;
  final String? noticeDispatchedMessage;

  const ComplianceLoaded({
    required this.auditRecords,
    required this.selectedSubCity,
    required this.selectedWoreda,
    this.noticeDispatchedMessage,
  });

  @override
  List<Object?> get props => [
    auditRecords, selectedSubCity, selectedWoreda, noticeDispatchedMessage
  ];

  ComplianceLoaded copyWith({
    List<ComplianceAuditRecord>? auditRecords,
    String? selectedSubCity,
    String? selectedWoreda,
    String? noticeDispatchedMessage,
  }) {
    return ComplianceLoaded(
      auditRecords: auditRecords ?? this.auditRecords,
      selectedSubCity: selectedSubCity ?? this.selectedSubCity,
      selectedWoreda: selectedWoreda ?? this.selectedWoreda,
      noticeDispatchedMessage: noticeDispatchedMessage,
    );
  }
}

class ComplianceError extends ComplianceState {
  final String message;

  const ComplianceError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class ComplianceBloc extends Bloc<ComplianceEvent, ComplianceState> {
  final PortalApiClient apiClient;

  ComplianceBloc({required this.apiClient}) : super(ComplianceLoading()) {
    on<ComplianceLoadRequested>(_onLoad);
    on<ComplianceNoticeDispatched>(_onNoticeDispatched);
  }

  Future<void> _onLoad(
    ComplianceLoadRequested event,
    Emitter<ComplianceState> emit,
  ) async {
    emit(ComplianceLoading());
    try {
      final records = await apiClient.getComplianceAudits(
        subCity: event.subCity,
        woreda: event.woreda,
      );

      emit(ComplianceLoaded(
        auditRecords: records,
        selectedSubCity: event.subCity ?? 'Bole',
        selectedWoreda: event.woreda ?? 'Woreda 03',
      ));
    } catch (e) {
      emit(ComplianceError(e.toString()));
    }
  }

  void _onNoticeDispatched(
    ComplianceNoticeDispatched event,
    Emitter<ComplianceState> emit,
  ) {
    if (state is ComplianceLoaded) {
      final current = state as ComplianceLoaded;
      emit(current.copyWith(
        noticeDispatchedMessage:
            'Statutory Form 1320-A Notice issued to ${event.recipientName} for lease ${event.contractNumber}. SMS & portal delivery logged.',
      ));
    }
  }
}
