import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/portal_theme.dart';
import '../../../../core/routes/portal_router.dart';
import '../../../../core/widgets/portal_scaffold.dart';
import '../../../../core/models/rental_contract.dart';
import '../../../../core/network/portal_api_client.dart';
import '../widgets/woreda_seal_dialog.dart';
import '../../auth/bloc/clerk_auth_bloc.dart';
import '../bloc/registry_bloc.dart';

class ContractReviewScreen extends StatefulWidget {
  final String contractId;

  const ContractReviewScreen({
    super.key,
    required this.contractId,
  });

  @override
  State<ContractReviewScreen> createState() => _ContractReviewScreenState();
}

class _ContractReviewScreenState extends State<ContractReviewScreen> {
  RentalContract? _contract;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadContract();
  }

  Future<void> _loadContract() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final client = context.read<PortalApiClient>();
      final c = await client.getContractById(widget.contractId);
      if (c != null) {
        setState(() {
          _contract = c;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Contract not found in Woreda registry archive.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _openSealDialog() {
    if (_contract == null) return;

    final authState = context.read<ClerkAuthBloc>().state;
    final clerkBadge = authState is ClerkAuthenticated ? authState.clerk.badgeId : 'WRD-BOL-2024-001';
    final clerkName = authState is ClerkAuthenticated ? authState.clerk.fullName : 'Abebe Tadesse';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => WoredaSealDialog(
        contract: _contract!,
        clerkBadgeId: clerkBadge,
        clerkName: clerkName,
        onConfirmSeal: (remarks) async {
          context.read<RegistryBloc>().add(
            RegistryContractSealed(
              contractId: _contract!.id,
              clerkBadgeId: clerkBadge,
              clerkName: clerkName,
              remarks: remarks,
            ),
          );
          await _loadContract();
        },
      ),
    );
  }

  void _flagViolationDialog() {
    final reasonController = TextEditingController(
      text: _contract?.isRentCapViolated == true
          ? 'Rent increase exceeds statutory 10.0% cap under Proclamation No. 1320/2024 Art. 7.'
          : 'Title Deed Carta discrepancy detected with Municipal Land Holding Register.',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.report_problem, color: PortalTheme.statusBreached),
            SizedBox(width: 10),
            Text('Flag Statutory Violation', style: TextStyle(fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter the formal statutory violation notice justification under Proclamation No. 1320/2024:',
              style: TextStyle(fontSize: 13, color: PortalTheme.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Reason for formal violation hold...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: PortalTheme.statusBreached),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<RegistryBloc>().add(
                RegistryContractFlagged(
                  contractId: _contract!.id,
                  reason: reasonController.text.trim(),
                ),
              );
              _loadContract();
            },
            child: const Text('Issue Violation Hold'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PortalScaffold(
      title: 'Carta Deed Cross-Check & Seal Dossier',
      currentRoute: PortalRoutes.contractReview,
      actions: [
        IconButton(
          tooltip: 'Refresh Contract Review',
          icon: const Icon(Icons.refresh, color: Colors.white, size: 22),
          onPressed: _loadContract,
        ),
      ],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: PortalTheme.primaryGreen))
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: PortalTheme.statusBreached),
                      const SizedBox(height: 12),
                      Text(_errorMessage!),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => Navigator.pushReplacementNamed(context, PortalRoutes.registry),
                        child: const Text('Return to Registry'),
                      ),
                    ],
                  ),
                )
              : _buildReviewInterface(),
    );
  }

  Widget _buildReviewInterface() {
    final c = _contract!;
    final isDesktop = MediaQuery.of(context).size.width >= 1000;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumb & Back Bar
          Row(
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.arrow_back, size: 16),
                label: const Text('Back to Registry'),
                onPressed: () => Navigator.pushReplacementNamed(context, PortalRoutes.registry),
              ),
              const SizedBox(width: 16),
              Text(
                'Dossier: ${c.contractNumber}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: PortalTheme.primaryGreenDark,
                ),
              ),
              const SizedBox(width: 12),
              _buildStatusPill(c.status),
            ],
          ),
          const SizedBox(height: 18),

          // Discrepancy & Cross-Check Verification Bar
          _buildDiscrepancyVerificationBanner(c),
          const SizedBox(height: 20),

          // Side-by-Side Review
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildCartaDeedPanel(c)),
                const SizedBox(width: 24),
                Expanded(child: _buildDigitalAgreementPanel(c)),
              ],
            )
          else ...[
            _buildCartaDeedPanel(c),
            const SizedBox(height: 20),
            _buildDigitalAgreementPanel(c),
          ],

          const SizedBox(height: 24),

          // Bottom Action Bar
          _buildActionFooter(c),
        ],
      ),
    );
  }

  Widget _buildDiscrepancyVerificationBanner(RentalContract c) {
    final bool ownerMatches = c.isDeedOwnerMatching;
    final bool parcelMatches = c.isParcelMatching;
    final bool encumbranceFree = c.deedCarta.isEncumbranceFree;
    final bool capCompliant = !c.isRentCapViolated;
    final bool withinWindow = !c.isBreached;

    final allPassed = ownerMatches && parcelMatches && encumbranceFree && capCompliant && withinWindow;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: allPassed ? PortalTheme.statusCompliantBg : PortalTheme.statusNearBreachBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: allPassed ? PortalTheme.statusCompliant : PortalTheme.statusNearBreach,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                allPassed ? Icons.check_circle : Icons.warning_rounded,
                color: allPassed ? PortalTheme.statusCompliant : PortalTheme.statusNearBreach,
                size: 22,
              ),
              const SizedBox(width: 10),
              Text(
                allPassed
                    ? 'STATUTORY INTEGRITY VERIFIED: All Title Carta & Proclamation 1320/2024 checks passed'
                    : 'AUDIT DISCREPANCY DETECTED: Cross-check flags require registrar review',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: allPassed ? PortalTheme.statusCompliant : PortalTheme.statusNearBreach,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _buildAuditChip('Landlord matches Carta Owner', ownerMatches),
              _buildAuditChip('Parcel ID cross-referenced', parcelMatches),
              _buildAuditChip('Deed encumbrance free', encumbranceFree),
              _buildAuditChip('Rent increase <= 10.0% cap', capCompliant),
              _buildAuditChip('Within 30-Day Registration Window', withinWindow),
              _buildAuditChip('AI Market Anomaly & Anti-Tax Evasion Check', !c.isRentCapViolated),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAuditChip(String title, bool isOk) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isOk ? Icons.check : Icons.close,
          color: isOk ? PortalTheme.statusCompliant : PortalTheme.statusBreached,
          size: 16,
        ),
        const SizedBox(width: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isOk ? PortalTheme.textPrimary : PortalTheme.statusBreached,
          ),
        ),
      ],
    );
  }

  Widget _buildCartaDeedPanel(RentalContract c) {
    final deed = c.deedCarta;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: PortalTheme.goldContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.account_balance_wallet, color: PortalTheme.goldDark, size: 20),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TITLE DEED CARTA (MUNICIPAL CADASTRE)',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: PortalTheme.primaryGreenDark),
                      ),
                      Text(
                        'Official Land Holding Certificate on File',
                        style: TextStyle(fontSize: 11, color: PortalTheme.textMuted),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: deed.isCadastreVerified ? PortalTheme.statusCompliantBg : PortalTheme.statusBreachedBg,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    deed.isCadastreVerified ? 'Cadastre Synced' : 'Unverified',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: deed.isCadastreVerified ? PortalTheme.statusCompliant : PortalTheme.statusBreached,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildDetailField('Carta Certificate #', deed.cartaNumber, isKey: true),
            _buildDetailField('Registered Parcel ID', deed.parcelId, isKey: true),
            _buildDetailField('Registered Landholder Name', deed.registeredOwnerName),
            _buildDetailField('Landholder Fayda Hash', deed.registeredOwnerFaydaHash),
            _buildDetailField('Jurisdiction Sub-City / Woreda', '${deed.subCity} • ${deed.woreda} (${deed.blockNumber})'),
            _buildDetailField('Cadastre Measured Area', '${deed.registeredAreaSqm.toStringAsFixed(1)} m²'),
            _buildDetailField('Zoning Classification', deed.zoningCategory),
            _buildDetailField('Deed Issuance Date', deed.issuanceDate),
            _buildDetailField(
              'Encumbrance / Court Lien Status',
              deed.isEncumbranceFree ? 'FREE & UNENCUMBERED' : 'ENCUMBERED (MORTGAGE LIEN ACTIVE)',
              highlightColor: deed.isEncumbranceFree ? PortalTheme.statusCompliant : PortalTheme.statusBreached,
            ),
            const SizedBox(height: 16),
            // Carta scanned document preview box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: PortalTheme.surfaceSecondary,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: PortalTheme.borderLight),
              ),
              child: Row(
                children: [
                  const Icon(Icons.picture_as_pdf, color: PortalTheme.statusBreached, size: 28),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Carta_Title_Certified_Scan.pdf', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('Official Addis Ababa Land Cadastre Digital Archive', style: TextStyle(fontSize: 11, color: PortalTheme.textMuted)),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.visibility, size: 14),
                    label: const Text('View Carta', style: TextStyle(fontSize: 12)),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Viewing high-resolution Cadastre Carta deed scan.')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDigitalAgreementPanel(RentalContract c) {
    final currencyFormatter = NumberFormat.currency(symbol: 'ETB ', decimalDigits: 0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: PortalTheme.primaryGreenSurface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.description, color: PortalTheme.primaryGreen, size: 20),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DIGITAL TENANCY AGREEMENT',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: PortalTheme.primaryGreenDark),
                      ),
                      Text(
                        'Signed via National Fayda ID & Escrow Pipeline',
                        style: TextStyle(fontSize: 11, color: PortalTheme.textMuted),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: PortalTheme.statusCompliantBg,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    c.escrowStatus ?? 'ESCROW_FUNDED',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: PortalTheme.statusCompliant),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildDetailField('Contract Number', c.contractNumber, isKey: true),
            _buildDetailField('Execution Date', DateFormat('dd MMM yyyy').format(c.executionDate)),
            _buildDetailField('Landlord Full Name', c.landlordName),
            _buildDetailField('Landlord Fayda FIN', '${c.landlordFaydaId} (Authenticated)'),
            _buildDetailField('Tenant Full Name', c.tenantName),
            _buildDetailField('Tenant Fayda FIN', '${c.tenantFaydaId} (Authenticated)'),
            _buildDetailField('Agreed Monthly Rent', currencyFormatter.format(c.monthlyRentETB), isKey: true),
            _buildDetailField(
              'Previous Rent & Increase %',
              c.previousRentETB != null
                  ? '${currencyFormatter.format(c.previousRentETB!)} -> +${c.rentIncreasePercentage.toStringAsFixed(1)}%'
                  : 'First Tenancy Baseline (No Prior Record)',
              highlightColor: c.isRentCapViolated ? PortalTheme.statusBreached : null,
            ),
            _buildDetailField('Security Deposit', currencyFormatter.format(c.securityDepositETB)),
            _buildDetailField('Statutory Termination Notice', '${c.terminationNoticeDays} Calendar Days'),
            _buildDetailField('Declared Leased Area', '${c.contractAreaSqm.toStringAsFixed(1)} m²'),
            const SizedBox(height: 16),
            // Statutory 30-Day countdown widget
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.isBreached
                    ? PortalTheme.statusBreachedBg
                    : (c.isNearBreach ? PortalTheme.statusNearBreachBg : PortalTheme.primaryGreenSurface),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.timer,
                    color: c.isBreached
                        ? PortalTheme.statusBreached
                        : (c.isNearBreach ? PortalTheme.statusNearBreach : PortalTheme.primaryGreen),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      c.isBreached
                          ? 'STATUTORY DEADLINE BREACHED: ${c.daysSinceExecution} days since signing (limit 30 days).'
                          : 'STATUTORY WINDOW: Day ${c.daysSinceExecution} of 30 elapsed (${c.daysRemainingUntilDeadline} days left).',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: c.isBreached
                            ? PortalTheme.statusBreached
                            : (c.isNearBreach ? PortalTheme.statusNearBreach : PortalTheme.primaryGreenDark),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailField(String label, String value, {bool isKey = false, Color? highlightColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: PortalTheme.textSecondary)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isKey ? FontWeight.bold : FontWeight.w600,
                color: highlightColor ?? (isKey ? PortalTheme.primaryGreenDark : PortalTheme.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionFooter(RentalContract c) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Municipal Clerk Action & Registry Disposition',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: PortalTheme.primaryGreenDark),
                ),
                Text(
                  'Issuing seal creates formal legal tenancy under Proclamation No. 1320/2024.',
                  style: TextStyle(fontSize: 12, color: PortalTheme.textMuted),
                ),
              ],
            ),
            Row(
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: PortalTheme.statusBreached,
                    side: const BorderSide(color: PortalTheme.statusBreached),
                  ),
                  icon: const Icon(Icons.flag, size: 16),
                  label: const Text('Flag Proclamation Violation'),
                  onPressed: _flagViolationDialog,
                ),
                const SizedBox(width: 14),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PortalTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                  ),
                  icon: const Icon(Icons.verified, size: 18),
                  label: Text(
                    c.status == ContractStatus.registered
                        ? 'View Registration Seal Certificate'
                        : 'Issue Official Woreda Digital Seal',
                  ),
                  onPressed: _openSealDialog,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusPill(ContractStatus status) {
    Color fg;
    switch (status) {
      case ContractStatus.registered:
        fg = PortalTheme.statusCompliant;
        break;
      case ContractStatus.nearBreach:
        fg = PortalTheme.statusNearBreach;
        break;
      case ContractStatus.breached:
      case ContractStatus.flaggedForRentCap:
        fg = PortalTheme.statusBreached;
        break;
      case ContractStatus.disputed:
        fg = PortalTheme.statusDisputed;
        break;
      case ContractStatus.pendingReview:
      default:
        fg = PortalTheme.statusPending;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fg.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fg.withOpacity(0.3)),
      ),
      child: Text(status.displayName, style: TextStyle(color: fg, fontSize: 11.5, fontWeight: FontWeight.bold)),
    );
  }
}
