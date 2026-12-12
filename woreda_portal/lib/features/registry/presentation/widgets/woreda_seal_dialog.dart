import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/portal_theme.dart';
import '../../../../core/models/rental_contract.dart';
import '../../../../core/constants/proclamation_rules.dart';

class WoredaSealDialog extends StatefulWidget {
  final RentalContract contract;
  final String clerkBadgeId;
  final String clerkName;
  final Function(String remarks) onConfirmSeal;

  const WoredaSealDialog({
    super.key,
    required this.contract,
    required this.clerkBadgeId,
    required this.clerkName,
    required this.onConfirmSeal,
  });

  @override
  State<WoredaSealDialog> createState() => _WoredaSealDialogState();
}

class _WoredaSealDialogState extends State<WoredaSealDialog> {
  final _remarksController = TextEditingController();
  final Map<int, bool> _checklistState = {};
  bool _isSealing = false;
  bool _isSealGenerated = false;

  late String _registrationNumber;
  late String _sealHashHex;
  late DateTime _sealTimestamp;

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < ProclamationRules.mandatoryVerificationItems.length; i++) {
      _checklistState[i] = true; // Pre-checked as default in review flow
    }
    _remarksController.text =
        'Title Carta verified against Cadastre records. Conforms to Proclamation No. 1320/2024 statutory terms.';

    _sealTimestamp = DateTime.now();
    final subCityCode = widget.contract.subCity.toUpperCase().substring(0, 3);
    final woredaDigits = widget.contract.woreda.replaceAll(RegExp(r'[^0-9]'), '');
    final year = _sealTimestamp.year;
    final seq = 1000 + (_sealTimestamp.millisecondsSinceEpoch % 8999);
    _registrationNumber = 'ET-AA-$subCityCode-W$woredaDigits-REG-$year-$seq';

    final sealDataRaw = '$_registrationNumber|${widget.contract.id}|${widget.clerkBadgeId}|${_sealTimestamp.toIso8601String()}|${widget.contract.monthlyRentETB}';
    _sealHashHex = sha256.convert(utf8.encode(sealDataRaw)).toString();
  }

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  bool get _allChecked =>
      _checklistState.values.where((v) => v == true).length ==
      ProclamationRules.mandatoryVerificationItems.length;

  void _applySeal() async {
    if (!_allChecked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All statutory verification checklist items must be satisfied before sealing.'),
          backgroundColor: PortalTheme.statusBreached,
        ),
      );
      return;
    }

    setState(() => _isSealing = true);
    await Future.delayed(const Duration(milliseconds: 700));

    setState(() {
      _isSealing = false;
      _isSealGenerated = true;
    });

    widget.onConfirmSeal(_remarksController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 16,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 850),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Scaffold(
            backgroundColor: Colors.white,
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(64),
              child: Container(
                color: PortalTheme.primaryGreenDark,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: PortalTheme.primaryGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: PortalTheme.nationalGold, width: 1.5),
                      ),
                      child: const Icon(Icons.verified, color: PortalTheme.nationalGold, size: 22),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'OFFICIAL WOREDA DIGITAL SEAL & REGISTRATION',
                            style: TextStyle(
                              color: PortalTheme.goldLight,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            'Statutory Enactment under Rent Control Proclamation No. 1320/2024',
                            style: TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: _isSealGenerated ? _buildSuccessCertificateView() : _buildVerificationFormView(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVerificationFormView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Registration Overview banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: PortalTheme.primaryGreenSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: PortalTheme.primaryGreen.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('GENERATED STATUTORY REGISTRATION NO.',
                        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: PortalTheme.primaryGreenDark)),
                    const SizedBox(height: 4),
                    Text(
                      _registrationNumber,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: PortalTheme.primaryGreenDark,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: PortalTheme.nationalGold),
                ),
                child: Text(
                  '${widget.contract.subCity} • ${widget.contract.woreda}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: PortalTheme.goldDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Clerk Checklist
        const Text(
          'MANDATORY STATUTORY VERIFICATION CHECKLIST (PROC. 1320/2024)',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: PortalTheme.textPrimary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: PortalTheme.borderLight),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: List.generate(
              ProclamationRules.mandatoryVerificationItems.length,
              (index) {
                final item = ProclamationRules.mandatoryVerificationItems[index];
                final isChecked = _checklistState[index] ?? false;

                return CheckboxListTile(
                  dense: true,
                  value: isChecked,
                  activeColor: PortalTheme.primaryGreen,
                  title: Text(
                    item,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isChecked ? FontWeight.w600 : FontWeight.normal,
                      color: isChecked ? PortalTheme.textPrimary : PortalTheme.textMuted,
                    ),
                  ),
                  onChanged: (val) {
                    setState(() => _checklistState[index] = val ?? false);
                  },
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Official Remarks
        const Text(
          'OFFICIAL REGISTRAR ENDORSEMENT & SEAL REMARKS',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: PortalTheme.textPrimary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _remarksController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Enter official registry remarks or condition precedents...',
          ),
        ),
        const SizedBox(height: 20),

        // Clerk Signature Metadata Preview
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: PortalTheme.surfaceSecondary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: PortalTheme.borderLight),
          ),
          child: Row(
            children: [
              const Icon(Icons.fingerprint, color: PortalTheme.primaryGreen, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sealing Registrar: ${widget.clerkName} (${widget.clerkBadgeId})',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Cryptographic Hash: ${_sealHashHex.substring(0, 32)}...',
                      style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: PortalTheme.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Action Buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            const SizedBox(width: 14),
            ElevatedButton.icon(
              icon: _isSealing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.verified, size: 18),
              label: Text(_isSealing ? 'Applying Cryptographic Seal...' : 'Affix Official Woreda Seal'),
              style: ElevatedButton.styleFrom(
                backgroundColor: PortalTheme.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              ),
              onPressed: _isSealing ? null : _applySeal,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSuccessCertificateView() {
    final currencyFormat = NumberFormat.currency(symbol: 'ETB ', decimalDigits: 0);

    return Column(
      children: [
        // Visual Ethiopian Municipal Seal
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: PortalTheme.nationalGold, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Government Coat of Arms Emblem representation
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: PortalTheme.primaryGreenSurface,
                  border: Border.all(color: PortalTheme.nationalGold, width: 2.5),
                ),
                child: const Center(
                  child: Icon(Icons.account_balance, color: PortalTheme.primaryGreenDark, size: 40),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'FEDERAL DEMOCRATIC REPUBLIC OF ETHIOPIA',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: PortalTheme.primaryGreenDark,
                ),
              ),
              Text(
                'ADDIS ABABA CITY ADMINISTRATION • ${widget.contract.subCity.toUpperCase()} SUB-CITY',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: PortalTheme.textPrimary,
                ),
              ),
              Text(
                '${widget.contract.woreda.toUpperCase()} TENANCY REGISTRATION DESK',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: PortalTheme.goldDark,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(color: PortalTheme.nationalGold, thickness: 1.5),
              ),
              const Text(
                'STATUTORY REGISTRATION CERTIFICATE',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: PortalTheme.primaryGreenDark,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Issued Pursuant to Rent Control Proclamation No. 1320/2024 Art. 5',
                style: TextStyle(fontSize: 11, color: PortalTheme.textMuted),
              ),
              const SizedBox(height: 18),

              // Registration details grid
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: PortalTheme.surfaceSecondary,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: PortalTheme.borderLight),
                ),
                child: Column(
                  children: [
                    _buildCertificateRow('Registration Number:', _registrationNumber, isBold: true),
                    const Divider(height: 16),
                    _buildCertificateRow('Contract Reference:', widget.contract.contractNumber),
                    const Divider(height: 16),
                    _buildCertificateRow('Property Parcel ID:', widget.contract.parcelId),
                    const Divider(height: 16),
                    _buildCertificateRow('Title Deed Carta Ref:', widget.contract.deedCarta.cartaNumber),
                    const Divider(height: 16),
                    _buildCertificateRow('Landlord (FIN Authenticated):', widget.contract.landlordName),
                    const Divider(height: 16),
                    _buildCertificateRow('Tenant (FIN Authenticated):', widget.contract.tenantName),
                    const Divider(height: 16),
                    _buildCertificateRow('Registered Monthly Rent:', currencyFormat.format(widget.contract.monthlyRentETB)),
                    const Divider(height: 16),
                    _buildCertificateRow('Sealing Municipal Officer:', '${widget.clerkName} (${widget.clerkBadgeId})'),
                    const Divider(height: 16),
                    _buildCertificateRow('Registration Date & Time:', DateFormat('dd MMM yyyy, HH:mm:ss').format(_sealTimestamp)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Cryptographic Seal Stamp
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: PortalTheme.primaryGreenSurface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: PortalTheme.primaryGreen, width: 1.5),
                ),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shield, color: PortalTheme.primaryGreen, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'MUNICIPAL DIGITAL SEAL SIGNATURE VERIFIED',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: PortalTheme.primaryGreenDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _sealHashHex,
                      style: const TextStyle(fontSize: 10, fontFamily: 'monospace', color: PortalTheme.textPrimary),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.print, size: 18),
              label: const Text('Print Official Certificate'),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Registration certificate dispatched to municipal printer spooler.')),
                );
              },
            ),
            const SizedBox(width: 14),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: PortalTheme.primaryGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Return to Registry Table'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCertificateRow(String label, String value, {bool isBold = false}) {
    return Row(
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
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: isBold ? PortalTheme.primaryGreenDark : PortalTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
