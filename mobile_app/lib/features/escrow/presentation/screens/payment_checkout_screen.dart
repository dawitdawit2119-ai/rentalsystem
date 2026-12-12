import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../contracts/bloc/contract_bloc.dart';
import '../../../contracts/bloc/contract_event.dart';
import '../../../contracts/data/contract_model.dart';
import '../../bloc/escrow_bloc.dart';
import '../../bloc/escrow_event.dart';
import '../../bloc/escrow_state.dart';
import '../../data/escrow_model.dart';

class PaymentCheckoutScreen extends StatefulWidget {
  final String contractId;
  final ContractModel contract;

  const PaymentCheckoutScreen({
    super.key,
    required this.contractId,
    required this.contract,
  });

  @override
  State<PaymentCheckoutScreen> createState() => _PaymentCheckoutScreenState();
}

class _PaymentCheckoutScreenState extends State<PaymentCheckoutScreen> {
  PaymentProvider _selectedProvider = PaymentProvider.telebirr;
  final TextEditingController _phoneController = TextEditingController(text: '0911223344');

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _processPayment() {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter phone number for payment processing'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    context.read<EscrowBloc>().add(
          InitiateEscrowPaymentEvent(
            contractId: widget.contractId,
            provider: _selectedProvider,
            amount: widget.contract.totalInitialEscrow,
            payerPhone: phone,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat('#,##0', 'en_US');
    final total = widget.contract.totalInitialEscrow;

    return BlocListener<EscrowBloc, EscrowState>(
      listener: (context, state) {
        if (state is EscrowPaymentSuccess) {
          context.read<ContractBloc>().add(RefreshContractEvent(widget.contractId));
          showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (_) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.check_circle, color: AppColors.primary, size: 28),
                  SizedBox(width: 10),
                  Text('Escrow Funded'),
                ],
              ),
              content: Text(
                '${currencyFormatter.format(total)} ETB is now securely locked in the platform escrow account. Funds will only be released to the landlord upon physical property handover inspection.',
                style: const TextStyle(fontSize: 13.5, height: 1.4),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.go('/contracts/${widget.contractId}');
                  },
                  child: const Text('Back to Contract'),
                ),
              ],
            ),
          );
        } else if (state is EscrowError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Escrow Payment Checkout'),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Security Assurance Banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: AppColors.primary, size: 28),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sovereign Escrow Protection',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Your deposit is safeguarded under Proclamation No. 1320/2024 and cannot be touched by the landlord until handover is ratified.',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.primaryDark,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Financial Breakdown Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Payment Summary',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Divider(height: 20),
                    _buildLineItem(
                      'First Month Agreed Rent',
                      '${currencyFormatter.format(widget.contract.rentAmount)} ETB',
                    ),
                    const SizedBox(height: 8),
                    _buildLineItem(
                      'Security Deposit (2 Months Max)',
                      '${currencyFormatter.format(widget.contract.securityDeposit)} ETB',
                      subtext: 'Refundable at lease conclusion per proclamation',
                    ),
                    const SizedBox(height: 8),
                    _buildLineItem(
                      'Regulated Platform Escrow Fee (2.5%)',
                      '${currencyFormatter.format(widget.contract.platformFee)} ETB',
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Due Now',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${currencyFormatter.format(total)} ETB',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Payment Provider Selection
              const Text(
                'Select Ethiopian Payment Gateway',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              // Option 1: Telebirr
              _buildProviderTile(
                provider: PaymentProvider.telebirr,
                title: 'Telebirr / ቴሌብር',
                subtitle: 'Direct debit via Ethio Telecom mobile money',
                brandColor: AppColors.telebirr,
                icon: Icons.phone_android_rounded,
              ),
              const SizedBox(height: 10),

              // Option 2: Chapa
              _buildProviderTile(
                provider: PaymentProvider.chapa,
                title: 'Chapa Gateway / ቻፓ',
                subtitle: 'Commercial Bank of Ethiopia, Awash, CBE Birr & Cards',
                brandColor: AppColors.chapa,
                icon: Icons.account_balance_rounded,
              ),
              const SizedBox(height: 20),

              // Phone Number Input
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedProvider == PaymentProvider.telebirr
                          ? 'Telebirr Account Mobile Number'
                          : 'Payer Contact Mobile Number',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.phone, size: 20),
                        hintText: '0911223344',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Checkout Button
              BlocBuilder<EscrowBloc, EscrowState>(
                builder: (context, state) {
                  final isLoading = state is EscrowLoading;
                  return ElevatedButton(
                    onPressed: !isLoading ? _processPayment : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedProvider == PaymentProvider.telebirr
                          ? AppColors.telebirr
                          : AppColors.chapa,
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text('Pay ${currencyFormatter.format(total)} ETB via ${_selectedProvider.label.split(' / ').first}'),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLineItem(String label, String value, {String? subtext}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              if (subtext != null)
                Text(
                  subtext,
                  style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                ),
            ],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildProviderTile({
    required PaymentProvider provider,
    required String title,
    required String subtitle,
    required Color brandColor,
    required IconData icon,
  }) {
    final isSelected = _selectedProvider == provider;

    return GestureDetector(
      onTap: () => setState(() => _selectedProvider = provider),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? brandColor : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: brandColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: brandColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Radio<PaymentProvider>(
              value: provider,
              groupValue: _selectedProvider,
              activeColor: brandColor,
              onChanged: (val) {
                if (val != null) setState(() => _selectedProvider = val);
              },
            ),
          ],
        ),
      ),
    );
  }
}
