import 'package:dio/dio.dart';
import '../../domain/entities/card_transaction.dart';

final class TransactionRemoteDataSource {
  const TransactionRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> fetchTransactionsRaw({
    required int page,
    required int limit,
    required TransactionFilter filter,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/transactions',
      queryParameters: {
        'page': page,
        'limit': limit,
        if (filter.cardId != null) 'cardId': filter.cardId,
        if (filter.category != null) 'category': filter.category!.name,
        if (filter.status != null) 'status': filter.status!.name,
        if (filter.search.trim().isNotEmpty) 'search': filter.search.trim(),
      },
    );
    return res.data!;
  }
}
