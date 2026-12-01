import 'package:flutter_test/flutter_test.dart';
import 'package:smart_card_manager/core/utils/category_meta.dart';
import 'package:smart_card_manager/features/analytics/domain/entities/budget_summary.dart';

void main() {
  group('BudgetSummary domain rules', () {
    test('classifies overall alert levels at 80% warning and 100% exceeded',
        () {
      const okSummary = BudgetSummary(
        period: '2026-12',
        currency: 'GTQ',
        totalSpent: 4000,
        totalBudget: 10000,
        remainingBudget: 6000,
        utilizationPercent: 40,
        approvedTransactionsCount: 8,
        declinedTransactionsCount: 1,
        categories: [],
        fromCache: false,
      );
      expect(okSummary.overallAlertLevel, BudgetAlertLevel.ok);

      const warningSummary = BudgetSummary(
        period: '2026-12',
        currency: 'GTQ',
        totalSpent: 8500,
        totalBudget: 10000,
        remainingBudget: 1500,
        utilizationPercent: 85,
        approvedTransactionsCount: 14,
        declinedTransactionsCount: 1,
        categories: [],
        fromCache: false,
      );
      expect(warningSummary.overallAlertLevel, BudgetAlertLevel.warning);

      const exceededSummary = BudgetSummary(
        period: '2026-12',
        currency: 'GTQ',
        totalSpent: 11200,
        totalBudget: 10000,
        remainingBudget: 0,
        utilizationPercent: 112,
        approvedTransactionsCount: 18,
        declinedTransactionsCount: 3,
        categories: [],
        fromCache: false,
      );
      expect(exceededSummary.overallAlertLevel, BudgetAlertLevel.exceeded);
    });

    test('CategoryBudgetItem clamps progressFraction between 0 and 1', () {
      const item = CategoryBudgetItem(
        category: SpendingCategory.food,
        spent: 2600,
        limit: 2000,
        remaining: 0,
        utilizationPercent: 130,
        transactionCount: 12,
        alertLevel: BudgetAlertLevel.exceeded,
      );

      expect(item.progressFraction, 1.0);
    });
  });
}
