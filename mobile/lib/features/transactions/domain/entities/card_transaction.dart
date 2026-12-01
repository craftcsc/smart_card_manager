import 'package:equatable/equatable.dart';
import '../../../../core/utils/category_meta.dart';

enum TransactionStatus {
  approved,
  declined,
  pending;

  static TransactionStatus fromApi(String raw) {
    return TransactionStatus.values.firstWhere(
      (s) => s.name == raw.toLowerCase(),
      orElse: () => TransactionStatus.pending,
    );
  }
}

final class CardTransaction extends Equatable {
  const CardTransaction({
    required this.id,
    required this.cardId,
    required this.cardAlias,
    required this.cardLast4,
    required this.merchant,
    required this.category,
    required this.amount,
    required this.currency,
    required this.status,
    required this.isOnline,
    required this.createdAt,
    this.declineReason,
    this.authorizationCode,
  });

  final String id;
  final String cardId;
  final String cardAlias;
  final String cardLast4;
  final String merchant;
  final SpendingCategory category;
  final double amount;
  final String currency;
  final TransactionStatus status;
  final bool isOnline;
  final DateTime createdAt;
  final String? declineReason;
  final String? authorizationCode;

  @override
  List<Object?> get props => [
        id,
        cardId,
        cardAlias,
        cardLast4,
        merchant,
        category,
        amount,
        currency,
        status,
        isOnline,
        createdAt,
        declineReason,
        authorizationCode,
      ];
}

final class TransactionFilter extends Equatable {
  const TransactionFilter({
    this.cardId,
    this.category,
    this.status,
    this.search = '',
  });

  final String? cardId;
  final SpendingCategory? category;
  final TransactionStatus? status;
  final String search;

  String toCacheKey(int page, int limit) {
    return 'transactions_p${page}_l${limit}_c${cardId ?? 'all'}_cat${category?.name ?? 'all'}_st${status?.name ?? 'all'}_q${search.trim().toLowerCase()}';
  }

  TransactionFilter copyWith({
    String? cardId,
    bool clearCardId = false,
    SpendingCategory? category,
    bool clearCategory = false,
    TransactionStatus? status,
    bool clearStatus = false,
    String? search,
  }) {
    return TransactionFilter(
      cardId: clearCardId ? null : (cardId ?? this.cardId),
      category: clearCategory ? null : (category ?? this.category),
      status: clearStatus ? null : (status ?? this.status),
      search: search ?? this.search,
    );
  }

  @override
  List<Object?> get props => [cardId, category, status, search];
}

final class PaginatedTransactions extends Equatable {
  const PaginatedTransactions({
    required this.items,
    required this.page,
    required this.totalItems,
    required this.totalPages,
    required this.hasMore,
    required this.fromCache,
  });

  final List<CardTransaction> items;
  final int page;
  final int totalItems;
  final int totalPages;
  final bool hasMore;
  final bool fromCache;

  @override
  List<Object?> get props => [
        items,
        page,
        totalItems,
        totalPages,
        hasMore,
        fromCache,
      ];
}
