import 'package:dio/dio.dart';
import '../../../../core/cache/local_cache_service.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/category_meta.dart';
import '../../domain/entities/authorization_outcome.dart';
import '../../domain/entities/smart_card.dart';
import '../../domain/repositories/card_repository.dart';
import '../datasources/card_remote_datasource.dart';
import '../models/card_dto.dart';

final class CardRepositoryImpl implements CardRepository {
  const CardRepositoryImpl({
    required CardRemoteDataSource remoteDataSource,
    required LocalCacheService cacheService,
  })  : _remoteDataSource = remoteDataSource,
        _cacheService = cacheService;

  static const _cardsCacheKey = 'cards_list';

  final CardRemoteDataSource _remoteDataSource;
  final LocalCacheService _cacheService;

  @override
  Future<Result<({List<SmartCard> cards, bool fromCache})>> getCards({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final freshCache = _cacheService.read(_cardsCacheKey);
      if (freshCache != null) {
        final rawList = (freshCache.payload['cards'] as List<dynamic>)
            .cast<Map<String, dynamic>>();
        return Success((
          cards: rawList.map(parseSmartCard).toList(),
          fromCache: true,
        ));
      }
    }

    try {
      final rawCards = await _remoteDataSource.fetchCardsRaw();
      await _cacheService.write(
        key: _cardsCacheKey,
        data: {'cards': rawCards.map(serializeCardForCache).toList()},
        ttl: AppConfig.cardsCacheTtl,
      );
      return Success((
        cards: rawCards.map(parseSmartCard).toList(),
        fromCache: false,
      ));
    } on DioException catch (e) {
      final stale = _cacheService.read(_cardsCacheKey, allowStale: true);
      if (stale != null) {
        final rawList = (stale.payload['cards'] as List<dynamic>)
            .cast<Map<String, dynamic>>();
        return Success((
          cards: rawList.map(parseSmartCard).toList(),
          fromCache: true,
        ));
      }
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (_) {
      return const FailureResult(UnexpectedFailure());
    }
  }

  Future<void> _invalidateDependentCaches() async {
    await _cacheService.invalidatePrefix('cards_');
    await _cacheService.invalidatePrefix('transactions_');
    await _cacheService.invalidatePrefix('analytics_');
  }

  @override
  Future<Result<SmartCard>> toggleFreeze({
    required String cardId,
    required bool isFrozen,
  }) async {
    try {
      final raw = await _remoteDataSource.toggleFreeze(
        cardId: cardId,
        isFrozen: isFrozen,
      );
      await _cacheService.invalidatePrefix('cards_');
      return Success(parseSmartCard(raw));
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (_) {
      return const FailureResult(UnexpectedFailure());
    }
  }

  @override
  Future<Result<SmartCard>> updateControls({
    required String cardId,
    bool? contactlessEnabled,
    bool? onlinePaymentsEnabled,
    bool? internationalEnabled,
    double? monthlyLimit,
  }) async {
    try {
      final raw = await _remoteDataSource.updateControls(
        cardId: cardId,
        contactlessEnabled: contactlessEnabled,
        onlinePaymentsEnabled: onlinePaymentsEnabled,
        internationalEnabled: internationalEnabled,
        monthlyLimit: monthlyLimit,
      );
      await _invalidateDependentCaches();
      return Success(parseSmartCard(raw));
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (_) {
      return const FailureResult(UnexpectedFailure());
    }
  }

  @override
  Future<Result<SmartCard>> updateCategoryLimits({
    required String cardId,
    double? monthlyLimit,
    required List<CategoryLimit> categoryLimits,
  }) async {
    try {
      final raw = await _remoteDataSource.updateCategoryLimits(
        cardId: cardId,
        monthlyLimit: monthlyLimit,
        categoryLimits: categoryLimits,
      );
      await _invalidateDependentCaches();
      return Success(parseSmartCard(raw));
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (_) {
      return const FailureResult(UnexpectedFailure());
    }
  }

  @override
  Future<Result<SmartCard>> generateDynamicCvv({
    required String cardId,
    int ttlSeconds = 120,
  }) async {
    try {
      final raw = await _remoteDataSource.generateDynamicCvv(
        cardId: cardId,
        ttlSeconds: ttlSeconds,
      );
      return Success(parseSmartCard(raw));
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (_) {
      return const FailureResult(UnexpectedFailure());
    }
  }

  @override
  Future<Result<AuthorizationOutcome>> simulatePurchase({
    required String cardId,
    required String merchant,
    required SpendingCategory category,
    required double amount,
    required bool isOnline,
    String? dynamicCvv,
  }) async {
    try {
      final raw = await _remoteDataSource.simulatePurchase(
        cardId: cardId,
        merchant: merchant,
        category: category,
        amount: amount,
        isOnline: isOnline,
        dynamicCvv: dynamicCvv,
      );
      await _invalidateDependentCaches();
      final txJson = raw['transaction'] as Map<String, dynamic>?;
      return Success(
        AuthorizationOutcome(
          approved: raw['approved'] as bool,
          reasonCode: raw['reasonCode'] as String,
          message: raw['message'] as String,
          updatedCard: parseSmartCard(raw['card'] as Map<String, dynamic>),
          authorizationCode: txJson?['authorizationCode'] as String?,
        ),
      );
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (_) {
      return const FailureResult(UnexpectedFailure());
    }
  }
}
