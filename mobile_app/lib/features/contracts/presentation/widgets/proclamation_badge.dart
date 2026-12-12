import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/contract_model.dart';

class ProclamationBadge extends StatelessWidget {
  final ContractModel contract;

  const ProclamationBadge({super.key, required this.contract});

  @override
  Widget build(BuildContext context) {
    final isRegistered = contract.status == ContractStatus.signedAndRegistered ||
        contract.status == ContractStatus.active;
    final isOverdue = contract.isOverdue;
    final daysLeft = contract.daysLeftToRegister;

    Color bgColor;
    Color borderColor;
    Color textColor;
    IconData icon;
    String title;
    String subtitle;

    if (isRegistered) {
      bgColor = AppColors.primaryContainer;
      borderColor = AppColors.primary.withOpacity(0.3);
      textColor = AppColors.primaryDark;
      icon = Icons.verified_rounded;
      title = 'Woreda Registered & Compliant';
      subtitle = 'Reg #${contract.registrationNumber ?? "W-OFFICIAL-SEAL"} • Proclamation No. 1320/2024';
    } else if (isOverdue) {
      bgColor = const Color(0xFFFEE2E2);
      borderColor = AppColors.error.withOpacity(0.4);
      textColor = AppColors.error;
      icon = Icons.warning_amber_rounded;
      title = 'Statutory 30-Day Deadline Overdue';
      subtitle = 'Late municipal filing penalty may apply under Article 6 of Proclamation 1320/2024';
    } else {
      bgColor = AppColors.goldContainer;
      borderColor = AppColors.gold.withOpacity(0.4);
      textColor = AppColors.goldDark;
      icon = Icons.hourglass_top_rounded;
      title = 'Statutory 30-Day Registration: $daysLeft Days Left';
      subtitle = 'Must be ratified by Woreda Housing Bureau within 30 days of signing';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: textColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: textColor.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
