import 'package:equatable/equatable.dart';
import '../data/escrow_model.dart';

abstract class EscrowState extends Equatable {
  const EscrowState();

  @override
  List<Object?> get props => [];
}

class EscrowInitial extends EscrowState {}

class EscrowLoading extends EscrowState {
  final String message;
  const EscrowLoading(this.message);

  @override
  List<Object?> get props => [message];
}

class EscrowPaymentInitiated extends EscrowState {
  final EscrowTransactionModel transaction;
  const EscrowPaymentInitiated(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

class EscrowPaymentSuccess extends EscrowState {
  final EscrowTransactionModel transaction;
  final String message;

  const EscrowPaymentSuccess({
    required this.transaction,
    required this.message,
  });

  @override
  List<Object?> get props => [transaction, message];
}

class EscrowHandoverSuccess extends EscrowState {
  final String message;
  const EscrowHandoverSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class EscrowError extends EscrowState {
  final String message;
  const EscrowError(this.message);

  @override
  List<Object?> get props => [message];
}
