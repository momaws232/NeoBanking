import 'package:equatable/equatable.dart';

/// Transaction types
enum TransactionType { debit, credit, transfer }

/// Transaction status
enum TransactionStatus { pending, completed, failed, cancelled }

/// Spending category
enum SpendingCategory {
  food,
  transport,
  utilities,
  shopping,
  entertainment,
  health,
  education,
  salary,
  transfer,
  other,
}

/// Extension to get display info for categories
extension SpendingCategoryExtension on SpendingCategory {
  String get displayName {
    switch (this) {
      case SpendingCategory.food:
        return 'Food & Dining';
      case SpendingCategory.transport:
        return 'Transport';
      case SpendingCategory.utilities:
        return 'Utilities';
      case SpendingCategory.shopping:
        return 'Shopping';
      case SpendingCategory.entertainment:
        return 'Entertainment';
      case SpendingCategory.health:
        return 'Health';
      case SpendingCategory.education:
        return 'Education';
      case SpendingCategory.salary:
        return 'Salary';
      case SpendingCategory.transfer:
        return 'Transfer';
      case SpendingCategory.other:
        return 'Other';
    }
  }

  String get icon {
    switch (this) {
      case SpendingCategory.food:
        return '🍔';
      case SpendingCategory.transport:
        return '🚗';
      case SpendingCategory.utilities:
        return '💡';
      case SpendingCategory.shopping:
        return '🛍️';
      case SpendingCategory.entertainment:
        return '🎬';
      case SpendingCategory.health:
        return '🏥';
      case SpendingCategory.education:
        return '📚';
      case SpendingCategory.salary:
        return '💰';
      case SpendingCategory.transfer:
        return '↔️';
      case SpendingCategory.other:
        return '📌';
    }
  }

  int get colorValue {
    switch (this) {
      case SpendingCategory.food:
        return 0xFFFF6B6B;
      case SpendingCategory.transport:
        return 0xFF4ECDC4;
      case SpendingCategory.utilities:
        return 0xFFFFE66D;
      case SpendingCategory.shopping:
        return 0xFFFF9F43;
      case SpendingCategory.entertainment:
        return 0xFFAE3EC9;
      case SpendingCategory.health:
        return 0xFF20C997;
      case SpendingCategory.education:
        return 0xFF339AF0;
      case SpendingCategory.salary:
        return 0xFF00D09C;
      case SpendingCategory.transfer:
        return 0xFF667EEA;
      case SpendingCategory.other:
        return 0xFF868E96;
    }
  }
}

/// Transaction model representing a financial transaction
class TransactionModel extends Equatable {
  final String transactionId;
  final TransactionType type;
  final SpendingCategory category;
  final double amount;
  final String currency;
  final String? merchantName;
  final String? merchantLogo;
  final String? description;
  final String? cardId;
  final DateTime timestamp;
  final TransactionStatus status;

  const TransactionModel({
    required this.transactionId,
    required this.type,
    required this.category,
    required this.amount,
    this.currency = 'EGP',
    this.merchantName,
    this.merchantLogo,
    this.description,
    this.cardId,
    required this.timestamp,
    this.status = TransactionStatus.completed,
  });

  /// Creates TransactionModel from Supabase row
  factory TransactionModel.fromSupabase(Map<String, dynamic> data) {
    return TransactionModel(
      transactionId: data['id'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => TransactionType.debit,
      ),
      category: SpendingCategory.values.firstWhere(
        (e) => e.name == data['category'],
        orElse: () => SpendingCategory.other,
      ),
      amount: (data['amount'] as num).toDouble(),
      currency: data['currency'] as String? ?? 'EGP',
      merchantName: data['merchant_name'] as String?,
      merchantLogo: data['merchant_logo'] as String?,
      description: data['description'] as String?,
      cardId: data['card_id'] as String?,
      timestamp: data['created_at'] != null 
          ? DateTime.parse(data['created_at'] as String)
          : DateTime.now(),
      status: TransactionStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => TransactionStatus.completed,
      ),
    );
  }

  /// Converts TransactionModel to Supabase-compatible map
  Map<String, dynamic> toSupabase() {
    return {
      'id': transactionId,
      'type': type.name,
      'category': category.name,
      'amount': amount,
      'currency': currency,
      'merchant_name': merchantName,
      'merchant_logo': merchantLogo,
      'description': description,
      'card_id': cardId,
      'status': status.name,
    };
  }

  /// Whether this is an incoming transaction (credit)
  bool get isCredit => type == TransactionType.credit;

  /// Display amount with sign
  String get displayAmount {
    final sign = isCredit ? '+' : '-';
    return '$sign ${amount.toStringAsFixed(2)} $currency';
  }

  @override
  List<Object?> get props => [
        transactionId,
        type,
        category,
        amount,
        currency,
        merchantName,
        merchantLogo,
        description,
        cardId,
        timestamp,
        status,
      ];
}
