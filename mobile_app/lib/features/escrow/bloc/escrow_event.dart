import 'package:equatable/equatable.dart';
import '../data/escrow_model.dart';

abstract class EscrowEvent extends Equatable {
  const EscrowEvent();

  @override
  List<Object?> get props => [];
}

class InitiateEscrowPaymentEvent extends EscrowEvent {
  final String contractId;
  final PaymentProvider provider;
  final double amount;
  final String payerPhone;

  const InitiateEscrowPaymentEvent({
    required this.contractId,
    required this.provider,
    required this.amount,
    required this.payerPhone,
  });

  @override
  List<Object?> get props => [contractId, provider, amount, payerPhone];
}

class VerifyEscrowPaymentEvent extends EscrowEvent {
  final String txRef;
  final String contractId;

  const VerifyEscrowPaymentEvent({
    required this.txRef,
    required this.contractId,
  });

  @override
  List<Object?> get props => [txRef, contractId];
}

class SubmitHandoverConfirmationEvent extends EscrowEvent {
  final String contractId;
  final HandoverChecklistModel checklist;

  const SubmitHandoverConfirmationEvent({
    required this.contractId,
    required this.checklist,
  });

  @override
  List<Object?> get props => [contractId, checklist];
}
