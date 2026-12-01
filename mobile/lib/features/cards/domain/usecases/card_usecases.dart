import '../../../../core/error/app_failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/category_meta.dart';
import '../entities/authorization_outcome.dart';
import '../entities/smart_card.dart';
import '../repositories/card_repository.dart';

final class GetCardsUseCase {
  const GetCardsUseCase(this._repository);
  final CardRepository _repository;

  Future<Result<({List<SmartCard> cards, bool fromCache})>> call({
    bool forceRefresh = false,
  }) =>
      _repository.getCards(forceRefresh: forceRefresh);
}

final class ToggleCardFreezeUseCase {
  const ToggleCardFreezeUseCase(this._repository);
  final CardRepository _repository;

  Future<Result<SmartCard>> call({
    required String cardId,
    required bool isFrozen,
  }) =>
      _repository.toggleFreeze(cardId: cardId, isFrozen: isFrozen);
}

final class UpdateCardControlsUseCase {
  const UpdateCardControlsUseCase(this._repository);
  final CardRepository _repository;

  Future<Result<SmartCard>> call({
    required String cardId,
    bool? contactlessEnabled,
    bool? onlinePaymentsEnabled,
    bool? internationalEnabled,
    double? monthlyLimit,
  }) =>
      _repository.updateControls(
        cardId: cardId,
        contactlessEnabled: contactlessEnabled,
        onlinePaymentsEnabled: onlinePaymentsEnabled,
        internationalEnabled: internationalEnabled,
        monthlyLimit: monthlyLimit,
      );
}

final class UpdateCategoryLimitsUseCase {
  const UpdateCategoryLimitsUseCase(this._repository);
  final CardRepository _repository;

  Future<Result<SmartCard>> call({
    required String cardId,
    double? monthlyLimit,
    required List<CategoryLimit> categoryLimits,
  }) async {
    if (monthlyLimit != null && monthlyLimit <= 0) {
      return const FailureResult(
        ValidationFailure(message: 'El límite mensual debe ser mayor a 0.'),
      );
    }
    for (final limit in categoryLimits) {
      if (limit.monthlyLimit < 0) {
        return const FailureResult(
          ValidationFailure(
            message: 'Los límites por categoría no pueden ser negativos.',
          ),
        );
      }
    }
    return _repository.updateCategoryLimits(
      cardId: cardId,
      monthlyLimit: monthlyLimit,
      categoryLimits: categoryLimits,
    );
  }
}

final class GenerateDynamicCvvUseCase {
  const GenerateDynamicCvvUseCase(this._repository);
  final CardRepository _repository;

  Future<Result<SmartCard>> call({
    required String cardId,
    int ttlSeconds = 120,
  }) =>
      _repository.generateDynamicCvv(cardId: cardId, ttlSeconds: ttlSeconds);
}

final class SimulatePurchaseUseCase {
  const SimulatePurchaseUseCase(this._repository);
  final CardRepository _repository;

  Future<Result<AuthorizationOutcome>> call({
    required String cardId,
    required String merchant,
    required SpendingCategory category,
    required double amount,
    required bool isOnline,
    String? dynamicCvv,
  }) async {
    if (merchant.trim().length < 2) {
      return const FailureResult(
        ValidationFailure(message: 'Ingresa el nombre del comercio.'),
      );
    }
    if (amount <= 0) {
      return const FailureResult(
        ValidationFailure(message: 'El monto debe ser mayor a 0.'),
      );
    }
    return _repository.simulatePurchase(
      cardId: cardId,
      merchant: merchant.trim(),
      category: category,
      amount: amount,
      isOnline: isOnline,
      dynamicCvv: dynamicCvv,
    );
  }
}
