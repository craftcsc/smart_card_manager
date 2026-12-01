import 'package:dio/dio.dart';
import '../../../../core/cache/local_cache_service.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/card_transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_remote_datasource.dart';
import '../models/transaction_dto.dart';

final class TransactionRepositoryImpl implements TransactionRepository {
  const TransactionRepositoryImpl({
    required TransactionRemoteDataSource remoteDataSource,
    required LocalCacheService cacheService,
  })  : _remoteDataSource = remoteDataSource,
        _cacheService = cacheService;

  final TransactionRemoteDataSource _remoteDataSource;
  final LocalCacheService _cacheService;

  @override
  Future<Result<PaginatedTransactions>> getTransactions({
    required int page,
    required int limit,
    required TransactionFilter filter,
    bool forceRefresh = false,
  }) async {
    final cacheKey = filter.toCacheKey(page, limit);

    if (!forceRefresh) {
      final cached = _cacheService.read(cacheKey);
      if (cached != null) {
        return Success(
          parsePaginatedTransactions(cached.payload, fromCache: true),
        );
      }
    }

    try {
      final raw = await _remoteDataSource.fetchTransactionsRaw(
        page: page,
        limit: limit,
        filter: filter,
      );
      await _cacheService.write(
        key: cacheKey,
        data: raw,
        ttl: AppConfig.transactionsCacheTtl,
      );
      return Success(parsePaginatedTransactions(raw, fromCache: false));
    } on DioException catch (e) {
      final stale = _cacheService.read(cacheKey, allowStale: true);
      if (stale != null) {
        return Success(
          parsePaginatedTransactions(stale.payload, fromCache: true),
        );
      }
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (_) {
      return const FailureResult(UnexpectedFailure());
    }
  }
}
