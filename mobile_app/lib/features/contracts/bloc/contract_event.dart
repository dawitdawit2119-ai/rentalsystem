import 'package:equatable/equatable.dart';

abstract class ContractEvent extends Equatable {
  const ContractEvent();

  @override
  List<Object?> get props => [];
}

class FetchContractsEvent extends ContractEvent {
  const FetchContractsEvent();
}

class FetchContractDetailEvent extends ContractEvent {
  final String contractId;

  const FetchContractDetailEvent(this.contractId);

  @override
  List<Object?> get props => [contractId];
}

class SignContractWithFaydaEvent extends ContractEvent {
  final String contractId;
  final String otp;
  final String signerRole;
  final String finHash;
  final String signerName;

  const SignContractWithFaydaEvent({
    required this.contractId,
    required this.otp,
    required this.signerRole,
    required this.finHash,
    required this.signerName,
  });

  @override
  List<Object?> get props => [
        contractId,
        otp,
        signerRole,
        finHash,
        signerName,
      ];
}

class RefreshContractEvent extends ContractEvent {
  final String contractId;

  const RefreshContractEvent(this.contractId);

  @override
  List<Object?> get props => [contractId];
}
