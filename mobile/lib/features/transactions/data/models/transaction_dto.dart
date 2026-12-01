import '../../../../core/utils/category_meta.dart';
import '../../domain/entities/card_transaction.dart';

CardTransaction parseCardTransaction(Map<String, dynamic> json) {
  return CardTransaction(
    id: json['id'] as String,
    cardId: json['cardId'] as String,
    cardAlias: json['cardAlias'] as String,
    cardLast4: json['cardLast4'] as String,
    merchant: json['merchant'] as String,
    category: SpendingCategory.fromApi(json['category'] as String),
    amount: (json['amount'] as num).toDouble(),
    currency: json['currency'] as String? ?? 'GTQ',
    status: TransactionStatus.fromApi(json['status'] as String),
    isOnline: json['isOnline'] as bool? ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String),
    declineReason: json['declineReason'] as String?,
    authorizationCode: json['authorizationCode'] as String?,
  );
}

PaginatedTransactions parsePaginatedTransactions(
  Map<String, dynamic> json, {
  required bool fromCache,
}) {
  final rawItems =
      (json['items'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();
  final pagination = json['pagination'] as Map<String, dynamic>;
  return PaginatedTransactions(
    items: rawItems.map(parseCardTransaction).toList(),
    page: (pagination['page'] as num).toInt(),
    totalItems: (pagination['totalItems'] as num).toInt(),
    totalPages: (pagination['totalPages'] as num).toInt(),
    hasMore: pagination['hasMore'] as bool,
    fromCache: fromCache,
  );
}
