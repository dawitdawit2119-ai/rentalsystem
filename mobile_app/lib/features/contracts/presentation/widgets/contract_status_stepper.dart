import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/contract_model.dart';

class ContractStatusStepper extends StatelessWidget {
  final ContractStatus status;

  const ContractStatusStepper({super.key, required this.status});

  static const List<_StepItem> steps = [
    _StepItem(
      title: 'Draft',
      subtitle: 'ረቂቅ',
      status: ContractStatus.draft,
      index: 0,
    ),
    _StepItem(
      title: 'Signatures',
      subtitle: 'ፊርማ',
      status: ContractStatus.awaitingSignatures,
      index: 1,
    ),
    _StepItem(
      title: 'Escrow Held',
      subtitle: 'ኤስክሮው',
      status: ContractStatus.escrowFunded,
      index: 2,
    ),
    _StepItem(
      title: 'Registered',
      subtitle: 'የተመዘገበ',
      status: ContractStatus.signedAndRegistered,
      index: 3,
    ),
  ];

  int get _currentStepIndex {
    switch (status) {
      case ContractStatus.draft:
        return 0;
      case ContractStatus.awaitingSignatures:
        return 1;
      case ContractStatus.escrowFunded:
        return 2;
      case ContractStatus.signedAndRegistered:
      case ContractStatus.active:
        return 3;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _currentStepIndex;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Lifecycle Progression',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _getStatusBg(status),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status.label.split(' / ').first,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _getStatusFg(status),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: List.generate(steps.length * 2 - 1, (index) {
              if (index.isOdd) {
                // Divider line between steps
                final stepIndex = index ~/ 2;
                final isPassed = stepIndex < currentIndex;
                return Expanded(
                  child: Container(
                    height: 2.5,
                    color: isPassed ? AppColors.primary : AppColors.border,
                  ),
                );
              } else {
                // Step circle & label
                final stepIndex = index ~/ 2;
                final isDone = stepIndex < currentIndex;
                final isCurrent = stepIndex == currentIndex;
                final step = steps[stepIndex];

                return Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isDone
                            ? AppColors.primary
                            : (isCurrent ? AppColors.primary : Colors.white),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isCurrent || isDone
                              ? AppColors.primary
                              : AppColors.border,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: isDone
                            ? const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.white,
                              )
                            : (isCurrent
                                ? Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                  )
                                : Text(
                                    '${stepIndex + 1}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textMuted,
                                    ),
                                  )),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      step.title,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            isCurrent ? FontWeight.w700 : FontWeight.w500,
                        color: isCurrent
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      step.subtitle,
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                );
              }
            }),
          ),
        ],
      ),
    );
  }

  Color _getStatusBg(ContractStatus s) {
    switch (s) {
      case ContractStatus.draft:
        return AppColors.surfaceVariant;
      case ContractStatus.awaitingSignatures:
        return AppColors.goldContainer;
      case ContractStatus.escrowFunded:
        return const Color(0xFFDBEAFE);
      case ContractStatus.signedAndRegistered:
      case ContractStatus.active:
        return AppColors.primaryContainer;
      default:
        return AppColors.surfaceVariant;
    }
  }

  Color _getStatusFg(ContractStatus s) {
    switch (s) {
      case ContractStatus.draft:
        return AppColors.textSecondary;
      case ContractStatus.awaitingSignatures:
        return AppColors.goldDark;
      case ContractStatus.escrowFunded:
        return const Color(0xFF1E40AF);
      case ContractStatus.signedAndRegistered:
      case ContractStatus.active:
        return AppColors.primaryDark;
      default:
        return AppColors.textSecondary;
    }
  }
}

class _StepItem {
  final String title;
  final String subtitle;
  final ContractStatus status;
  final int index;

  const _StepItem({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.index,
  });
}
