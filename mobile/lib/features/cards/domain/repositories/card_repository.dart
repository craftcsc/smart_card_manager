import '../../../../core/error/result.dart';
import '../../../../core/utils/category_meta.dart';
import '../entities/authorization_outcome.dart';
import '../entities/smart_card.dart';

abstract interface class CardRepository {
  Future<Result<({List<SmartCard> cards, bool fromCache})>> getCards({
    bool forceRefresh = false,
  });

  Future<Result<SmartCard>> toggleFreeze({
    required String cardId,
    required bool isFrozen,
  });

  Future<Result<SmartCard>> updateControls({
    required String cardId,
    bool? contactlessEnabled,
    bool? onlinePaymentsEnabled,
    bool? internationalEnabled,
    double? monthlyLimit,
  });

  Future<Result<SmartCard>> updateCategoryLimits({
    required String cardId,
    double? monthlyLimit,
    required List<CategoryLimit> categoryLimits,
  });

  Future<Result<SmartCard>> generateDynamicCvv({
    required String cardId,
    int ttlSeconds = 120,
  });

  Future<Result<AuthorizationOutcome>> simulatePurchase({
    required String cardId,
    required String merchant,
    required SpendingCategory category,
    required double amount,
    required bool isOnline,
    String? dynamicCvv,
  });
}
