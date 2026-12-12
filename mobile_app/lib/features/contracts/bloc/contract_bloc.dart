import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/contract_repository.dart';
import 'contract_event.dart';
import 'contract_state.dart';

class ContractBloc extends Bloc<ContractEvent, ContractState> {
  final ContractRepository contractRepository;

  ContractBloc({required this.contractRepository}) : super(ContractInitial()) {
    on<FetchContractsEvent>(_onFetchContracts);
    on<FetchContractDetailEvent>(_onFetchContractDetail);
    on<SignContractWithFaydaEvent>(_onSignContractWithFayda);
    on<RefreshContractEvent>(_onRefreshContract);
  }

  Future<void> _onFetchContracts(
    FetchContractsEvent event,
    Emitter<ContractState> emit,
  ) async {
    emit(const ContractLoading(message: 'Loading rental agreements...'));
    try {
      final contracts = await contractRepository.getContracts();
      emit(ContractListLoaded(contracts));
    } catch (e) {
      emit(ContractError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onFetchContractDetail(
    FetchContractDetailEvent event,
    Emitter<ContractState> emit,
  ) async {
    emit(const ContractLoading(message: 'Loading contract details...'));
    try {
      final contract = await contractRepository.getContractById(event.contractId);
      emit(ContractDetailLoaded(contract));
    } catch (e) {
      emit(ContractError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onSignContractWithFayda(
    SignContractWithFaydaEvent event,
    Emitter<ContractState> emit,
  ) async {
    emit(const ContractLoading(message: 'Affixing Fayda digital signature...'));
    try {
      final updatedContract = await contractRepository.signContractWithFayda(
        contractId: event.contractId,
        otp: event.otp,
        signerRole: event.signerRole,
        finHash: event.finHash,
        signerName: event.signerName,
      );
      emit(ContractSignedSuccess(
        contract: updatedContract,
        message: 'Contract successfully signed using verified Fayda eKYC credential.',
      ));
      emit(ContractDetailLoaded(updatedContract));
    } catch (e) {
      emit(ContractError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onRefreshContract(
    RefreshContractEvent event,
    Emitter<ContractState> emit,
  ) async {
    try {
      final contract = await contractRepository.getContractById(event.contractId);
      emit(ContractDetailLoaded(contract));
    } catch (e) {
      emit(ContractError(e.toString()));
    }
  }
}
