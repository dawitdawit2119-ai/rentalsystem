import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/proclamation_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/bloc/auth_bloc.dart';
import '../../../auth/bloc/auth_state.dart';
import '../../../auth/data/user_model.dart';
import '../../bloc/contract_bloc.dart';
import '../../bloc/contract_event.dart';
import '../../bloc/contract_state.dart';
import '../../data/contract_model.dart';
import '../widgets/contract_status_stepper.dart';
import '../widgets/digital_signature_modal.dart';
import '../widgets/proclamation_badge.dart';

class ContractDetailScreen extends StatefulWidget {
  final String contractId;
  final ContractModel? initialContract;

  const ContractDetailScreen({
    super.key,
    required this.contractId,
    this.initialContract,
  });

  @override
  State<ContractDetailScreen> createState() => _ContractDetailScreenState();
}

class _ContractDetailScreenState extends State<ContractDetailScreen> {
  late ContractModel _contract;

  @override
  void initState() {
    super.initState();
    if (widget.initialContract != null) {
      _contract = widget.initialContract!;
    }
    context.read<ContractBloc>().add(FetchContractDetailEvent(widget.contractId));
  }

  void _showFaydaSignModal(String role) {
    DigitalSignatureModal.show(
      context,
      contract: _contract,
      signerRole: role,
    );
  }

  void _showVoiceDisputeDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.record_voice_over, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Amharic Voice Grievance', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'የድምፅ አቤቱታ ለወረዳው የመኖሪያ ቤት አስተዳደር አቤቱታ ሰሚ ኮሚቴ',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
            ),
            const SizedBox(height: 12),
            const Text(
              'Under Proclamation No. 1320/2024, voice grievances are automatically transcribed, analyzed for statutory violations, and submitted as an official administrative docket to your Woreda committee.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.mic, color: AppColors.primary, size: 24),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tap & Speak in Amharic', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        Text('Explain rent, utility, or eviction dispute', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.send_rounded, size: 16),
            label: const Text('Submit Docket'),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Voice grievance transcribed and queued for Woreda administrative review!'),
                  backgroundColor: AppColors.primary,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat('#,##0', 'en_US');

    return BlocConsumer<ContractBloc, ContractState>(
      listener: (context, state) {
        if (state is ContractSignedSuccess) {
          setState(() => _contract = state.contract);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.primary,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state is ContractDetailLoaded) {
          setState(() => _contract = state.contract);
        }
      },
      builder: (context, state) {
        final contract = (state is ContractDetailLoaded)
            ? state.contract
            : (state is ContractSignedSuccess ? state.contract : _contract);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(contract.contractNumber),
            actions: [
              IconButton(
                icon: const Icon(Icons.qr_code_2_rounded),
                tooltip: 'Legal Audit & QR Seal',
                onPressed: () {
                  context.push('/contracts/${contract.id}/audit-pdf', extra: contract);
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Status Stepper
                ContractStatusStepper(status: contract.status),
                const SizedBox(height: 16),

                // 30-Day Proclamation No. 1320/2024 Compliance Card
                ProclamationBadge(contract: contract),
                const SizedBox(height: 20),

                // Property Summary Card
                _buildCard(
                  title: 'Demised Property / የተከራየው ቤት',
                  icon: Icons.home_work_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contract.property?.title ?? 'Residential Residence',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        contract.property?.fullAddress ?? 'Addis Ababa',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildPropPill(
                            Icons.bed_outlined,
                            '${contract.property?.bedrooms ?? 1} Bedrooms',
                          ),
                          const SizedBox(width: 8),
                          _buildPropPill(
                            Icons.bathtub_outlined,
                            '${contract.property?.bathrooms ?? 1} Baths',
                          ),
                          if (contract.property?.areaSqm != null) ...[
                            const SizedBox(width: 8),
                            _buildPropPill(
                              Icons.square_foot_outlined,
                              '${contract.property!.areaSqm!.toInt()} m²',
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Parties Card
                _buildCard(
                  title: 'Parties & Fayda Status / ተዋዋይ ወገኖች',
                  icon: Icons.people_outline,
                  child: Column(
                    children: [
                      _buildPartyTile(
                        role: 'Landlord / አከራይ',
                        name: contract.landlordName,
                        phone: contract.landlordPhone ?? 'Protected',
                        isSigned: contract.signatures.any((s) => s.signerRole == 'LANDLORD'),
                      ),
                      const Divider(height: 20),
                      _buildPartyTile(
                        role: 'Tenant / ተከራይ',
                        name: contract.tenantName,
                        phone: contract.tenantPhone ?? 'Protected',
                        isSigned: contract.signatures.any((s) => s.signerRole == 'TENANT'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Financial & Escrow Terms Card
                _buildCard(
                  title: 'Financial & Escrow Terms / የክፍያ ዝርዝር',
                  icon: Icons.account_balance_wallet_outlined,
                  child: Column(
                    children: [
                      _buildFeeRow(
                        'Agreed Monthly Rent',
                        '${currencyFormatter.format(contract.rentAmount)} ETB',
                      ),
                      const SizedBox(height: 8),
                      _buildFeeRow(
                        'Security Deposit (Max ${ProclamationConstants.maxSecurityDepositMonths} Months)',
                        '${currencyFormatter.format(contract.securityDeposit)} ETB',
                        subtext:
                            'Mandated by Article 8 of Proclamation ${ProclamationConstants.proclamationNumber}',
                      ),
                      const SizedBox(height: 8),
                      _buildFeeRow(
                        'Regulated Escrow Platform Fee (2.5%)',
                        '${currencyFormatter.format(contract.platformFee)} ETB',
                      ),
                      const Divider(height: 24),
                      _buildFeeRow(
                        'Total Initial Escrow Obligation',
                        '${currencyFormatter.format(contract.totalInitialEscrow)} ETB',
                        isHighlight: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Statutory Terms Accordion
                _buildCard(
                  title: 'Statutory Rental Proclamation Clauses',
                  icon: Icons.gavel_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '• Proclamation No. 1320/2024 Enforced\n'
                        '• Statutory rent increase freeze during agreed term\n'
                        '• Escrow funds locked until mutual physical handover inspection\n'
                        '• Minimum 90 days advance eviction notice required by law',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.description_outlined, size: 16),
                              label: const Text('View Lease PDF', style: TextStyle(fontSize: 12)),
                              onPressed: () {
                                context.push(
                                  '/contracts/${contract.id}/audit-pdf',
                                  extra: contract,
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.mic_rounded, size: 16, color: AppColors.primary),
                              label: const Text('Voice Dispute', style: TextStyle(fontSize: 12, color: AppColors.primary)),
                              onPressed: () => _showVoiceDisputeDialog(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Action Buttons depending on role and contract status
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, authState) {
                    final role = (authState is AuthAuthenticated)
                        ? (authState.user.role == UserRole.landlord ? 'LANDLORD' : 'TENANT')
                        : 'TENANT';

                    final hasCurrentRoleSigned = contract.signatures
                        .any((s) => s.signerRole == role);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Button 1: Sign with Fayda OTP
                        if (!hasCurrentRoleSigned &&
                            (contract.status == ContractStatus.draft ||
                                contract.status == ContractStatus.awaitingSignatures))
                          ElevatedButton.icon(
                            icon: const Icon(Icons.fingerprint_rounded),
                            label: Text('Affix Fayda Signature as $role'),
                            onPressed: () => _showFaydaSignModal(role),
                          ),

                        // Button 2: Fund Escrow (for Tenant when signing phase requires or completes)
                        if (contract.status == ContractStatus.awaitingSignatures ||
                            contract.status == ContractStatus.draft) ...[
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.payment_rounded),
                            label: const Text('Pay Escrow Deposit (Telebirr / Chapa)'),
                            onPressed: () {
                              context.push(
                                '/escrow/${contract.id}/checkout',
                                extra: contract,
                              );
                            },
                          ),
                        ],

                        // Button 3: Escrow is Funded -> Handover confirmation
                        if (contract.status == ContractStatus.escrowFunded) ...[
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.key_rounded),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                            ),
                            label: const Text('Complete Handover & Release Escrow'),
                            onPressed: () {
                              context.push(
                                '/escrow/${contract.id}/handover',
                                extra: contract,
                              );
                            },
                          ),
                        ],

                        const SizedBox(height: 24),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const Divider(height: 22),
          child,
        ],
      ),
    );
  }

  Widget _buildPropPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildPartyTile({
    required String role,
    required String name,
    required String phone,
    required bool isSigned,
  }) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: isSigned ? AppColors.primaryContainer : AppColors.surfaceVariant,
          radius: 20,
          child: Icon(
            isSigned ? Icons.verified_user : Icons.person_outline,
            color: isSigned ? AppColors.primary : AppColors.textMuted,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                role,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textMuted),
              ),
              Text(
                name,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              Text(
                phone,
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isSigned ? AppColors.primaryContainer : AppColors.goldContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            isSigned ? 'Signed / ፈርሟል' : 'Pending / በመጠባበቅ',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: isSigned ? AppColors.primaryDark : AppColors.goldDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeeRow(String label, String value, {String? subtext, bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isHighlight ? 13 : 12,
                  fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w500,
                  color: isHighlight ? AppColors.textPrimary : AppColors.textSecondary,
                ),
              ),
              if (subtext != null)
                Text(
                  subtext,
                  style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                ),
            ],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isHighlight ? 15 : 13,
            fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w600,
            color: isHighlight ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
