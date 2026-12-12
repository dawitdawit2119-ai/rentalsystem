import 'package:equatable/equatable.dart';

class DashboardMetrics extends Equatable {
  final int totalRegisteredLeases;
  final int pendingRegistration;
  final int nearBreachApproachingDeadline;
  final int statutoryBreachedLeases;
  final int disputedOrEncumberedLeases;
  final int rentCapViolationsFlagged;
  final double complianceRatePercentage;
  final double totalMonthlyEscrowVolumeETB;
  final String subCity;
  final String woreda;

  const DashboardMetrics({
    required this.totalRegisteredLeases,
    required this.pendingRegistration,
    required this.nearBreachApproachingDeadline,
    required this.statutoryBreachedLeases,
    required this.disputedOrEncumberedLeases,
    required this.rentCapViolationsFlagged,
    required this.complianceRatePercentage,
    required this.totalMonthlyEscrowVolumeETB,
    required this.subCity,
    required this.woreda,
  });

  factory DashboardMetrics.fromJson(Map<String, dynamic> json) {
    return DashboardMetrics(
      totalRegisteredLeases: json['totalRegisteredLeases'] as int? ?? 1420,
      pendingRegistration: json['pendingRegistration'] as int? ?? 38,
      nearBreachApproachingDeadline: json['nearBreachApproachingDeadline'] as int? ?? 12,
      statutoryBreachedLeases: json['statutoryBreachedLeases'] as int? ?? 5,
      disputedOrEncumberedLeases: json['disputedOrEncumberedLeases'] as int? ?? 3,
      rentCapViolationsFlagged: json['rentCapViolationsFlagged'] as int? ?? 8,
      complianceRatePercentage: (json['complianceRatePercentage'] as num?)?.toDouble() ?? 96.4,
      totalMonthlyEscrowVolumeETB: (json['totalMonthlyEscrowVolumeETB'] as num?)?.toDouble() ?? 35480000.0,
      subCity: json['subCity'] as String? ?? 'Bole',
      woreda: json['woreda'] as String? ?? 'Woreda 03',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalRegisteredLeases': totalRegisteredLeases,
      'pendingRegistration': pendingRegistration,
      'nearBreachApproachingDeadline': nearBreachApproachingDeadline,
      'statutoryBreachedLeases': statutoryBreachedLeases,
      'disputedOrEncumberedLeases': disputedOrEncumberedLeases,
      'rentCapViolationsFlagged': rentCapViolationsFlagged,
      'complianceRatePercentage': complianceRatePercentage,
      'totalMonthlyEscrowVolumeETB': totalMonthlyEscrowVolumeETB,
      'subCity': subCity,
      'woreda': woreda,
    };
  }

  @override
  List<Object?> get props => [
    totalRegisteredLeases,
    pendingRegistration,
    nearBreachApproachingDeadline,
    statutoryBreachedLeases,
    disputedOrEncumberedLeases,
    rentCapViolationsFlagged,
    complianceRatePercentage,
    totalMonthlyEscrowVolumeETB,
    subCity,
    woreda,
  ];
}

class ComplianceAuditRecord extends Equatable {
  final String id;
  final String contractNumber;
  final String propertyAddress;
  final String landlordName;
  final String tenantName;
  final double currentRentETB;
  final double? previousRentETB;
  final double increasePercentage;
  final int daysElapsed;
  final String statutoryStatus;
  final bool isCapViolated;
  final String legalRemedyAction;

  const ComplianceAuditRecord({
    required this.id,
    required this.contractNumber,
    required this.propertyAddress,
    required this.landlordName,
    required this.tenantName,
    required this.currentRentETB,
    this.previousRentETB,
    required this.increasePercentage,
    required this.daysElapsed,
    required this.statutoryStatus,
    required this.isCapViolated,
    required this.legalRemedyAction,
  });

  @override
  List<Object?> get props => [
    id,
    contractNumber,
    propertyAddress,
    landlordName,
    tenantName,
    currentRentETB,
    previousRentETB,
    increasePercentage,
    daysElapsed,
    statutoryStatus,
    isCapViolated,
    legalRemedyAction,
  ];
}
