import 'package:equatable/equatable.dart';

enum UserRole {
  landlord('LANDLORD', 'Landlord / አከራይ'),
  tenant('TENANT', 'Tenant / ተከራይ'),
  woredaOfficial('WOREDA_OFFICIAL', 'Woreda Official / የወረዳ ኃላፊ'),
  platformAdmin('PLATFORM_ADMIN', 'System Admin / አስተዳዳሪ');

  final String value;
  final String label;

  const UserRole(this.value, this.label);

  static UserRole fromString(String? role) {
    if (role == null) return UserRole.tenant;
    switch (role.toUpperCase()) {
      case 'LANDLORD':
        return UserRole.landlord;
      case 'WOREDA_OFFICIAL':
        return UserRole.woredaOfficial;
      case 'PLATFORM_ADMIN':
        return UserRole.platformAdmin;
      case 'TENANT':
      default:
        return UserRole.tenant;
    }
  }
}

class UserModel extends Equatable {
  final String id;
  final String finHash;
  final String fullNameEn;
  final String? fullNameAm;
  final String phone;
  final String? email;
  final UserRole role;
  final bool isVerified;
  final String? bankName;
  final String? bankAccountNumber;
  final String? telebirrWalletPhone;
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.finHash,
    required this.fullNameEn,
    this.fullNameAm,
    required this.phone,
    this.email,
    required this.role,
    this.isVerified = true,
    this.bankName,
    this.bankAccountNumber,
    this.telebirrWalletPhone,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      finHash: json['finHash'] as String? ?? '',
      fullNameEn: json['fullNameEn'] as String? ?? 'Valued Citizen',
      fullNameAm: json['fullNameAm'] as String?,
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String?,
      role: UserRole.fromString(json['role'] as String? ?? 'TENANT'),
      isVerified: json['isVerified'] as bool? ?? true,
      bankName: json['bankName'] as String?,
      bankAccountNumber: json['bankAccountNumber'] as String?,
      telebirrWalletPhone: json['telebirrWalletPhone'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'finHash': finHash,
      'fullNameEn': fullNameEn,
      'fullNameAm': fullNameAm,
      'phone': phone,
      'email': email,
      'role': role.value,
      'isVerified': isVerified,
      'bankName': bankName,
      'bankAccountNumber': bankAccountNumber,
      'telebirrWalletPhone': telebirrWalletPhone,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? finHash,
    String? fullNameEn,
    String? fullNameAm,
    String? phone,
    String? email,
    UserRole? role,
    bool? isVerified,
    String? bankName,
    String? bankAccountNumber,
    String? telebirrWalletPhone,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      finHash: finHash ?? this.finHash,
      fullNameEn: fullNameEn ?? this.fullNameEn,
      fullNameAm: fullNameAm ?? this.fullNameAm,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      role: role ?? this.role,
      isVerified: isVerified ?? this.isVerified,
      bankName: bankName ?? this.bankName,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      telebirrWalletPhone: telebirrWalletPhone ?? this.telebirrWalletPhone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        finHash,
        fullNameEn,
        fullNameAm,
        phone,
        email,
        role,
        isVerified,
        bankName,
        bankAccountNumber,
        telebirrWalletPhone,
        createdAt,
      ];
}
