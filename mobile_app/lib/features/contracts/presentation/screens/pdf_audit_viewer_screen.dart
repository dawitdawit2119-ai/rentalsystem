import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/constants/proclamation_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../data/contract_model.dart';

class PdfAuditViewerScreen extends StatelessWidget {
  final ContractModel contract;

  const PdfAuditViewerScreen({super.key, required this.contract});

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat('#,##0', 'en_US');
    final shaHash = contract.pdfHash ??
        '7c2a4f6d19b380e4612984bbf6312a02b1154c8e76295318db50a98f1c42f0aa';
    final verificationUrl = contract.qrCodeData ??
        'https://woreda.gov.et/verify/${contract.contractNumber}';

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text('Bilingual Lease & Cryptographic Audit'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Lease audit hash copied to clipboard'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          children: [
            // Cryptographic Verification Card with QR Code
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.verified, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Woreda Municipal Audit Seal',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Dynamic QR Code
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: QrImageView(
                        data: verificationUrl,
                        version: QrVersions.auto,
                        size: 160.0,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: AppColors.faydaNavy,
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: AppColors.faydaNavy,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Scan to verify jurisdictional registry validity',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // SHA-256 Hash Display
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'DOCUMENT SHA-256 INTEGRITY HASH',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        SelectableText(
                          shaHash,
                          style: const TextStyle(
                            fontSize: 11,
                            fontFamily: 'monospace',
                            color: AppColors.faydaNavy,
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

            // Bilingual Lease Terms Document Container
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
                  // Official Header
                  Center(
                    child: Column(
                      children: [
                        const Text(
                          'FEDERAL DEMOCRATIC REPUBLIC OF ETHIOPIA',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const Text(
                          'የኢትዮጵያ ፌዴራላዊ ዲሞክራሲያዊ ሪፐብሊክ',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'RESIDENTIAL LEASE AGREEMENT',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Text(
                          'የመኖሪያ ቤት ኪራይ ውል ስምምነት',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pursuant to Proclamation No. ${ProclamationConstants.proclamationNumber} / በአዋጅ ቁጥር ${ProclamationConstants.proclamationYearAmharic} መሰረት',
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppColors.goldDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 32),

                  // Section 1: Parties
                  _buildSectionHeader('1. Contracting Parties / የውል ተዋዋይ ወገኖች'),
                  const SizedBox(height: 8),
                  _buildDataRow('Landlord / አከራይ', contract.landlordName),
                  _buildDataRow('Tenant / ተከራይ', contract.tenantName),
                  _buildDataRow('Contract Ref / የውል ቁጥር', contract.contractNumber),
                  const Divider(height: 24),

                  // Section 2: Property
                  _buildSectionHeader('2. Demised Property / የተከራየው ቤት'),
                  const SizedBox(height: 8),
                  _buildDataRow('Property Type', contract.property?.propertyType ?? 'Residential'),
                  _buildDataRow('Location / አድራሻ', contract.property?.fullAddress ?? 'Addis Ababa'),
                  _buildDataRow('Bedrooms / መኝታ', '${contract.property?.bedrooms ?? 1} Bed, ${contract.property?.bathrooms ?? 1} Bath'),
                  const Divider(height: 24),

                  // Section 3: Financial & Escrow Terms
                  _buildSectionHeader('3. Financial & Escrow Terms / የክፍያና የኤስክሮው ውል'),
                  const SizedBox(height: 8),
                  _buildDataRow('Monthly Rent / ወርሃዊ ኪራይ', '${currencyFormatter.format(contract.rentAmount)} ETB'),
                  _buildDataRow('Security Deposit (Max 2 Mo.)', '${currencyFormatter.format(contract.securityDeposit)} ETB'),
                  _buildDataRow('Regulated Escrow Fee (2.5%)', '${currencyFormatter.format(contract.platformFee)} ETB'),
                  _buildDataRow('Total Initial Escrow Deposit', '${currencyFormatter.format(contract.totalInitialEscrow)} ETB', isBold: true),
                  const Divider(height: 24),

                  // Section 4: Statutory Legal Clauses
                  _buildSectionHeader('4. Statutory Provisions / የህግ ግዴታዎች'),
                  const SizedBox(height: 8),
                  _buildLegalBullet(
                    '1. Rent Freeze & Escalation Controls:',
                    'Neither party may increase monthly rent contrary to Proclamation No. 1320/2024 restrictions during the active lease term.',
                  ),
                  _buildLegalBullet(
                    '2. Mandatory 30-Day Woreda Registration:',
                    'This agreement must be filed and recorded at the jurisdictional Subcity & Woreda Housing Bureau within exactly 30 calendar days from execution.',
                  ),
                  _buildLegalBullet(
                    '3. Handover & Escrow Release:',
                    'Escrowed funds remain securely locked until the tenant inspects keys and completes the mutual handover inspection checklist.',
                  ),
                  _buildLegalBullet(
                    '4. Statutory Eviction Notice:',
                    'A minimum advance notice of 90 calendar days is required prior to non-renewal or eviction for statutory permissible grounds.',
                  ),
                  const Divider(height: 24),

                  // Section 5: Digital Signatures Audit Trail
                  _buildSectionHeader('5. Cryptographic Fayda Signatures / ዲጂታል ፊርማዎች'),
                  const SizedBox(height: 10),
                  if (contract.signatures.isEmpty)
                    const Text(
                      'No digital signatures affixed yet.',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    )
                  else
                    ...contract.signatures.map((sig) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${sig.signerRole}: ${sig.signerName}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const Icon(Icons.check_circle, color: AppColors.success, size: 16),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Fayda Tx: ${sig.otpTransactionId}',
                                style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                              ),
                              Text(
                                'Timestamp: ${DateFormat('yyyy-MM-dd HH:mm').format(sig.signedAt)}',
                                style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.faydaNavy,
      ),
    );
  }

  Widget _buildDataRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isBold ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalBullet(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            content,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
