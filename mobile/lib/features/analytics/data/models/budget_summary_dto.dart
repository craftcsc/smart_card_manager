import '../../../../core/utils/category_meta.dart';
import '../../domain/entities/budget_summary.dart';

BudgetSummary parseBudgetSummary(
  Map<String, dynamic> json, {
  required bool fromCache,
}) {
  final rawCategories = (json['categories'] as List<dynamic>? ?? const [])
      .cast<Map<String, dynamic>>();

  return BudgetSummary(
    period: json['period'] as String,
    currency: json['currency'] as String? ?? 'GTQ',
    totalSpent: (json['totalSpent'] as num).toDouble(),
    totalBudget: (json['totalBudget'] as num).toDouble(),
    remainingBudget: (json['remainingBudget'] as num).toDouble(),
    utilizationPercent: (json['utilizationPercent'] as num).toDouble(),
    approvedTransactionsCount:
        (json['approvedTransactionsCount'] as num).toInt(),
    declinedTransactionsCount:
        (json['declinedTransactionsCount'] as num).toInt(),
    fromCache: fromCache,
    categories: rawCategories
        .map(
          (item) => CategoryBudgetItem(
            category: SpendingCategory.fromApi(item['category'] as String),
            spent: (item['spent'] as num).toDouble(),
            limit: (item['limit'] as num).toDouble(),
            remaining: (item['remaining'] as num).toDouble(),
            utilizationPercent: (item['utilizationPercent'] as num).toDouble(),
            transactionCount: (item['transactionCount'] as num).toInt(),
            alertLevel: BudgetAlertLevel.fromApi(item['alertLevel'] as String),
          ),
        )
        .toList(),
  );
}
