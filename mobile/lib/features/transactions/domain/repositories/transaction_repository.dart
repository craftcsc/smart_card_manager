import '../../../../core/error/result.dart';
import '../entities/card_transaction.dart';

abstract interface class TransactionRepository {
  Future<Result<PaginatedTransactions>> getTransactions({
    required int page,
    required int limit,
    required TransactionFilter filter,
    bool forceRefresh = false,
  });
}
