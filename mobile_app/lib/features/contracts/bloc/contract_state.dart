import 'package:equatable/equatable.dart';
import '../data/contract_model.dart';

abstract class ContractState extends Equatable {
  const ContractState();

  @override
  List<Object?> get props => [];
}

class ContractInitial extends ContractState {}

class ContractLoading extends ContractState {
  final String? message;
  const ContractLoading({this.message});

  @override
  List<Object?> get props => [message];
}

class ContractListLoaded extends ContractState {
  final List<ContractModel> contracts;
  const ContractListLoaded(this.contracts);

  @override
  List<Object?> get props => [contracts];
}

class ContractDetailLoaded extends ContractState {
  final ContractModel contract;
  const ContractDetailLoaded(this.contract);

  @override
  List<Object?> get props => [contract];
}

class ContractSignedSuccess extends ContractState {
  final ContractModel contract;
  final String message;

  const ContractSignedSuccess({
    required this.contract,
    required this.message,
  });

  @override
  List<Object?> get props => [contract, message];
}

class ContractError extends ContractState {
  final String message;
  const ContractError(this.message);

  @override
  List<Object?> get props => [message];
}
