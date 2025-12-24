import 'package:equatable/equatable.dart';

/// Card model representing a user's payment card
class CardModel extends Equatable {
  final String cardId;
  final String cardType; // visa, mastercard, meeza
  final String cardNumber;
  final String lastFourDigits;
  final String cardholderName;
  final String expiryDate;
  final bool isDefault;
  final bool isActive;
  final String cardColor;
  final DateTime createdAt;

  const CardModel({
    required this.cardId,
    required this.cardType,
    required this.cardNumber,
    required this.lastFourDigits,
    required this.cardholderName,
    required this.expiryDate,
    this.isDefault = false,
    this.isActive = true,
    this.cardColor = '#1E3A5F',
    required this.createdAt,
  });

  /// Creates CardModel from Supabase row
  factory CardModel.fromSupabase(Map<String, dynamic> data) {
    final cardNumber = data['card_number'] as String? ?? '';
    return CardModel(
      cardId: data['id'] as String,
      cardType: data['card_type'] as String? ?? 'visa',
      cardNumber: cardNumber,
      lastFourDigits: cardNumber.length >= 4 
          ? cardNumber.substring(cardNumber.length - 4) 
          : cardNumber,
      cardholderName: data['cardholder_name'] as String? ?? '',
      expiryDate: data['expiry_date'] as String? ?? '',
      isDefault: data['is_default'] as bool? ?? false,
      isActive: data['is_active'] as bool? ?? true,
      cardColor: data['card_color'] as String? ?? '#1E3A5F',
      createdAt: data['created_at'] != null
          ? DateTime.parse(data['created_at'] as String)
          : DateTime.now(),
    );
  }

  /// Converts CardModel to Supabase-compatible map
  Map<String, dynamic> toSupabase() {
    return {
      'id': cardId,
      'card_type': cardType,
      'card_number': cardNumber,
      'cardholder_name': cardholderName,
      'expiry_date': expiryDate,
      'is_default': isDefault,
      'is_active': isActive,
      'card_color': cardColor,
    };
  }

  CardModel copyWith({
    String? cardId,
    String? cardType,
    String? cardNumber,
    String? lastFourDigits,
    String? cardholderName,
    String? expiryDate,
    bool? isDefault,
    bool? isActive,
    String? cardColor,
    DateTime? createdAt,
  }) {
    return CardModel(
      cardId: cardId ?? this.cardId,
      cardType: cardType ?? this.cardType,
      cardNumber: cardNumber ?? this.cardNumber,
      lastFourDigits: lastFourDigits ?? this.lastFourDigits,
      cardholderName: cardholderName ?? this.cardholderName,
      expiryDate: expiryDate ?? this.expiryDate,
      isDefault: isDefault ?? this.isDefault,
      isActive: isActive ?? this.isActive,
      cardColor: cardColor ?? this.cardColor,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Detect card type from number prefix
  static String detectCardType(String cardNumber) {
    final cleaned = cardNumber.replaceAll(' ', '');
    if (cleaned.startsWith('4')) return 'visa';
    if (cleaned.startsWith('5')) return 'mastercard';
    if (cleaned.startsWith('507803') || cleaned.startsWith('507808')) {
      return 'meeza';
    }
    return 'visa'; // default
  }

  @override
  List<Object?> get props => [
        cardId,
        cardType,
        cardNumber,
        lastFourDigits,
        cardholderName,
        expiryDate,
        isDefault,
        isActive,
        cardColor,
        createdAt,
      ];
}
