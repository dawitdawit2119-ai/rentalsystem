import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/proclamation_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../bloc/auth_bloc.dart';
import '../../bloc/auth_event.dart';
import '../../bloc/auth_state.dart';
import '../widgets/fayda_id_card_preview.dart';

class FaydaFinInputScreen extends StatefulWidget {
  const FaydaFinInputScreen({super.key});

  @override
  State<FaydaFinInputScreen> createState() => _FaydaFinInputScreenState();
}

class _FaydaFinInputScreenState extends State<FaydaFinInputScreen> {
  final TextEditingController _finController = TextEditingController();
  String _selectedRole = 'TENANT';
  String _cleanFin = '';

  @override
  void initState() {
    super.initState();
    _finController.addListener(_onFinChanged);
  }

  void _onFinChanged() {
    final digits = _finController.text.replaceAll(RegExp(r'\D'), '');
    if (digits != _cleanFin) {
      setState(() {
        _cleanFin = digits.length > 12 ? digits.substring(0, 12) : digits;
      });
    }
  }

  @override
  void dispose() {
    _finController.removeListener(_onFinChanged);
    _finController.dispose();
    super.dispose();
  }

  void _submitFin() {
    if (_cleanFin.length != 12) return;
    context.read<AuthBloc>().add(
          AuthFinSubmitted(
            fin: _cleanFin,
            role: _selectedRole,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isComplete = _cleanFin.length == 12;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthFinInitiated) {
          context.push(
            '/auth/otp',
            extra: {
              'transactionId': state.transactionId,
              'maskedPhone': state.maskedPhone,
              'expiresInSeconds': state.expiresInSeconds,
              'rawFin': state.rawFin,
              'role': state.role,
            },
          );
        } else if (state is AuthFailureState) {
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
        appBar: AppBar(
          title: const Text('National Fayda Verification'),
          centerTitle: true,
          elevation: 0,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Ethiopian National Fayda Digital ID Card Preview
                FaydaIdCardPreview(
                  fin: _cleanFin,
                  role: _selectedRole,
                ),
                const SizedBox(height: 24),

                // Role Selector Segment
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _RoleTabButton(
                          label: 'Tenant / ተከራይ',
                          isSelected: _selectedRole == 'TENANT',
                          onTap: () => setState(() => _selectedRole = 'TENANT'),
                        ),
                      ),
                      Expanded(
                        child: _RoleTabButton(
                          label: 'Landlord / አከራይ',
                          isSelected: _selectedRole == 'LANDLORD',
                          onTap: () => setState(() => _selectedRole = 'LANDLORD'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Input Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '12-Digit Fayda FIN Number',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Enter your National Fayda Identification Number to request authentication OTP.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _finController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(12),
                          _FinInputFormatter(),
                        ],
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                        decoration: InputDecoration(
                          hintText: '9842 - 1049 - 2819',
                          prefixIcon: const Icon(
                            Icons.badge_outlined,
                            color: AppColors.primary,
                          ),
                          suffixIcon: _cleanFin.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 20),
                                  onPressed: () {
                                    _finController.clear();
                                    setState(() => _cleanFin = '');
                                  },
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${_cleanFin.length} / 12 digits',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isComplete
                                ? AppColors.primary
                                : AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Proclamation 1320/2024 Legal Note
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.gavel_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textPrimary,
                              height: 1.4,
                            ),
                            children: [
                              const TextSpan(
                                text: 'Proclamation No. 1320/2024 Compliance:\n',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const TextSpan(
                                text:
                                    'All tenancy agreements require eKYC identity validation via the National ID Program (NIDP) to prevent illegal sub-leasing, unauthorized rent hikes, and unrecorded registrations.',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Submit Button
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    final isLoading = state is AuthLoading;
                    return ElevatedButton(
                      onPressed: isComplete && !isLoading ? _submitFin : null,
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
                                Text('Verify Identity with Fayda'),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward_rounded, size: 18),
                              ],
                            ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleTabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  const BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _FinInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();

    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' - ');
      }
      buffer.write(digits[i]);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
