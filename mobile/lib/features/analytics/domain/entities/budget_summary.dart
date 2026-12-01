import 'package:equatable/equatable.dart';
import '../../../../core/utils/category_meta.dart';

enum BudgetAlertLevel {
  ok,
  warning,
  exceeded;

  static BudgetAlertLevel fromApi(String raw) {
    return BudgetAlertLevel.values.firstWhere(
      (l) => l.name == raw.toLowerCase(),
      orElse: () => BudgetAlertLevel.ok,
    );
  }
}

final class CategoryBudgetItem extends Equatable {
  const CategoryBudgetItem({
    required this.category,
    required this.spent,
    required this.limit,
    required this.remaining,
    required this.utilizationPercent,
    required this.transactionCount,
    required this.alertLevel,
  });

  final SpendingCategory category;
  final double spent;
  final double limit;
  final double remaining;
  final double utilizationPercent;
  final int transactionCount;
  final BudgetAlertLevel alertLevel;

  double get progressFraction => (utilizationPercent / 100).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [
        category,
        spent,
        limit,
        remaining,
        utilizationPercent,
        transactionCount,
        alertLevel,
      ];
}

final class BudgetSummary extends Equatable {
  const BudgetSummary({
    required this.period,
    required this.currency,
    required this.totalSpent,
    required this.totalBudget,
    required this.remainingBudget,
    required this.utilizationPercent,
    required this.approvedTransactionsCount,
    required this.declinedTransactionsCount,
    required this.categories,
    required this.fromCache,
  });

  final String period;
  final String currency;
  final double totalSpent;
  final double totalBudget;
  final double remainingBudget;
  final double utilizationPercent;
  final int approvedTransactionsCount;
  final int declinedTransactionsCount;
  final List<CategoryBudgetItem> categories;
  final bool fromCache;

  BudgetAlertLevel get overallAlertLevel {
    if (utilizationPercent >= 100) return BudgetAlertLevel.exceeded;
    if (utilizationPercent >= 80) return BudgetAlertLevel.warning;
    return BudgetAlertLevel.ok;
  }

  @override
  List<Object?> get props => [
        period,
        currency,
        totalSpent,
        totalBudget,
        remainingBudget,
        utilizationPercent,
        approvedTransactionsCount,
        declinedTransactionsCount,
        categories,
        fromCache,
      ];
}
