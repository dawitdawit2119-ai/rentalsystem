import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/escrow_repository.dart';
import 'escrow_event.dart';
import 'escrow_state.dart';

class EscrowBloc extends Bloc<EscrowEvent, EscrowState> {
  final EscrowRepository escrowRepository;

  EscrowBloc({required this.escrowRepository}) : super(EscrowInitial()) {
    on<InitiateEscrowPaymentEvent>(_onInitiateEscrowPayment);
    on<VerifyEscrowPaymentEvent>(_onVerifyEscrowPayment);
    on<SubmitHandoverConfirmationEvent>(_onSubmitHandoverConfirmation);
  }

  Future<void> _onInitiateEscrowPayment(
    InitiateEscrowPaymentEvent event,
    Emitter<EscrowState> emit,
  ) async {
    emit(const EscrowLoading('Connecting to Ethiopian Payment Gateway...'));
    try {
      final tx = await escrowRepository.initiatePayment(
        contractId: event.contractId,
        provider: event.provider,
        totalAmount: event.amount,
        payerPhone: event.payerPhone,
      );
      emit(EscrowPaymentSuccess(
        transaction: tx,
        message: 'Escrow payment successfully processed and locked in sovereign holding.',
      ));
    } catch (e) {
      emit(EscrowError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onVerifyEscrowPayment(
    VerifyEscrowPaymentEvent event,
    Emitter<EscrowState> emit,
  ) async {
    emit(const EscrowLoading('Verifying payment reference...'));
    try {
      final tx = await escrowRepository.verifyPayment(
        txRef: event.txRef,
        contractId: event.contractId,
      );
      emit(EscrowPaymentSuccess(
        transaction: tx,
        message: 'Payment verified and escrow locked.',
      ));
    } catch (e) {
      emit(EscrowError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onSubmitHandoverConfirmation(
    SubmitHandoverConfirmationEvent event,
    Emitter<EscrowState> emit,
  ) async {
    emit(const EscrowLoading('Submitting mutual handover sign-off to Woreda Registry...'));
    try {
      await escrowRepository.confirmHandover(
        contractId: event.contractId,
        checklist: event.checklist,
      );
      emit(const EscrowHandoverSuccess(
        'Handover verified! Rent payment disbursed to Landlord and contract fully registered under Proclamation No. 1320/2024.',
      ));
    } catch (e) {
      emit(EscrowError(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
