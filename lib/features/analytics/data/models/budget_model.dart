import 'package:equatable/equatable.dart';
import '../../../dashboard/data/models/transaction_model.dart';

/// Budget model for tracking spending limits per category
class BudgetModel extends Equatable {
  final String budgetId;
  final SpendingCategory category;
  final double limitAmount;
  final double spentAmount;
  final String period; // daily, weekly, monthly
  final DateTime startDate;
  final DateTime endDate;
  final double alertThreshold; // 0.0 - 1.0
  final bool isActive;

  const BudgetModel({
    required this.budgetId,
    required this.category,
    required this.limitAmount,
    this.spentAmount = 0.0,
    this.period = 'monthly',
    required this.startDate,
    required this.endDate,
    this.alertThreshold = 0.8,
    this.isActive = true,
  });

  /// Percentage of budget spent (0.0 - 1.0)
  double get spentPercentage => 
      limitAmount > 0 ? (spentAmount / limitAmount).clamp(0.0, 1.0) : 0.0;

  /// Remaining amount
  double get remaining => (limitAmount - spentAmount).clamp(0.0, limitAmount);

  /// Whether the budget is over the alert threshold
  bool get isOverThreshold => spentPercentage >= alertThreshold;

  /// Whether the budget is exceeded
  bool get isExceeded => spentAmount >= limitAmount;

  /// Creates BudgetModel from Supabase row
  factory BudgetModel.fromSupabase(Map<String, dynamic> data) {
    return BudgetModel(
      budgetId: data['id'] as String,
      category: SpendingCategory.values.firstWhere(
        (e) => e.name == data['category'],
        orElse: () => SpendingCategory.other,
      ),
      limitAmount: (data['limit_amount'] as num).toDouble(),
      spentAmount: (data['spent_amount'] as num?)?.toDouble() ?? 0.0,
      period: data['period'] as String? ?? 'monthly',
      startDate: data['start_date'] != null
          ? DateTime.parse(data['start_date'] as String)
          : DateTime.now(),
      endDate: data['end_date'] != null
          ? DateTime.parse(data['end_date'] as String)
          : DateTime.now().add(const Duration(days: 30)),
      alertThreshold: (data['alert_threshold'] as num?)?.toDouble() ?? 0.8,
      isActive: data['is_active'] as bool? ?? true,
    );
  }

  /// Converts BudgetModel to Supabase-compatible map
  Map<String, dynamic> toSupabase() {
    return {
      'id': budgetId,
      'category': category.name,
      'limit_amount': limitAmount,
      'spent_amount': spentAmount,
      'period': period,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'alert_threshold': alertThreshold,
      'is_active': isActive,
    };
  }

  BudgetModel copyWith({
    String? budgetId,
    SpendingCategory? category,
    double? limitAmount,
    double? spentAmount,
    String? period,
    DateTime? startDate,
    DateTime? endDate,
    double? alertThreshold,
    bool? isActive,
  }) {
    return BudgetModel(
      budgetId: budgetId ?? this.budgetId,
      category: category ?? this.category,
      limitAmount: limitAmount ?? this.limitAmount,
      spentAmount: spentAmount ?? this.spentAmount,
      period: period ?? this.period,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      alertThreshold: alertThreshold ?? this.alertThreshold,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Add spending to budget
  BudgetModel addSpending(double amount) {
    return copyWith(spentAmount: spentAmount + amount);
  }

  @override
  List<Object?> get props => [
        budgetId,
        category,
        limitAmount,
        spentAmount,
        period,
        startDate,
        endDate,
        alertThreshold,
        isActive,
      ];
}
