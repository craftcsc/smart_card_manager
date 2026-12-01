import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_card_manager/core/error/app_failure.dart';
import 'package:smart_card_manager/core/utils/category_meta.dart';
import 'package:smart_card_manager/features/cards/domain/entities/smart_card.dart';
import 'package:smart_card_manager/features/cards/domain/repositories/card_repository.dart';
import 'package:smart_card_manager/features/cards/domain/usecases/card_usecases.dart';

class _MockCardRepository extends Mock implements CardRepository {}

void main() {
  late _MockCardRepository repository;

  setUp(() {
    repository = _MockCardRepository();
  });

  group('Cards domain & usecases', () {
    test('DynamicCvv calculates remaining TTL seconds accurately', () {
      final now = DateTime.utc(2026, 12, 1, 12, 0, 0);
      final cvv = DynamicCvv(
        code: '742',
        generatedAt: now,
        expiresAt: now.add(const Duration(seconds: 120)),
        ttlSeconds: 120,
      );

      expect(cvv.remainingSeconds(now.add(const Duration(seconds: 30))), 90);
      expect(cvv.isExpired(now.add(const Duration(seconds: 30))), isFalse);
      expect(cvv.isExpired(now.add(const Duration(seconds: 121))), isTrue);
    });

    test('UpdateCategoryLimitsUseCase blocks negative category limits',
        () async {
      final useCase = UpdateCategoryLimitsUseCase(repository);
      final result = await useCase(
        cardId: 'card_1',
        categoryLimits: const [
          CategoryLimit(
            category: SpendingCategory.food,
            monthlyLimit: -100,
            enabled: true,
          ),
        ],
      );

      expect(result.isFailure, isTrue);
      result.when(
        success: (_) => fail('Expected validation failure'),
        failure: (f) => expect(f, isA<ValidationFailure>()),
      );
      verifyZeroInteractions(repository);
    });

    test('SimulatePurchaseUseCase validates non-positive amount', () async {
      final useCase = SimulatePurchaseUseCase(repository);
      final result = await useCase(
        cardId: 'card_1',
        merchant: 'Tienda BAM',
        category: SpendingCategory.shopping,
        amount: 0,
        isOnline: true,
      );

      expect(result.isFailure, isTrue);
      verifyZeroInteractions(repository);
    });
  });
}
