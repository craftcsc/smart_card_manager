import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/core_providers.dart';
import '../../../cards/presentation/providers/cards_providers.dart';
import '../../data/datasources/analytics_remote_datasource.dart';
import '../../data/repositories/analytics_repository_impl.dart';
import '../../domain/entities/budget_summary.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../../domain/usecases/get_budget_summary_usecase.dart';

final analyticsRemoteDataSourceProvider =
    Provider<AnalyticsRemoteDataSource>((ref) {
  return AnalyticsRemoteDataSource(ref.watch(dioProvider));
});

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepositoryImpl(
    remoteDataSource: ref.watch(analyticsRemoteDataSourceProvider),
    cacheService: ref.watch(localCacheServiceProvider),
  );
});

final getBudgetSummaryUseCaseProvider = Provider<GetBudgetSummaryUseCase>(
  (ref) => GetBudgetSummaryUseCase(ref.watch(analyticsRepositoryProvider)),
);

final analyticsSelectedCardIdProvider = StateProvider<String?>((ref) => null);

class AnalyticsNotifier extends AsyncNotifier<BudgetSummary> {
  @override
  Future<BudgetSummary> build() async {
    // Reactively reloads whenever card limits or simulated purchases change
    ref.watch(bankingDataVersionProvider);
    final selectedCardId = ref.watch(analyticsSelectedCardIdProvider);
    return _fetch(cardId: selectedCardId);
  }

  Future<BudgetSummary> _fetch({
    String? cardId,
    bool forceRefresh = false,
  }) async {
    final result = await ref.read(getBudgetSummaryUseCaseProvider).call(
          cardId: cardId,
          forceRefresh: forceRefresh,
        );
    return result.when(
      success: (summary) => summary,
      failure: (f) => throw Exception(f.message),
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final selectedCardId = ref.read(analyticsSelectedCardIdProvider);
    state = await AsyncValue.guard(
      () => _fetch(cardId: selectedCardId, forceRefresh: true),
    );
  }
}

final analyticsNotifierProvider =
    AsyncNotifierProvider<AnalyticsNotifier, BudgetSummary>(
  AnalyticsNotifier.new,
);
