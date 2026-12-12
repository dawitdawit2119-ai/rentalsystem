import 'package:equatable/equatable.dart';

enum ContractStatus {
  draft('DRAFT', 'Draft / ረቂቅ', 0),
  awaitingSignatures('AWAITING_SIGNATURES', 'Awaiting Signatures / ፊርማ በመጠባበቅ ላይ', 1),
  escrowFunded('ESCROW_FUNDED', 'Escrow Funded / ሂሳብ የተያዘ', 2),
  signedAndRegistered('SIGNED_AND_REGISTERED', 'Signed & Registered / የተመዘገበና የፀደቀ', 3),
  active('ACTIVE', 'Active / በስራ ላይ', 4),
  terminated('TERMINATED', 'Terminated / የተቋረጠ', 5),
  expired('EXPIRED', 'Expired / ጊዜው ያለፈበት', 6),
  voided('VOID', 'Void / ዋጋ ቢስ', 7);

  final String value;
  final String label;
  final int stepIndex;

  const ContractStatus(this.value, this.label, this.stepIndex);

  static ContractStatus fromString(String? status) {
    if (status == null) return ContractStatus.draft;
    for (final s in ContractStatus.values) {
      if (s.value.toLowerCase() == status.toLowerCase()) return s;
    }
    return ContractStatus.draft;
  }
}

enum ComplianceStatus {
  pendingRegistration('PENDING_REGISTRATION', 'Pending Woreda Registration'),
  compliant('COMPLIANT', 'Compliant with Proclamation 1320/2024'),
  overdue('OVERDUE', 'Overdue 30-Day Window'),
  rejected('REJECTED', 'Rejected by Woreda'),
  exempt('EXEMPT', 'Exempt');

  final String value;
  final String label;

  const ComplianceStatus(this.value, this.label);

  static ComplianceStatus fromString(String? status) {
    if (status == null) return ComplianceStatus.pendingRegistration;
    for (final c in ComplianceStatus.values) {
      if (c.value.toLowerCase() == status.toLowerCase()) return c;
    }
    return ComplianceStatus.pendingRegistration;
  }
}

class ContractSignatureModel extends Equatable {
  final String id;
  final String signerId;
  final String signerName;
  final String signerRole;
  final String faydaFinHash;
  final String otpTransactionId;
  final String signatureHash;
  final DateTime signedAt;

  const ContractSignatureModel({
    required this.id,
    required this.signerId,
    required this.signerName,
    required this.signerRole,
    required this.faydaFinHash,
    required this.otpTransactionId,
    required this.signatureHash,
    required this.signedAt,
  });

  factory ContractSignatureModel.fromJson(Map<String, dynamic> json) {
    return ContractSignatureModel(
      id: json['id'] as String? ?? '',
      signerId: json['signerId'] as String? ?? '',
      signerName: json['signer'] != null
          ? (json['signer']['fullNameEn'] as String? ?? 'Signer')
          : (json['signerName'] as String? ?? 'Signer'),
      signerRole: json['signerRole'] as String? ?? 'TENANT',
      faydaFinHash: json['faydaFinHash'] as String? ?? '',
      otpTransactionId: json['otpTransactionId'] as String? ?? '',
      signatureHash: json['signatureHash'] as String? ?? '',
      signedAt: json['signedAt'] != null
          ? DateTime.tryParse(json['signedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'signerId': signerId,
      'signerName': signerName,
      'signerRole': signerRole,
      'faydaFinHash': faydaFinHash,
      'otpTransactionId': otpTransactionId,
      'signatureHash': signatureHash,
      'signedAt': signedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        signerId,
        signerName,
        signerRole,
        faydaFinHash,
        otpTransactionId,
        signatureHash,
        signedAt,
      ];
}

class PropertySummaryModel extends Equatable {
  final String id;
  final String title;
  final String propertyType;
  final String region;
  final String subcity;
  final String woreda;
  final String houseNumber;
  final int bedrooms;
  final int bathrooms;
  final double? areaSqm;

  const PropertySummaryModel({
    required this.id,
    required this.title,
    required this.propertyType,
    required this.region,
    required this.subcity,
    required this.woreda,
    required this.houseNumber,
    this.bedrooms = 1,
    this.bathrooms = 1,
    this.areaSqm,
  });

  factory PropertySummaryModel.fromJson(Map<String, dynamic> json) {
    return PropertySummaryModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Residential Rental',
      propertyType: json['propertyType'] as String? ?? 'Apartment',
      region: json['region'] as String? ?? 'Addis Ababa',
      subcity: json['subcity'] as String? ?? 'Bole',
      woreda: json['woreda'] as String? ?? '03',
      houseNumber: json['houseNumber'] as String? ?? 'New',
      bedrooms: json['bedrooms'] as int? ?? 1,
      bathrooms: json['bathrooms'] as int? ?? 1,
      areaSqm: (json['areaSqm'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'propertyType': propertyType,
      'region': region,
      'subcity': subcity,
      'woreda': woreda,
      'houseNumber': houseNumber,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'areaSqm': areaSqm,
    };
  }

  String get fullAddress => '$region, Subcity: $subcity, Woreda: $woreda, House #$houseNumber';

  @override
  List<Object?> get props => [
        id,
        title,
        propertyType,
        region,
        subcity,
        woreda,
        houseNumber,
        bedrooms,
        bathrooms,
        areaSqm,
      ];
}

class ContractModel extends Equatable {
  final String id;
  final String contractNumber;
  final String propertyId;
  final PropertySummaryModel? property;
  final String landlordId;
  final String landlordName;
  final String? landlordPhone;
  final String tenantId;
  final String tenantName;
  final String? tenantPhone;
  final ContractStatus status;
  final ComplianceStatus complianceStatus;

  // Financials in ETB
  final double rentAmount;
  final double securityDeposit;
  final double platformFee;
  final double totalInitialEscrow;
  final String currency;

  // Dates
  final int leaseDurationMonths;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? signedAt;
  final DateTime? handoverConfirmedAt;
  final DateTime? registeredAt;
  final String? registrationNumber;
  final DateTime? registrationDeadline;

  // Cryptographic Audit & Docs
  final String? pdfUrl;
  final String? pdfHash;
  final String? qrCodeData;
  final String? termsAndConditions;
  final List<ContractSignatureModel> signatures;
  final DateTime createdAt;

  const ContractModel({
    required this.id,
    required this.contractNumber,
    required this.propertyId,
    this.property,
    required this.landlordId,
    required this.landlordName,
    this.landlordPhone,
    required this.tenantId,
    required this.tenantName,
    this.tenantPhone,
    required this.status,
    required this.complianceStatus,
    required this.rentAmount,
    required this.securityDeposit,
    required this.platformFee,
    required this.totalInitialEscrow,
    this.currency = 'ETB',
    required this.leaseDurationMonths,
    required this.startDate,
    required this.endDate,
    this.signedAt,
    this.handoverConfirmedAt,
    this.registeredAt,
    this.registrationNumber,
    this.registrationDeadline,
    this.pdfUrl,
    this.pdfHash,
    this.qrCodeData,
    this.termsAndConditions,
    this.signatures = const [],
    required this.createdAt,
  });

  factory ContractModel.fromJson(Map<String, dynamic> json) {
    final landlordObj = json['landlord'] as Map<String, dynamic>?;
    final tenantObj = json['tenant'] as Map<String, dynamic>?;
    final propertyObj = json['property'] as Map<String, dynamic>?;
    final sigsList = (json['signatures'] as List<dynamic>?)
            ?.map((s) => ContractSignatureModel.fromJson(s as Map<String, dynamic>))
            .toList() ??
        [];

    final rent = (json['rentAmount'] as num?)?.toDouble() ?? 0.0;
    final deposit = (json['securityDeposit'] as num?)?.toDouble() ?? (rent * 2);
    final fee = (json['platformFee'] as num?)?.toDouble() ?? (rent * 0.025);
    final total = (json['totalInitialEscrow'] as num?)?.toDouble() ?? (rent + deposit + fee);

    final signedDate = json['signedAt'] != null
        ? DateTime.tryParse(json['signedAt'] as String)
        : null;

    final deadline = json['registrationDeadline'] != null
        ? DateTime.tryParse(json['registrationDeadline'] as String)
        : (signedDate != null ? signedDate.add(const Duration(days: 30)) : null);

    return ContractModel(
      id: json['id'] as String? ?? '',
      contractNumber: json['contractNumber'] as String? ?? 'ET-RENT-${DateTime.now().year}-000',
      propertyId: json['propertyId'] as String? ?? '',
      property: propertyObj != null ? PropertySummaryModel.fromJson(propertyObj) : null,
      landlordId: json['landlordId'] as String? ?? '',
      landlordName: landlordObj != null
          ? (landlordObj['fullNameEn'] as String? ?? 'Landlord')
          : (json['landlordName'] as String? ?? 'Landlord'),
      landlordPhone: landlordObj?['phone'] as String? ?? json['landlordPhone'] as String?,
      tenantId: json['tenantId'] as String? ?? '',
      tenantName: tenantObj != null
          ? (tenantObj['fullNameEn'] as String? ?? 'Tenant')
          : (json['tenantName'] as String? ?? 'Tenant'),
      tenantPhone: tenantObj?['phone'] as String? ?? json['tenantPhone'] as String?,
      status: ContractStatus.fromString(json['status'] as String? ?? 'DRAFT'),
      complianceStatus: ComplianceStatus.fromString(json['complianceStatus'] as String? ?? 'PENDING_REGISTRATION'),
      rentAmount: rent,
      securityDeposit: deposit,
      platformFee: fee,
      totalInitialEscrow: total,
      currency: json['currency'] as String? ?? 'ETB',
      leaseDurationMonths: json['leaseDurationMonths'] as int? ?? 12,
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'] as String) ?? DateTime.now()
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'] as String) ?? DateTime.now().add(const Duration(days: 365))
          : DateTime.now().add(const Duration(days: 365)),
      signedAt: signedDate,
      handoverConfirmedAt: json['handoverConfirmedAt'] != null
          ? DateTime.tryParse(json['handoverConfirmedAt'] as String)
          : null,
      registeredAt: json['registeredAt'] != null
          ? DateTime.tryParse(json['registeredAt'] as String)
          : null,
      registrationNumber: json['registrationNumber'] as String?,
      registrationDeadline: deadline,
      pdfUrl: json['pdfUrl'] as String?,
      pdfHash: json['pdfHash'] as String?,
      qrCodeData: json['qrCodeData'] as String?,
      termsAndConditions: json['termsAndConditions'] as String?,
      signatures: sigsList,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contractNumber': contractNumber,
      'propertyId': propertyId,
      'property': property?.toJson(),
      'landlordId': landlordId,
      'landlordName': landlordName,
      'landlordPhone': landlordPhone,
      'tenantId': tenantId,
      'tenantName': tenantName,
      'tenantPhone': tenantPhone,
      'status': status.value,
      'complianceStatus': complianceStatus.value,
      'rentAmount': rentAmount,
      'securityDeposit': securityDeposit,
      'platformFee': platformFee,
      'totalInitialEscrow': totalInitialEscrow,
      'currency': currency,
      'leaseDurationMonths': leaseDurationMonths,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'signedAt': signedAt?.toIso8601String(),
      'handoverConfirmedAt': handoverConfirmedAt?.toIso8601String(),
      'registeredAt': registeredAt?.toIso8601String(),
      'registrationNumber': registrationNumber,
      'registrationDeadline': registrationDeadline?.toIso8601String(),
      'pdfUrl': pdfUrl,
      'pdfHash': pdfHash,
      'qrCodeData': qrCodeData,
      'termsAndConditions': termsAndConditions,
      'signatures': signatures.map((s) => s.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  int get daysLeftToRegister {
    if (registrationDeadline == null) return 30;
    final diff = registrationDeadline!.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }

  bool get isOverdue {
    if (status == ContractStatus.signedAndRegistered || status == ContractStatus.active) {
      return false;
    }
    if (registrationDeadline == null) return false;
    return DateTime.now().isAfter(registrationDeadline!);
  }

  bool hasSigned(String userId) {
    return signatures.any((s) => s.signerId == userId);
  }

  bool get hasBothSigned {
    final hasLandlord = signatures.any((s) => s.signerRole == 'LANDLORD');
    final hasTenant = signatures.any((s) => s.signerRole == 'TENANT');
    return hasLandlord && hasTenant;
  }

  @override
  List<Object?> get props => [
        id,
        contractNumber,
        propertyId,
        property,
        landlordId,
        landlordName,
        tenantId,
        tenantName,
        status,
        complianceStatus,
        rentAmount,
        securityDeposit,
        platformFee,
        totalInitialEscrow,
        startDate,
        endDate,
        signedAt,
        registeredAt,
        registrationNumber,
        registrationDeadline,
        pdfHash,
        signatures,
      ];
}
