import '../../../../core/error/result.dart';
import '../entities/budget_summary.dart';

abstract interface class AnalyticsRepository {
  Future<Result<BudgetSummary>> getBudgetSummary({
    String? cardId,
    bool forceRefresh = false,
  });
}
