import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../contracts/bloc/contract_bloc.dart';
import '../../../contracts/bloc/contract_event.dart';
import '../../../contracts/data/contract_model.dart';
import '../../bloc/escrow_bloc.dart';
import '../../bloc/escrow_event.dart';
import '../../bloc/escrow_state.dart';
import '../../data/escrow_model.dart';

class HandoverConfirmationScreen extends StatefulWidget {
  final String contractId;
  final ContractModel contract;

  const HandoverConfirmationScreen({
    super.key,
    required this.contractId,
    required this.contract,
  });

  @override
  State<HandoverConfirmationScreen> createState() =>
      _HandoverConfirmationScreenState();
}

class _HandoverConfirmationScreenState
    extends State<HandoverConfirmationScreen> {
  final TextEditingController _keysCountController =
      TextEditingController(text: '3');
  final TextEditingController _electricMeterController =
      TextEditingController(text: '1842.6');
  final TextEditingController _waterMeterController =
      TextEditingController(text: '345.2');
  final TextEditingController _remarksController = TextEditingController();

  bool _keysExchanged = true;
  bool _inspectionSatisfactory = false;
  bool _mutualDeclaration = false;

  @override
  void dispose() {
    _keysCountController.dispose();
    _electricMeterController.dispose();
    _waterMeterController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _submitHandover() {
    final keysCount = int.tryParse(_keysCountController.text.trim()) ?? 0;
    final elec = _electricMeterController.text.trim();
    final water = _waterMeterController.text.trim();

    if (!_keysExchanged || keysCount <= 0) {
      _showError('Please confirm the number of physical keys exchanged.');
      return;
    }
    if (elec.isEmpty || water.isEmpty) {
      _showError('Please enter both electricity and water initial meter readings.');
      return;
    }
    if (!_inspectionSatisfactory) {
      _showError('You must confirm property fixtures and condition are verified.');
      return;
    }
    if (!_mutualDeclaration) {
      _showError('You must agree to the statutory handover declaration.');
      return;
    }

    final checklist = HandoverChecklistModel(
      keysExchanged: _keysExchanged,
      keysCount: keysCount,
      electricityMeterReading: elec,
      waterMeterReading: water,
      propertyInspectionSatisfactory: _inspectionSatisfactory,
      mutualDeclarationConfirmed: _mutualDeclaration,
      inspectorRemarks: _remarksController.text.trim().isNotEmpty
          ? _remarksController.text.trim()
          : null,
      confirmedAt: DateTime.now(),
    );

    context.read<EscrowBloc>().add(
          SubmitHandoverConfirmationEvent(
            contractId: widget.contractId,
            checklist: checklist,
          ),
        );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = _keysExchanged &&
        _inspectionSatisfactory &&
        _mutualDeclaration &&
        _keysCountController.text.isNotEmpty &&
        _electricMeterController.text.isNotEmpty &&
        _waterMeterController.text.isNotEmpty;

    return BlocListener<EscrowBloc, EscrowState>(
      listener: (context, state) {
        if (state is EscrowHandoverSuccess) {
          context.read<ContractBloc>().add(RefreshContractEvent(widget.contractId));
          showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (_) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.verified, color: AppColors.primary, size: 28),
                  SizedBox(width: 10),
                  Text('Handover Completed'),
                ],
              ),
              content: const Text(
                'Property possession confirmed! The first month rent is released from escrow to the landlord. The lease is now officially active and registered under Proclamation No. 1320/2024.',
                style: TextStyle(fontSize: 13.5, height: 1.4),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.go('/contracts/${widget.contractId}');
                  },
                  child: const Text('View Updated Contract'),
                ),
              ],
            ),
          );
        } else if (state is EscrowError) {
          _showError(state.message);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Physical Handover Inspection'),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Explainer
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.inventory_outlined, color: AppColors.primary, size: 28),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Final Step: Escrow Release Sign-Off',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Complete this checklist in person at the property to release the first month rent and generate your municipal digital handover certificate.',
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

              // Checklist Section 1: Keys
              _buildSectionCard(
                title: '1. Keys & Access Delivery / ቁልፎች ርክክብ',
                icon: Icons.key_rounded,
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Physical Keys Delivered to Tenant',
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Main gate, exterior door, and internal room keys',
                        style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                      value: _keysExchanged,
                      activeColor: AppColors.primary,
                      onChanged: (val) => setState(() => _keysExchanged = val),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _keysCountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Total Number of Keys Delivered',
                        hintText: 'e.g. 4',
                        prefixIcon: Icon(Icons.numbers, size: 20),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Checklist Section 2: Meter Readings
              _buildSectionCard(
                title: '2. Baseline Utility Meter Readings / የቆጣሪ ንባብ',
                icon: Icons.speed_rounded,
                child: Column(
                  children: [
                    const Text(
                      'Record initial readings so tenant is only billed for consumption during tenancy.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _electricMeterController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Electricity Meter Reading (kWh)',
                        hintText: 'e.g. 1842.5',
                        prefixIcon: Icon(Icons.bolt, color: AppColors.gold, size: 20),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _waterMeterController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Water Meter Reading (m³)',
                        hintText: 'e.g. 345.2',
                        prefixIcon: Icon(Icons.water_drop, color: Colors.blue, size: 20),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Checklist Section 3: Physical Walkthrough Inspection
              _buildSectionCard(
                title: '3. Physical Walkthrough / የቤት ሁኔታ ፍተሻ',
                icon: Icons.checklist_rounded,
                child: Column(
                  children: [
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Fixtures, Plumbing, & Structure Verified',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Both parties inspected walls, electrical outlets, plumbing, and windows.',
                        style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                      value: _inspectionSatisfactory,
                      activeColor: AppColors.primary,
                      onChanged: (val) =>
                          setState(() => _inspectionSatisfactory = val ?? false),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _remarksController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Inspection Notes / Existing Defects (Optional)',
                        hintText: 'Note any pre-existing scratches or defects...',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Checklist Section 4: Mutual Legal Declaration
              _buildSectionCard(
                title: '4. Legal Declaration / ህጋዊ ማረጋገጫ',
                icon: Icons.gavel_rounded,
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'I confirm handover and authorize escrow disbursement',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Pursuant to Rent Control Proclamation No. 1320/2024, I confirm possession is transferred and authorize immediate release of first month rent to Landlord.',
                    style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.3),
                  ),
                  value: _mutualDeclaration,
                  activeColor: AppColors.primary,
                  onChanged: (val) =>
                      setState(() => _mutualDeclaration = val ?? false),
                ),
              ),
              const SizedBox(height: 32),

              // Confirmation Action Button
              BlocBuilder<EscrowBloc, EscrowState>(
                builder: (context, state) {
                  final isLoading = state is EscrowLoading;
                  return ElevatedButton(
                    onPressed: canSubmit && !isLoading ? _submitHandover : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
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
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle_outline, size: 20),
                              SizedBox(width: 8),
                              Text('Confirm Handover & Release Escrow'),
                            ],
                          ),
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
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
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          child,
        ],
      ),
    );
  }
}
