import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/core_providers.dart';
import '../../../../core/utils/category_meta.dart';
import '../../../cards/presentation/providers/cards_providers.dart';
import '../../data/datasources/transaction_remote_datasource.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../domain/entities/card_transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/usecases/get_transactions_usecase.dart';

final transactionRemoteDataSourceProvider =
    Provider<TransactionRemoteDataSource>((ref) {
  return TransactionRemoteDataSource(ref.watch(dioProvider));
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepositoryImpl(
    remoteDataSource: ref.watch(transactionRemoteDataSourceProvider),
    cacheService: ref.watch(localCacheServiceProvider),
  );
});

final getTransactionsUseCaseProvider = Provider<GetTransactionsUseCase>(
  (ref) => GetTransactionsUseCase(ref.watch(transactionRepositoryProvider)),
);

final class TransactionsState extends Equatable {
  const TransactionsState({
    this.items = const [],
    this.filter = const TransactionFilter(),
    this.currentPage = 0,
    this.totalItems = 0,
    this.hasMore = true,
    this.isLoading = false,
    this.isFetchingMore = false,
    this.fromCache = false,
    this.errorMessage,
  });

  final List<CardTransaction> items;
  final TransactionFilter filter;
  final int currentPage;
  final int totalItems;
  final bool hasMore;
  final bool isLoading;
  final bool isFetchingMore;
  final bool fromCache;
  final String? errorMessage;

  TransactionsState copyWith({
    List<CardTransaction>? items,
    TransactionFilter? filter,
    int? currentPage,
    int? totalItems,
    bool? hasMore,
    bool? isLoading,
    bool? isFetchingMore,
    bool? fromCache,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TransactionsState(
      items: items ?? this.items,
      filter: filter ?? this.filter,
      currentPage: currentPage ?? this.currentPage,
      totalItems: totalItems ?? this.totalItems,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isFetchingMore: isFetchingMore ?? this.isFetchingMore,
      fromCache: fromCache ?? this.fromCache,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        items,
        filter,
        currentPage,
        totalItems,
        hasMore,
        isLoading,
        isFetchingMore,
        fromCache,
        errorMessage,
      ];
}

class TransactionsNotifier extends Notifier<TransactionsState> {
  @override
  TransactionsState build() {
    ref.listen<int>(bankingDataVersionProvider, (prev, next) {
      if (prev != null && next > prev) {
        Future<void>.microtask(() => refresh(forceRefresh: true));
      }
    });

    Future<void>.microtask(() => refresh());
    return const TransactionsState(isLoading: true);
  }

  Future<void> refresh({bool forceRefresh = false}) async {
    state = state.copyWith(
      isLoading: true,
      isFetchingMore: false,
      clearError: true,
    );

    final result = await ref.read(getTransactionsUseCaseProvider).call(
          page: 1,
          filter: state.filter,
          forceRefresh: forceRefresh,
        );

    result.when(
      success: (pageData) {
        state = state.copyWith(
          items: pageData.items,
          currentPage: pageData.page,
          totalItems: pageData.totalItems,
          hasMore: pageData.hasMore,
          fromCache: pageData.fromCache,
          isLoading: false,
          clearError: true,
        );
      },
      failure: (f) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: f.message,
        );
      },
    );
  }

  Future<void> loadNextPage() async {
    if (state.isLoading || state.isFetchingMore || !state.hasMore) return;

    state = state.copyWith(isFetchingMore: true, clearError: true);
    final nextPage = state.currentPage + 1;

    final result = await ref.read(getTransactionsUseCaseProvider).call(
          page: nextPage,
          filter: state.filter,
        );

    result.when(
      success: (pageData) {
        final existingIds = state.items.map((e) => e.id).toSet();
        final newItems =
            pageData.items.where((e) => !existingIds.contains(e.id)).toList();

        state = state.copyWith(
          items: [...state.items, ...newItems],
          currentPage: pageData.page,
          totalItems: pageData.totalItems,
          hasMore: pageData.hasMore,
          fromCache: state.fromCache || pageData.fromCache,
          isFetchingMore: false,
        );
      },
      failure: (f) {
        state = state.copyWith(
          isFetchingMore: false,
          errorMessage: f.message,
        );
      },
    );
  }

  Future<void> setCategoryFilter(SpendingCategory? category) async {
    state = state.copyWith(
      filter: category == null
          ? state.filter.copyWith(clearCategory: true)
          : state.filter.copyWith(category: category),
    );
    await refresh();
  }

  Future<void> setStatusFilter(TransactionStatus? status) async {
    state = state.copyWith(
      filter: status == null
          ? state.filter.copyWith(clearStatus: true)
          : state.filter.copyWith(status: status),
    );
    await refresh();
  }

  Future<void> setSearchQuery(String query) async {
    if (query == state.filter.search) return;
    state = state.copyWith(filter: state.filter.copyWith(search: query));
    await refresh();
  }
}

final transactionsNotifierProvider =
    NotifierProvider<TransactionsNotifier, TransactionsState>(
  TransactionsNotifier.new,
);
