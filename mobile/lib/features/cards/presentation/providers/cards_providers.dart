import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/core_providers.dart';
import '../../../../core/utils/category_meta.dart';
import '../../data/datasources/card_remote_datasource.dart';
import '../../data/repositories/card_repository_impl.dart';
import '../../domain/entities/authorization_outcome.dart';
import '../../domain/entities/smart_card.dart';
import '../../domain/repositories/card_repository.dart';
import '../../domain/usecases/card_usecases.dart';

/// Incremented after card limits/purchase mutations so Transactions & Analytics
/// stay reactively synchronized without tight feature-to-feature imports.
final bankingDataVersionProvider = StateProvider<int>((ref) => 0);

final cardRemoteDataSourceProvider = Provider<CardRemoteDataSource>((ref) {
  return CardRemoteDataSource(ref.watch(dioProvider));
});

final cardRepositoryProvider = Provider<CardRepository>((ref) {
  return CardRepositoryImpl(
    remoteDataSource: ref.watch(cardRemoteDataSourceProvider),
    cacheService: ref.watch(localCacheServiceProvider),
  );
});

final getCardsUseCaseProvider = Provider<GetCardsUseCase>(
  (ref) => GetCardsUseCase(ref.watch(cardRepositoryProvider)),
);
final toggleCardFreezeUseCaseProvider = Provider<ToggleCardFreezeUseCase>(
  (ref) => ToggleCardFreezeUseCase(ref.watch(cardRepositoryProvider)),
);
final updateCardControlsUseCaseProvider = Provider<UpdateCardControlsUseCase>(
  (ref) => UpdateCardControlsUseCase(ref.watch(cardRepositoryProvider)),
);
final updateCategoryLimitsUseCaseProvider =
    Provider<UpdateCategoryLimitsUseCase>(
  (ref) => UpdateCategoryLimitsUseCase(ref.watch(cardRepositoryProvider)),
);
final generateDynamicCvvUseCaseProvider = Provider<GenerateDynamicCvvUseCase>(
  (ref) => GenerateDynamicCvvUseCase(ref.watch(cardRepositoryProvider)),
);
final simulatePurchaseUseCaseProvider = Provider<SimulatePurchaseUseCase>(
  (ref) => SimulatePurchaseUseCase(ref.watch(cardRepositoryProvider)),
);

final class CardsState extends Equatable {
  const CardsState({
    this.cards = const [],
    this.selectedIndex = 0,
    this.isLoading = false,
    this.isActionInProgress = false,
    this.fromCache = false,
    this.errorMessage,
    this.revealedCardIds = const {},
  });

  final List<SmartCard> cards;
  final int selectedIndex;
  final bool isLoading;
  final bool isActionInProgress;
  final bool fromCache;
  final String? errorMessage;
  final Set<String> revealedCardIds;

  SmartCard? get selectedCard {
    if (cards.isEmpty) return null;
    final safeIdx = selectedIndex.clamp(0, cards.length - 1);
    return cards[safeIdx];
  }

  CardsState copyWith({
    List<SmartCard>? cards,
    int? selectedIndex,
    bool? isLoading,
    bool? isActionInProgress,
    bool? fromCache,
    String? errorMessage,
    bool clearError = false,
    Set<String>? revealedCardIds,
  }) {
    return CardsState(
      cards: cards ?? this.cards,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      isLoading: isLoading ?? this.isLoading,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      fromCache: fromCache ?? this.fromCache,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      revealedCardIds: revealedCardIds ?? this.revealedCardIds,
    );
  }

  @override
  List<Object?> get props => [
        cards,
        selectedIndex,
        isLoading,
        isActionInProgress,
        fromCache,
        errorMessage,
        revealedCardIds,
      ];
}

class CardsNotifier extends Notifier<CardsState> {
  final Map<String, Timer> _panAutoMaskTimers = {};

  @override
  CardsState build() {
    ref.onDispose(() {
      for (final timer in _panAutoMaskTimers.values) {
        timer.cancel();
      }
      _panAutoMaskTimers.clear();
    });
    Future<void>.microtask(() => loadCards());
    return const CardsState(isLoading: true);
  }

  Future<void> loadCards({bool forceRefresh = false}) async {
    state = state.copyWith(isLoading: state.cards.isEmpty, clearError: true);
    final result =
        await ref.read(getCardsUseCaseProvider).call(forceRefresh: forceRefresh);
    result.when(
      success: (payload) {
        final safeIdx = payload.cards.isEmpty
            ? 0
            : state.selectedIndex.clamp(0, payload.cards.length - 1);
        state = state.copyWith(
          cards: payload.cards,
          selectedIndex: safeIdx,
          isLoading: false,
          fromCache: payload.fromCache,
          clearError: true,
        );
      },
      failure: (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
    );
  }

  void selectCard(int index) {
    if (index >= 0 && index < state.cards.length) {
      state = state.copyWith(selectedIndex: index);
    }
  }

  void setPanReveal(
    String cardId,
    bool revealed, {
    Duration autoHideAfter = const Duration(seconds: 15),
  }) {
    _panAutoMaskTimers.remove(cardId)?.cancel();
    final updated = Set<String>.from(state.revealedCardIds);
    if (revealed) {
      updated.add(cardId);
      _panAutoMaskTimers[cardId] = Timer(autoHideAfter, () {
        _panAutoMaskTimers.remove(cardId);
        final next = Set<String>.from(state.revealedCardIds)..remove(cardId);
        state = state.copyWith(revealedCardIds: next);
      });
    } else {
      updated.remove(cardId);
    }
    state = state.copyWith(revealedCardIds: updated);
  }

  void _replaceCard(SmartCard updated) {
    final nextList = [
      for (final card in state.cards)
        if (card.id == updated.id) updated else card,
    ];
    state = state.copyWith(
      cards: nextList,
      isActionInProgress: false,
      fromCache: false,
      clearError: true,
    );
  }

  Future<String?> toggleFreeze(String cardId, bool isFrozen) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);
    final result = await ref
        .read(toggleCardFreezeUseCaseProvider)
        .call(cardId: cardId, isFrozen: isFrozen);
    return result.when(
      success: (card) {
        _replaceCard(card);
        return null;
      },
      failure: (f) {
        state = state.copyWith(isActionInProgress: false);
        return f.message;
      },
    );
  }

  Future<String?> updateControls({
    required String cardId,
    bool? contactlessEnabled,
    bool? onlinePaymentsEnabled,
    bool? internationalEnabled,
    double? monthlyLimit,
  }) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);
    final result = await ref.read(updateCardControlsUseCaseProvider).call(
          cardId: cardId,
          contactlessEnabled: contactlessEnabled,
          onlinePaymentsEnabled: onlinePaymentsEnabled,
          internationalEnabled: internationalEnabled,
          monthlyLimit: monthlyLimit,
        );
    return result.when(
      success: (card) {
        _replaceCard(card);
        ref.read(bankingDataVersionProvider.notifier).state++;
        return null;
      },
      failure: (f) {
        state = state.copyWith(isActionInProgress: false);
        return f.message;
      },
    );
  }

  Future<String?> updateCategoryLimits({
    required String cardId,
    double? monthlyLimit,
    required List<CategoryLimit> categoryLimits,
  }) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);
    final result = await ref.read(updateCategoryLimitsUseCaseProvider).call(
          cardId: cardId,
          monthlyLimit: monthlyLimit,
          categoryLimits: categoryLimits,
        );
    return result.when(
      success: (card) {
        _replaceCard(card);
        ref.read(bankingDataVersionProvider.notifier).state++;
        return null;
      },
      failure: (f) {
        state = state.copyWith(isActionInProgress: false);
        return f.message;
      },
    );
  }

  Future<String?> generateDynamicCvv(String cardId) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);
    final result = await ref
        .read(generateDynamicCvvUseCaseProvider)
        .call(cardId: cardId);
    return result.when(
      success: (card) {
        _replaceCard(card);
        return null;
      },
      failure: (f) {
        state = state.copyWith(isActionInProgress: false);
        return f.message;
      },
    );
  }

  Future<({AuthorizationOutcome? outcome, String? error})> simulatePurchase({
    required String cardId,
    required String merchant,
    required SpendingCategory category,
    required double amount,
    required bool isOnline,
    String? dynamicCvv,
  }) async {
    state = state.copyWith(isActionInProgress: true, clearError: true);
    final result = await ref.read(simulatePurchaseUseCaseProvider).call(
          cardId: cardId,
          merchant: merchant,
          category: category,
          amount: amount,
          isOnline: isOnline,
          dynamicCvv: dynamicCvv,
        );
    return result.when(
      success: (outcome) {
        _replaceCard(outcome.updatedCard);
        ref.read(bankingDataVersionProvider.notifier).state++;
        return (outcome: outcome, error: null);
      },
      failure: (f) {
        state = state.copyWith(isActionInProgress: false);
        return (outcome: null, error: f.message);
      },
    );
  }
}

final cardsNotifierProvider =
    NotifierProvider<CardsNotifier, CardsState>(CardsNotifier.new);
