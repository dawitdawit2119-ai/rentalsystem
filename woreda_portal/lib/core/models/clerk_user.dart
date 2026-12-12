import 'package:equatable/equatable.dart';

class ClerkUser extends Equatable {
  final String id;
  final String badgeId;
  final String fullName;
  final String email;
  final String subCity;
  final String woreda;
  final String role;
  final String department;
  final String token;
  final DateTime sessionExpiry;
  final bool isSeniorRegistrar;

  const ClerkUser({
    required this.id,
    required this.badgeId,
    required this.fullName,
    required this.email,
    required this.subCity,
    required this.woreda,
    required this.role,
    required this.department,
    required this.token,
    required this.sessionExpiry,
    this.isSeniorRegistrar = false,
  });

  ClerkUser copyWith({
    String? id,
    String? badgeId,
    String? fullName,
    String? email,
    String? subCity,
    String? woreda,
    String? role,
    String? department,
    String? token,
    DateTime? sessionExpiry,
    bool? isSeniorRegistrar,
  }) {
    return ClerkUser(
      id: id ?? this.id,
      badgeId: badgeId ?? this.badgeId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      subCity: subCity ?? this.subCity,
      woreda: woreda ?? this.woreda,
      role: role ?? this.role,
      department: department ?? this.department,
      token: token ?? this.token,
      sessionExpiry: sessionExpiry ?? this.sessionExpiry,
      isSeniorRegistrar: isSeniorRegistrar ?? this.isSeniorRegistrar,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'badgeId': badgeId,
      'fullName': fullName,
      'email': email,
      'subCity': subCity,
      'woreda': woreda,
      'role': role,
      'department': department,
      'token': token,
      'sessionExpiry': sessionExpiry.toIso8601String(),
      'isSeniorRegistrar': isSeniorRegistrar,
    };
  }

  factory ClerkUser.fromJson(Map<String, dynamic> json) {
    return ClerkUser(
      id: json['id'] as String? ?? 'clk-001',
      badgeId: json['badgeId'] as String? ?? 'WRD-BOL-2024-001',
      fullName: json['fullName'] as String? ?? 'Abebe Tadesse',
      email: json['email'] as String? ?? 'abebe.tadesse@woreda.gov.et',
      subCity: json['subCity'] as String? ?? 'Bole',
      woreda: json['woreda'] as String? ?? 'Woreda 03',
      role: json['role'] as String? ?? 'Senior Tenancy Registrar',
      department: json['department'] as String? ?? 'Land Administration & Housing Office',
      token: json['token'] as String? ?? 'jwt-token-woreda',
      sessionExpiry: json['sessionExpiry'] != null 
          ? DateTime.tryParse(json['sessionExpiry'] as String) ?? DateTime.now().add(const Duration(hours: 8))
          : DateTime.now().add(const Duration(hours: 8)),
      isSeniorRegistrar: json['isSeniorRegistrar'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [
    id, badgeId, fullName, email, subCity, woreda, role, department, token, sessionExpiry, isSeniorRegistrar
  ];
}
