import 'package:equatable/equatable.dart';
import '../constants/proclamation_rules.dart';

enum ContractStatus {
  pendingReview,
  registered,
  nearBreach,
  breached,
  disputed,
  flaggedForRentCap,
}

extension ContractStatusExtension on ContractStatus {
  String get displayName {
    switch (this) {
      case ContractStatus.pendingReview:
        return 'Pending Review';
      case ContractStatus.registered:
        return 'Registered & Sealed';
      case ContractStatus.nearBreach:
        return 'Near Statutory Deadline';
      case ContractStatus.breached:
        return 'Statutory Deadline Breached';
      case ContractStatus.disputed:
        return 'Disputed / Encumbered';
      case ContractStatus.flaggedForRentCap:
        return 'Flagged: Rent Cap Violation';
    }
  }

  String get code {
    switch (this) {
      case ContractStatus.pendingReview:
        return 'PENDING';
      case ContractStatus.registered:
        return 'REGISTERED';
      case ContractStatus.nearBreach:
        return 'NEAR_BREACH';
      case ContractStatus.breached:
        return 'BREACHED';
      case ContractStatus.disputed:
        return 'DISPUTED';
      case ContractStatus.flaggedForRentCap:
        return 'CAP_VIOLATION';
    }
  }
}

class TitleDeedCarta extends Equatable {
  final String cartaNumber;
  final String parcelId;
  final String registeredOwnerName;
  final String registeredOwnerFaydaHash;
  final double registeredAreaSqm;
  final String zoningCategory;
  final String issuanceDate;
  final bool isEncumbranceFree;
  final bool isCadastreVerified;
  final String deedDocumentUrl;
  final String blockNumber;
  final String subCity;
  final String woreda;

  const TitleDeedCarta({
    required this.cartaNumber,
    required this.parcelId,
    required this.registeredOwnerName,
    required this.registeredOwnerFaydaHash,
    required this.registeredAreaSqm,
    required this.zoningCategory,
    required this.issuanceDate,
    required this.isEncumbranceFree,
    required this.isCadastreVerified,
    required this.deedDocumentUrl,
    required this.blockNumber,
    required this.subCity,
    required this.woreda,
  });

  factory TitleDeedCarta.fromJson(Map<String, dynamic> json) {
    return TitleDeedCarta(
      cartaNumber: json['cartaNumber'] as String? ?? 'AA-CRT-2018-9941',
      parcelId: json['parcelId'] as String? ?? 'BOL-03-P-184',
      registeredOwnerName: json['registeredOwnerName'] as String? ?? 'Solomon Hailemariam',
      registeredOwnerFaydaHash: json['registeredOwnerFaydaHash'] as String? ?? 'FAYDA-FIN-8832-1192-3301',
      registeredAreaSqm: (json['registeredAreaSqm'] as num?)?.toDouble() ?? 145.5,
      zoningCategory: json['zoningCategory'] as String? ?? 'R-2 Residential Medium Density',
      issuanceDate: json['issuanceDate'] as String? ?? '2018-04-12',
      isEncumbranceFree: json['isEncumbranceFree'] as bool? ?? true,
      isCadastreVerified: json['isCadastreVerified'] as bool? ?? true,
      deedDocumentUrl: json['deedDocumentUrl'] as String? ?? '',
      blockNumber: json['blockNumber'] as String? ?? 'Block 14',
      subCity: json['subCity'] as String? ?? 'Bole',
      woreda: json['woreda'] as String? ?? 'Woreda 03',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cartaNumber': cartaNumber,
      'parcelId': parcelId,
      'registeredOwnerName': registeredOwnerName,
      'registeredOwnerFaydaHash': registeredOwnerFaydaHash,
      'registeredAreaSqm': registeredAreaSqm,
      'zoningCategory': zoningCategory,
      'issuanceDate': issuanceDate,
      'isEncumbranceFree': isEncumbranceFree,
      'isCadastreVerified': isCadastreVerified,
      'deedDocumentUrl': deedDocumentUrl,
      'blockNumber': blockNumber,
      'subCity': subCity,
      'woreda': woreda,
    };
  }

  @override
  List<Object?> get props => [
    cartaNumber, parcelId, registeredOwnerName, registeredOwnerFaydaHash,
    registeredAreaSqm, zoningCategory, issuanceDate, isEncumbranceFree,
    isCadastreVerified, deedDocumentUrl, blockNumber, subCity, woreda
  ];
}

class WoredaDigitalSeal extends Equatable {
  final String registrationNumber;
  final DateTime sealedAt;
  final String clerkBadgeId;
  final String clerkName;
  final String subCity;
  final String woreda;
  final String cryptographicHash;
  final String sealCertificateCode;
  final String officialRemarks;

  const WoredaDigitalSeal({
    required this.registrationNumber,
    required this.sealedAt,
    required this.clerkBadgeId,
    required this.clerkName,
    required this.subCity,
    required this.woreda,
    required this.cryptographicHash,
    required this.sealCertificateCode,
    required this.officialRemarks,
  });

  factory WoredaDigitalSeal.fromJson(Map<String, dynamic> json) {
    return WoredaDigitalSeal(
      registrationNumber: json['registrationNumber'] as String? ?? '',
      sealedAt: json['sealedAt'] != null
          ? DateTime.tryParse(json['sealedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      clerkBadgeId: json['clerkBadgeId'] as String? ?? '',
      clerkName: json['clerkName'] as String? ?? '',
      subCity: json['subCity'] as String? ?? '',
      woreda: json['woreda'] as String? ?? '',
      cryptographicHash: json['cryptographicHash'] as String? ?? '',
      sealCertificateCode: json['sealCertificateCode'] as String? ?? '',
      officialRemarks: json['officialRemarks'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'registrationNumber': registrationNumber,
      'sealedAt': sealedAt.toIso8601String(),
      'clerkBadgeId': clerkBadgeId,
      'clerkName': clerkName,
      'subCity': subCity,
      'woreda': woreda,
      'cryptographicHash': cryptographicHash,
      'sealCertificateCode': sealCertificateCode,
      'officialRemarks': officialRemarks,
    };
  }

  @override
  List<Object?> get props => [
    registrationNumber, sealedAt, clerkBadgeId, clerkName, subCity, woreda,
    cryptographicHash, sealCertificateCode, officialRemarks
  ];
}

class RentalContract extends Equatable {
  final String id;
  final String contractNumber;
  final DateTime executionDate;
  final DateTime startDate;
  final DateTime endDate;
  final double monthlyRentETB;
  final double? previousRentETB;
  final double securityDepositETB;
  final int terminationNoticeDays;

  // Property Details
  final String subCity;
  final String woreda;
  final String kebele;
  final String houseNumber;
  final String propertyType;
  final double contractAreaSqm;
  final String parcelId;

  // Landlord Details
  final String landlordName;
  final String landlordPhone;
  final String landlordFaydaId;
  final bool landlordFaydaVerified;

  // Tenant Details
  final String tenantName;
  final String tenantPhone;
  final String tenantFaydaId;
  final bool tenantFaydaVerified;

  // Deed & Title Verification
  final TitleDeedCarta deedCarta;
  final ContractStatus status;
  final WoredaDigitalSeal? digitalSeal;
  final String? flaggedReason;
  final String? escrowStatus;

  const RentalContract({
    required this.id,
    required this.contractNumber,
    required this.executionDate,
    required this.startDate,
    required this.endDate,
    required this.monthlyRentETB,
    this.previousRentETB,
    required this.securityDepositETB,
    required this.terminationNoticeDays,
    required this.subCity,
    required this.woreda,
    required this.kebele,
    required this.houseNumber,
    required this.propertyType,
    required this.contractAreaSqm,
    required this.parcelId,
    required this.landlordName,
    required this.landlordPhone,
    required this.landlordFaydaId,
    required this.landlordFaydaVerified,
    required this.tenantName,
    required this.tenantPhone,
    required this.tenantFaydaId,
    required this.tenantFaydaVerified,
    required this.deedCarta,
    required this.status,
    this.digitalSeal,
    this.flaggedReason,
    this.escrowStatus = 'ESCROW_FUNDED',
  });

  /// Statutory compliance calculations
  int get daysSinceExecution {
    final now = DateTime.now();
    return now.difference(executionDate).inDays;
  }

  int get daysRemainingUntilDeadline {
    final remaining = ProclamationRules.statutoryDeadlineDays - daysSinceExecution;
    return remaining;
  }

  bool get isNearBreach {
    return status != ContractStatus.registered &&
        daysSinceExecution >= ProclamationRules.nearBreachWarningThresholdDays &&
        daysSinceExecution <= ProclamationRules.statutoryDeadlineDays;
  }

  bool get isBreached {
    return status != ContractStatus.registered &&
        daysSinceExecution > ProclamationRules.statutoryDeadlineDays;
  }

  double get rentIncreasePercentage {
    if (previousRentETB == null || previousRentETB! <= 0) return 0.0;
    return ((monthlyRentETB - previousRentETB!) / previousRentETB!) * 100.0;
  }

  bool get isRentCapViolated {
    if (previousRentETB == null || previousRentETB! <= 0) return false;
    return rentIncreasePercentage > ProclamationRules.maxAllowableRentIncreasePercentage;
  }

  bool get isDeedOwnerMatching {
    return landlordName.trim().toLowerCase() ==
        deedCarta.registeredOwnerName.trim().toLowerCase();
  }

  bool get isParcelMatching {
    return parcelId.trim().toUpperCase() ==
        deedCarta.parcelId.trim().toUpperCase();
  }

  RentalContract copyWith({
    String? id,
    String? contractNumber,
    DateTime? executionDate,
    DateTime? startDate,
    DateTime? endDate,
    double? monthlyRentETB,
    double? previousRentETB,
    double? securityDepositETB,
    int? terminationNoticeDays,
    String? subCity,
    String? woreda,
    String? kebele,
    String? houseNumber,
    String? propertyType,
    double? contractAreaSqm,
    String? parcelId,
    String? landlordName,
    String? landlordPhone,
    String? landlordFaydaId,
    bool? landlordFaydaVerified,
    String? tenantName,
    String? tenantPhone,
    String? tenantFaydaId,
    bool? tenantFaydaVerified,
    TitleDeedCarta? deedCarta,
    ContractStatus? status,
    WoredaDigitalSeal? digitalSeal,
    String? flaggedReason,
    String? escrowStatus,
  }) {
    return RentalContract(
      id: id ?? this.id,
      contractNumber: contractNumber ?? this.contractNumber,
      executionDate: executionDate ?? this.executionDate,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      monthlyRentETB: monthlyRentETB ?? this.monthlyRentETB,
      previousRentETB: previousRentETB ?? this.previousRentETB,
      securityDepositETB: securityDepositETB ?? this.securityDepositETB,
      terminationNoticeDays: terminationNoticeDays ?? this.terminationNoticeDays,
      subCity: subCity ?? this.subCity,
      woreda: woreda ?? this.woreda,
      kebele: kebele ?? this.kebele,
      houseNumber: houseNumber ?? this.houseNumber,
      propertyType: propertyType ?? this.propertyType,
      contractAreaSqm: contractAreaSqm ?? this.contractAreaSqm,
      parcelId: parcelId ?? this.parcelId,
      landlordName: landlordName ?? this.landlordName,
      landlordPhone: landlordPhone ?? this.landlordPhone,
      landlordFaydaId: landlordFaydaId ?? this.landlordFaydaId,
      landlordFaydaVerified: landlordFaydaVerified ?? this.landlordFaydaVerified,
      tenantName: tenantName ?? this.tenantName,
      tenantPhone: tenantPhone ?? this.tenantPhone,
      tenantFaydaId: tenantFaydaId ?? this.tenantFaydaId,
      tenantFaydaVerified: tenantFaydaVerified ?? this.tenantFaydaVerified,
      deedCarta: deedCarta ?? this.deedCarta,
      status: status ?? this.status,
      digitalSeal: digitalSeal ?? this.digitalSeal,
      flaggedReason: flaggedReason ?? this.flaggedReason,
      escrowStatus: escrowStatus ?? this.escrowStatus,
    );
  }

  factory RentalContract.fromJson(Map<String, dynamic> json) {
    ContractStatus parseStatus(String? val) {
      switch (val) {
        case 'REGISTERED':
          return ContractStatus.registered;
        case 'NEAR_BREACH':
          return ContractStatus.nearBreach;
        case 'BREACHED':
          return ContractStatus.breached;
        case 'DISPUTED':
          return ContractStatus.disputed;
        case 'CAP_VIOLATION':
          return ContractStatus.flaggedForRentCap;
        case 'PENDING':
        default:
          return ContractStatus.pendingReview;
      }
    }

    return RentalContract(
      id: json['id'] as String? ?? 'cnt-01',
      contractNumber: json['contractNumber'] as String? ?? 'ET-CON-2024-001',
      executionDate: json['executionDate'] != null
          ? DateTime.tryParse(json['executionDate'] as String) ?? DateTime.now().subtract(const Duration(days: 10))
          : DateTime.now().subtract(const Duration(days: 10)),
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'] as String) ?? DateTime.now()
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'] as String) ?? DateTime.now().add(const Duration(days: 365))
          : DateTime.now().add(const Duration(days: 365)),
      monthlyRentETB: (json['monthlyRentETB'] as num?)?.toDouble() ?? 25000.0,
      previousRentETB: (json['previousRentETB'] as num?)?.toDouble(),
      securityDepositETB: (json['securityDepositETB'] as num?)?.toDouble() ?? 50000.0,
      terminationNoticeDays: json['terminationNoticeDays'] as int? ?? 60,
      subCity: json['subCity'] as String? ?? 'Bole',
      woreda: json['woreda'] as String? ?? 'Woreda 03',
      kebele: json['kebele'] as String? ?? '08',
      houseNumber: json['houseNumber'] as String? ?? '1402/B',
      propertyType: json['propertyType'] as String? ?? 'Residential Apartment (3-Bedroom)',
      contractAreaSqm: (json['contractAreaSqm'] as num?)?.toDouble() ?? 145.5,
      parcelId: json['parcelId'] as String? ?? 'BOL-03-P-184',
      landlordName: json['landlordName'] as String? ?? 'Solomon Hailemariam',
      landlordPhone: json['landlordPhone'] as String? ?? '+251911223344',
      landlordFaydaId: json['landlordFaydaId'] as String? ?? 'FAYDA-9481-2291-0021',
      landlordFaydaVerified: json['landlordFaydaVerified'] as bool? ?? true,
      tenantName: json['tenantName'] as String? ?? 'Bethlehem Assefa',
      tenantPhone: json['tenantPhone'] as String? ?? '+251922334455',
      tenantFaydaId: json['tenantFaydaId'] as String? ?? 'FAYDA-3910-4491-8812',
      tenantFaydaVerified: json['tenantFaydaVerified'] as bool? ?? true,
      deedCarta: json['deedCarta'] != null
          ? TitleDeedCarta.fromJson(json['deedCarta'] as Map<String, dynamic>)
          : const TitleDeedCarta(
              cartaNumber: 'AA-CRT-2018-9941',
              parcelId: 'BOL-03-P-184',
              registeredOwnerName: 'Solomon Hailemariam',
              registeredOwnerFaydaHash: 'FAYDA-9481-2291-0021',
              registeredAreaSqm: 145.5,
              zoningCategory: 'R-2 Residential Medium Density',
              issuanceDate: '2018-04-12',
              isEncumbranceFree: true,
              isCadastreVerified: true,
              deedDocumentUrl: '',
              blockNumber: 'Block 14',
              subCity: 'Bole',
              woreda: 'Woreda 03',
            ),
      status: parseStatus(json['status'] as String?),
      digitalSeal: json['digitalSeal'] != null
          ? WoredaDigitalSeal.fromJson(json['digitalSeal'] as Map<String, dynamic>)
          : null,
      flaggedReason: json['flaggedReason'] as String?,
      escrowStatus: json['escrowStatus'] as String? ?? 'ESCROW_FUNDED',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contractNumber': contractNumber,
      'executionDate': executionDate.toIso8601String(),
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'monthlyRentETB': monthlyRentETB,
      'previousRentETB': previousRentETB,
      'securityDepositETB': securityDepositETB,
      'terminationNoticeDays': terminationNoticeDays,
      'subCity': subCity,
      'woreda': woreda,
      'kebele': kebele,
      'houseNumber': houseNumber,
      'propertyType': propertyType,
      'contractAreaSqm': contractAreaSqm,
      'parcelId': parcelId,
      'landlordName': landlordName,
      'landlordPhone': landlordPhone,
      'landlordFaydaId': landlordFaydaId,
      'landlordFaydaVerified': landlordFaydaVerified,
      'tenantName': tenantName,
      'tenantPhone': tenantPhone,
      'tenantFaydaId': tenantFaydaId,
      'tenantFaydaVerified': tenantFaydaVerified,
      'deedCarta': deedCarta.toJson(),
      'status': status.code,
      'digitalSeal': digitalSeal?.toJson(),
      'flaggedReason': flaggedReason,
      'escrowStatus': escrowStatus,
    };
  }

  @override
  List<Object?> get props => [
    id, contractNumber, executionDate, startDate, endDate, monthlyRentETB,
    previousRentETB, securityDepositETB, terminationNoticeDays, subCity, woreda,
    kebele, houseNumber, propertyType, contractAreaSqm, parcelId, landlordName,
    landlordPhone, landlordFaydaId, landlordFaydaVerified, tenantName,
    tenantPhone, tenantFaydaId, tenantFaydaVerified, deedCarta, status,
    digitalSeal, flaggedReason, escrowStatus
  ];
}
