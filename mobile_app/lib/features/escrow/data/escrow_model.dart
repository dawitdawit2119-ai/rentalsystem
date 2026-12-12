import 'package:equatable/equatable.dart';

enum PaymentProvider {
  telebirr('TELEBIRR', 'Telebirr / ቴሌብር', 'Fast mobile wallet via Ethio Telecom'),
  chapa('CHAPA', 'Chapa Gateway / ቻፓ', 'CBE Birr, Awash, Bank Cards & International');

  final String value;
  final String label;
  final String description;

  const PaymentProvider(this.value, this.label, this.description);

  static PaymentProvider fromString(String? provider) {
    if (provider?.toUpperCase() == 'CHAPA') return PaymentProvider.chapa;
    return PaymentProvider.telebirr;
  }
}

enum EscrowStatus {
  initiated('INITIATED', 'Initiated / የተጀመረ'),
  held('HELD', 'Locked in Escrow / በኤስክሮው የተያዘ'),
  releasedToLandlord('RELEASED_TO_LANDLORD', 'Disbursed to Landlord / ለአከራይ የተለቀቀ'),
  refundedToTenant('REFUNDED_TO_TENANT', 'Refunded to Tenant / ለተከራይ የተመለሰ'),
  disputed('DISPUTED', 'Under Woreda Dispute / በክርክር ላይ ያለ'),
  failed('FAILED', 'Failed / አልተሳካም');

  final String value;
  final String label;

  const EscrowStatus(this.value, this.label);

  static EscrowStatus fromString(String? status) {
    if (status == null) return EscrowStatus.initiated;
    for (final s in EscrowStatus.values) {
      if (s.value == status) return s;
    }
    return EscrowStatus.initiated;
  }
}

class EscrowTransactionModel extends Equatable {
  final String id;
  final String contractId;
  final String payerId;
  final String payeeId;
  final double amount;
  final double platformFee;
  final double netAmount;
  final String currency;
  final PaymentProvider provider;
  final String providerReference;
  final String? providerPaymentUrl;
  final EscrowStatus status;
  final String? releaseCondition;
  final DateTime? heldAt;
  final DateTime? releasedAt;
  final DateTime createdAt;

  const EscrowTransactionModel({
    required this.id,
    required this.contractId,
    required this.payerId,
    required this.payeeId,
    required this.amount,
    required this.platformFee,
    required this.netAmount,
    this.currency = 'ETB',
    required this.provider,
    required this.providerReference,
    this.providerPaymentUrl,
    required this.status,
    this.releaseCondition,
    this.heldAt,
    this.releasedAt,
    required this.createdAt,
  });

  factory EscrowTransactionModel.fromJson(Map<String, dynamic> json) {
    return EscrowTransactionModel(
      id: json['id'] as String? ?? '',
      contractId: json['contractId'] as String? ?? '',
      payerId: json['payerId'] as String? ?? '',
      payeeId: json['payeeId'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      platformFee: (json['platformFee'] as num?)?.toDouble() ?? 0.0,
      netAmount: (json['netAmount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'ETB',
      provider: PaymentProvider.fromString(json['provider'] as String? ?? 'TELEBIRR'),
      providerReference: json['providerReference'] as String? ?? '',
      providerPaymentUrl: json['providerPaymentUrl'] as String?,
      status: EscrowStatus.fromString(json['status'] as String? ?? 'INITIATED'),
      releaseCondition: json['releaseCondition'] as String?,
      heldAt: json['heldAt'] != null ? DateTime.tryParse(json['heldAt'] as String) : null,
      releasedAt: json['releasedAt'] != null ? DateTime.tryParse(json['releasedAt'] as String) : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contractId': contractId,
      'payerId': payerId,
      'payeeId': payeeId,
      'amount': amount,
      'platformFee': platformFee,
      'netAmount': netAmount,
      'currency': currency,
      'provider': provider.value,
      'providerReference': providerReference,
      'providerPaymentUrl': providerPaymentUrl,
      'status': status.value,
      'releaseCondition': releaseCondition,
      'heldAt': heldAt?.toIso8601String(),
      'releasedAt': releasedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        contractId,
        payerId,
        payeeId,
        amount,
        platformFee,
        netAmount,
        provider,
        providerReference,
        status,
        heldAt,
      ];
}

class HandoverChecklistModel extends Equatable {
  final bool keysExchanged;
  final int keysCount;
  final String electricityMeterReading;
  final String waterMeterReading;
  final bool propertyInspectionSatisfactory;
  final bool mutualDeclarationConfirmed;
  final String? inspectorRemarks;
  final DateTime confirmedAt;

  const HandoverChecklistModel({
    required this.keysExchanged,
    required this.keysCount,
    required this.electricityMeterReading,
    required this.waterMeterReading,
    required this.propertyInspectionSatisfactory,
    required this.mutualDeclarationConfirmed,
    this.inspectorRemarks,
    required this.confirmedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'keysExchanged': keysExchanged,
      'keysCount': keysCount,
      'electricityMeterReading': electricityMeterReading,
      'waterMeterReading': waterMeterReading,
      'propertyInspectionSatisfactory': propertyInspectionSatisfactory,
      'mutualDeclarationConfirmed': mutualDeclarationConfirmed,
      'inspectorRemarks': inspectorRemarks,
      'confirmedAt': confirmedAt.toIso8601String(),
    };
  }

  bool get isComplete =>
      keysExchanged &&
      keysCount > 0 &&
      electricityMeterReading.trim().isNotEmpty &&
      waterMeterReading.trim().isNotEmpty &&
      propertyInspectionSatisfactory &&
      mutualDeclarationConfirmed;

  @override
  List<Object?> get props => [
        keysExchanged,
        keysCount,
        electricityMeterReading,
        waterMeterReading,
        propertyInspectionSatisfactory,
        mutualDeclarationConfirmed,
        inspectorRemarks,
        confirmedAt,
      ];
}
