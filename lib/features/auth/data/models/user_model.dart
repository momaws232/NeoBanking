import 'package:equatable/equatable.dart';

/// User settings model
class UserSettings extends Equatable {
  final bool showBalance;
  final bool biometricEnabled;
  final bool notificationsEnabled;
  final String language;
  final String currency;

  const UserSettings({
    this.showBalance = true,
    this.biometricEnabled = false,
    this.notificationsEnabled = true,
    this.language = 'en',
    this.currency = 'EGP',
  });

  factory UserSettings.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const UserSettings();
    return UserSettings(
      showBalance: map['showBalance'] as bool? ?? true,
      biometricEnabled: map['biometricEnabled'] as bool? ?? false,
      notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
      language: map['language'] as String? ?? 'en',
      currency: map['currency'] as String? ?? 'EGP',
    );
  }

  Map<String, dynamic> toMap() => {
        'showBalance': showBalance,
        'biometricEnabled': biometricEnabled,
        'notificationsEnabled': notificationsEnabled,
        'language': language,
        'currency': currency,
      };

  @override
  List<Object?> get props => [
        showBalance,
        biometricEnabled,
        notificationsEnabled,
        language,
        currency,
      ];
}

/// User model representing a NeoBank user
class UserModel extends Equatable {
  final String uid;
  final String email;
  final String? nationalId;
  final String? fullName;
  final String? phoneNumber;
  final String? avatarUrl;
  final double balance;
  final bool isAccountVerified;
  final String kycStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final UserSettings settings;

  const UserModel({
    required this.uid,
    required this.email,
    this.nationalId,
    this.fullName,
    this.phoneNumber,
    this.avatarUrl,
    this.balance = 0.0,
    this.isAccountVerified = false,
    this.kycStatus = 'pending',
    required this.createdAt,
    required this.updatedAt,
    this.settings = const UserSettings(),
  });

  /// Create UserModel from Supabase row
  factory UserModel.fromSupabase(Map<String, dynamic> data) {
    return UserModel(
      uid: data['id'] as String,
      email: data['email'] as String,
      nationalId: data['national_id'] as String?,
      fullName: data['full_name'] as String?,
      phoneNumber: data['phone_number'] as String?,
      avatarUrl: data['avatar_url'] as String?,
      balance: (data['balance'] as num?)?.toDouble() ?? 0.0,
      isAccountVerified: data['is_account_verified'] as bool? ?? false,
      kycStatus: data['kyc_status'] as String? ?? 'pending',
      createdAt: data['created_at'] != null
          ? DateTime.parse(data['created_at'] as String)
          : DateTime.now(),
      updatedAt: data['updated_at'] != null
          ? DateTime.parse(data['updated_at'] as String)
          : DateTime.now(),
      settings: UserSettings.fromMap(data['settings'] as Map<String, dynamic>?),
    );
  }

  /// Convert to Supabase-compatible map
  Map<String, dynamic> toSupabase() {
    return {
      'id': uid,
      'email': email,
      'national_id': nationalId,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'avatar_url': avatarUrl,
      'balance': balance,
      'is_account_verified': isAccountVerified,
      'kyc_status': kycStatus,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? nationalId,
    String? fullName,
    String? phoneNumber,
    String? avatarUrl,
    double? balance,
    bool? isAccountVerified,
    String? kycStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserSettings? settings,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      nationalId: nationalId ?? this.nationalId,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      balance: balance ?? this.balance,
      isAccountVerified: isAccountVerified ?? this.isAccountVerified,
      kycStatus: kycStatus ?? this.kycStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      settings: settings ?? this.settings,
    );
  }

  /// Check if user needs to complete KYC
  bool get needsKyc => !isAccountVerified && kycStatus != 'verified';

  @override
  List<Object?> get props => [
        uid,
        email,
        nationalId,
        fullName,
        phoneNumber,
        avatarUrl,
        balance,
        isAccountVerified,
        kycStatus,
        createdAt,
        updatedAt,
        settings,
      ];
}
