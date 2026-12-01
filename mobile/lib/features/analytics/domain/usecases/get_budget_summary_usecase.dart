import '../../../../core/error/result.dart';
import '../entities/budget_summary.dart';
import '../repositories/analytics_repository.dart';

final class GetBudgetSummaryUseCase {
  const GetBudgetSummaryUseCase(this._repository);

  final AnalyticsRepository _repository;

  Future<Result<BudgetSummary>> call({
    String? cardId,
    bool forceRefresh = false,
  }) {
    return _repository.getBudgetSummary(
      cardId: cardId,
      forceRefresh: forceRefresh,
    );
  }
}
