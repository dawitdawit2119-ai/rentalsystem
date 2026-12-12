import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../../../core/error/failures.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import 'contract_model.dart';

class ContractRepository {
  final ApiClient apiClient;

  ContractRepository({required this.apiClient});

  // In-memory cache for prototype and local resilience
  final List<ContractModel> _localMockContracts = [
    ContractModel(
      id: 'cnt-001',
      contractNumber: 'ET-RENT-2024-AA-BOLE-0082',
      propertyId: 'prop-101',
      property: const PropertySummaryModel(
        id: 'prop-101',
        title: 'Bole Atlas Executive 2-Bedroom Apartment',
        propertyType: 'Condominium',
        region: 'Addis Ababa',
        subcity: 'Bole',
        woreda: '03',
        houseNumber: 'B-402',
        bedrooms: 2,
        bathrooms: 2,
        areaSqm: 110.0,
      ),
      landlordId: 'usr-landlord-01',
      landlordName: 'Abebe Bikila',
      landlordPhone: '+251 911 223 344',
      tenantId: 'usr-tenant-01',
      tenantName: 'Sara Hailemariam',
      tenantPhone: '+251 922 556 677',
      status: ContractStatus.awaitingSignatures,
      complianceStatus: ComplianceStatus.pendingRegistration,
      rentAmount: 35000.0,
      securityDeposit: 70000.0, // Exactly 2 months (statutory max)
      platformFee: 875.0, // 2.5%
      totalInitialEscrow: 105875.0,
      currency: 'ETB',
      leaseDurationMonths: 12,
      startDate: DateTime.now().add(const Duration(days: 3)),
      endDate: DateTime.now().add(const Duration(days: 368)),
      signedAt: DateTime.now().subtract(const Duration(days: 2)),
      registrationDeadline: DateTime.now().add(const Duration(days: 28)),
      pdfHash: 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      qrCodeData: 'https://woreda.gov.et/verify/ET-RENT-2024-AA-BOLE-0082',
      termsAndConditions:
          '1. Statutory rent freeze compliant with Proclamation No. 1320/2024.\n'
          '2. Security deposit held in escrow strictly limited to 2 months rent.\n'
          '3. 90 days statutory advance eviction notification.\n'
          '4. Tenant is responsible for electricity and water meter payments.',
      signatures: [
        ContractSignatureModel(
          id: 'sig-01',
          signerId: 'usr-landlord-01',
          signerName: 'Abebe Bikila',
          signerRole: 'LANDLORD',
          faydaFinHash: '9842aef912093481239bfde',
          otpTransactionId: 'TX-FAYDA-98124',
          signatureHash: '4a6b29d91f28b',
          signedAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    ContractModel(
      id: 'cnt-002',
      contractNumber: 'ET-RENT-2024-AA-YEKA-0149',
      propertyId: 'prop-102',
      property: const PropertySummaryModel(
        id: 'prop-102',
        title: 'Yeka CMC Modern Villa Residence',
        propertyType: 'Villa',
        region: 'Addis Ababa',
        subcity: 'Yeka',
        woreda: '08',
        houseNumber: 'Y-120',
        bedrooms: 3,
        bathrooms: 3,
        areaSqm: 185.0,
      ),
      landlordId: 'usr-landlord-02',
      landlordName: 'Dawit Mengistu',
      landlordPhone: '+251 911 889 900',
      tenantId: 'usr-tenant-01',
      tenantName: 'Sara Hailemariam',
      tenantPhone: '+251 922 556 677',
      status: ContractStatus.signedAndRegistered,
      complianceStatus: ComplianceStatus.compliant,
      rentAmount: 50000.0,
      securityDeposit: 100000.0,
      platformFee: 1250.0,
      totalInitialEscrow: 151250.0,
      currency: 'ETB',
      leaseDurationMonths: 12,
      startDate: DateTime.now().subtract(const Duration(days: 15)),
      endDate: DateTime.now().add(const Duration(days: 350)),
      signedAt: DateTime.now().subtract(const Duration(days: 16)),
      handoverConfirmedAt: DateTime.now().subtract(const Duration(days: 14)),
      registeredAt: DateTime.now().subtract(const Duration(days: 10)),
      registrationNumber: 'W08-REG-2024-00431',
      registrationDeadline: DateTime.now().add(const Duration(days: 14)),
      pdfHash: '8f434346648f6b96df89dda901c5176b10a6d83961dd3c1ac88b59b2dc327aa4',
      qrCodeData: 'https://woreda.gov.et/verify/ET-RENT-2024-AA-YEKA-0149',
      termsAndConditions:
          '1. Fully compliant lease agreement endorsed by Subcity Housing Bureau.\n'
          '2. Escrow funds released upon key handover inspection.',
      signatures: [
        ContractSignatureModel(
          id: 'sig-02a',
          signerId: 'usr-landlord-02',
          signerName: 'Dawit Mengistu',
          signerRole: 'LANDLORD',
          faydaFinHash: 'a1b2c3d4e5f6',
          otpTransactionId: 'TX-FAYDA-11422',
          signatureHash: '5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8',
          signedAt: DateTime.now().subtract(const Duration(days: 16)),
        ),
        ContractSignatureModel(
          id: 'sig-02b',
          signerId: 'usr-tenant-01',
          signerName: 'Sara Hailemariam',
          signerRole: 'TENANT',
          faydaFinHash: 'f6e5d4c3b2a1',
          otpTransactionId: 'TX-FAYDA-11423',
          signatureHash: '4b227777d4dd1fc61c6f884f48641d02b4d121d3fd328cb08b5531fcacdabf8a',
          signedAt: DateTime.now().subtract(const Duration(days: 15)),
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
  ];

  /// Get list of user's contracts
  Future<List<ContractModel>> getContracts() async {
    try {
      final response = await apiClient.get(ApiEndpoints.contracts);
      final list = (response.data as List<dynamic>?)
              ?.map((item) => ContractModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [];
      if (list.isNotEmpty) return list;
    } catch (_) {
      // Fallback to local mock contracts
    }
    return List<ContractModel>.from(_localMockContracts);
  }

  /// Get single contract details
  Future<ContractModel> getContractById(String id) async {
    try {
      final response = await apiClient.get(ApiEndpoints.contractDetail(id));
      return ContractModel.fromJson(response.data as Map<String, dynamic>);
    } catch (_) {
      final found = _localMockContracts.firstWhere(
        (c) => c.id == id,
        orElse: () => _localMockContracts.first,
      );
      return found;
    }
  }

  /// Sign contract digitally with verified Fayda OTP
  Future<ContractModel> signContractWithFayda({
    required String contractId,
    required String otp,
    required String signerRole,
    required String finHash,
    required String signerName,
  }) async {
    if (otp.length != 6) {
      throw const ValidationFailure('Fayda signing OTP must be 6 digits');
    }

    try {
      final response = await apiClient.post(
        ApiEndpoints.contractSign(contractId),
        data: {
          'otp': otp,
          'signerRole': signerRole,
          'finHash': finHash,
        },
      );
      return ContractModel.fromJson(response.data as Map<String, dynamic>);
    } catch (_) {
      // Update local mock
      final index = _localMockContracts.indexWhere((c) => c.id == contractId);
      if (index == -1) {
        throw const ServerFailure('Contract not found');
      }

      final existing = _localMockContracts[index];
      final newSig = ContractSignatureModel(
        id: 'sig-${DateTime.now().millisecondsSinceEpoch}',
        signerId: 'usr-current',
        signerName: signerName,
        signerRole: signerRole,
        faydaFinHash: finHash.isNotEmpty
            ? finHash
            : sha256.convert(utf8.encode(otp)).toString(),
        otpTransactionId: 'TX-FAYDA-SIGN-${DateTime.now().millisecondsSinceEpoch % 100000}',
        signatureHash: sha256
            .convert(utf8.encode('${existing.contractNumber}:$signerRole:$otp'))
            .toString(),
        signedAt: DateTime.now(),
      );

      final updatedSigs = List<ContractSignatureModel>.from(existing.signatures)..add(newSig);
      final newStatus = signerRole == 'TENANT' && existing.status == ContractStatus.awaitingSignatures
          ? ContractStatus.escrowFunded
          : ContractStatus.awaitingSignatures;

      final updated = ContractModel(
        id: existing.id,
        contractNumber: existing.contractNumber,
        propertyId: existing.propertyId,
        property: existing.property,
        landlordId: existing.landlordId,
        landlordName: existing.landlordName,
        tenantId: existing.tenantId,
        tenantName: existing.tenantName,
        status: newStatus,
        complianceStatus: existing.complianceStatus,
        rentAmount: existing.rentAmount,
        securityDeposit: existing.securityDeposit,
        platformFee: existing.platformFee,
        totalInitialEscrow: existing.totalInitialEscrow,
        currency: existing.currency,
        leaseDurationMonths: existing.leaseDurationMonths,
        startDate: existing.startDate,
        endDate: existing.endDate,
        signedAt: existing.signedAt ?? DateTime.now(),
        registrationDeadline: existing.registrationDeadline ??
            DateTime.now().add(const Duration(days: 30)),
        pdfHash: existing.pdfHash,
        qrCodeData: existing.qrCodeData,
        termsAndConditions: existing.termsAndConditions,
        signatures: updatedSigs,
        createdAt: existing.createdAt,
      );

      _localMockContracts[index] = updated;
      return updated;
    }
  }

  /// Mark escrow funded on a contract
  void updateContractStatus(String contractId, ContractStatus newStatus) {
    final index = _localMockContracts.indexWhere((c) => c.id == contractId);
    if (index != -1) {
      final existing = _localMockContracts[index];
      _localMockContracts[index] = ContractModel(
        id: existing.id,
        contractNumber: existing.contractNumber,
        propertyId: existing.propertyId,
        property: existing.property,
        landlordId: existing.landlordId,
        landlordName: existing.landlordName,
        tenantId: existing.tenantId,
        tenantName: existing.tenantName,
        status: newStatus,
        complianceStatus: newStatus == ContractStatus.signedAndRegistered
            ? ComplianceStatus.compliant
            : existing.complianceStatus,
        rentAmount: existing.rentAmount,
        securityDeposit: existing.securityDeposit,
        platformFee: existing.platformFee,
        totalInitialEscrow: existing.totalInitialEscrow,
        currency: existing.currency,
        leaseDurationMonths: existing.leaseDurationMonths,
        startDate: existing.startDate,
        endDate: existing.endDate,
        signedAt: existing.signedAt,
        handoverConfirmedAt: newStatus == ContractStatus.signedAndRegistered
            ? DateTime.now()
            : existing.handoverConfirmedAt,
        registeredAt: newStatus == ContractStatus.signedAndRegistered
            ? DateTime.now()
            : existing.registeredAt,
        registrationNumber: newStatus == ContractStatus.signedAndRegistered
            ? 'WOREDA-REG-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch % 9999}'
            : existing.registrationNumber,
        registrationDeadline: existing.registrationDeadline,
        pdfHash: existing.pdfHash,
        qrCodeData: existing.qrCodeData,
        termsAndConditions: existing.termsAndConditions,
        signatures: existing.signatures,
        createdAt: existing.createdAt,
      );
    }
  }
}
