import 'package:flutter/material.dart';
import '../../../../core/constants/proclamation_constants.dart';
import '../../../../core/theme/app_colors.dart';

class FaydaIdCardPreview extends StatelessWidget {
  final String fin;
  final String role;

  const FaydaIdCardPreview({
    super.key,
    required this.fin,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    final formattedFin = fin.isEmpty
        ? '••••  ••••  ••••'
        : ProclamationConstants.formatFinDisplay(fin);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F3E2B),
            Color(0xFF0A261A),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.35),
            offset: const Offset(0, 10),
            blurRadius: 20,
          ),
        ],
        border: Border.all(
          color: AppColors.gold.withOpacity(0.4),
          width: 1.2,
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // National Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.gold.withOpacity(0.15),
                      border: Border.all(color: AppColors.gold, width: 1.2),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.verified_user_rounded,
                        color: AppColors.gold,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FEDERAL DEMOCRATIC REPUBLIC OF ETHIOPIA',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        'የኢትዮጵያ ፌዴራላዊ ዲሞክራሲያዊ ሪፐብሊክ',
                        style: TextStyle(
                          color: AppColors.goldLight.withOpacity(0.9),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Text(
                        'NATIONAL ID PROGRAM • ፋይዳ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.goldLight, width: 0.8),
                ),
                child: Text(
                  role.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.goldLight,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Microchip & Hologram Graphic
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 44,
                height: 34,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE2B855), Color(0xFFC79227)],
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 32,
                    height: 22,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black26, width: 1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const Row(
                children: [
                  Icon(Icons.wifi_tethering, color: Colors.white38, size: 22),
                  SizedBox(width: 6),
                  Icon(Icons.nfc, color: Colors.white54, size: 24),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Fayda Identification Number Label & Value
          const Text(
            'FAYDA IDENTIFICATION NUMBER (FIN) / የፋይዳ ቁጥር',
            style: TextStyle(
              color: Colors.white60,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            formattedFin,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: 3.5,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: 14),

          // Statutory Compliance Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'eKYC Compliant • Proclamation No. 1320/2024',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
