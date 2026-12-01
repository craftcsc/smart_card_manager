import 'package:dio/dio.dart';
import '../../../../core/cache/local_cache_service.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/budget_summary.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../datasources/analytics_remote_datasource.dart';
import '../models/budget_summary_dto.dart';

final class AnalyticsRepositoryImpl implements AnalyticsRepository {
  const AnalyticsRepositoryImpl({
    required AnalyticsRemoteDataSource remoteDataSource,
    required LocalCacheService cacheService,
  })  : _remoteDataSource = remoteDataSource,
        _cacheService = cacheService;

  final AnalyticsRemoteDataSource _remoteDataSource;
  final LocalCacheService _cacheService;

  @override
  Future<Result<BudgetSummary>> getBudgetSummary({
    String? cardId,
    bool forceRefresh = false,
  }) async {
    final cacheKey = 'analytics_summary_${cardId ?? 'all'}';

    if (!forceRefresh) {
      final fresh = _cacheService.read(cacheKey);
      if (fresh != null) {
        return Success(parseBudgetSummary(fresh.payload, fromCache: true));
      }
    }

    try {
      final raw = await _remoteDataSource.fetchSummaryRaw(cardId: cardId);
      await _cacheService.write(
        key: cacheKey,
        data: raw,
        ttl: AppConfig.analyticsCacheTtl,
      );
      return Success(parseBudgetSummary(raw, fromCache: false));
    } on DioException catch (e) {
      final stale = _cacheService.read(cacheKey, allowStale: true);
      if (stale != null) {
        return Success(parseBudgetSummary(stale.payload, fromCache: true));
      }
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (_) {
      return const FailureResult(UnexpectedFailure());
    }
  }
}
