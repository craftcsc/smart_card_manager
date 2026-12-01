import '../../../../core/config/app_config.dart';
import '../../../../core/error/result.dart';
import '../entities/card_transaction.dart';
import '../repositories/transaction_repository.dart';

final class GetTransactionsUseCase {
  const GetTransactionsUseCase(this._repository);

  final TransactionRepository _repository;

  Future<Result<PaginatedTransactions>> call({
    required int page,
    int limit = AppConfig.defaultTransactionsPageSize,
    TransactionFilter filter = const TransactionFilter(),
    bool forceRefresh = false,
  }) {
    return _repository.getTransactions(
      page: page,
      limit: limit,
      filter: filter,
      forceRefresh: forceRefresh,
    );
  }
}
