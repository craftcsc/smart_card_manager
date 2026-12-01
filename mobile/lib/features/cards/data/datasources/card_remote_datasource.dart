import 'package:dio/dio.dart';
import '../../../../core/utils/category_meta.dart';
import '../../domain/entities/smart_card.dart';

final class CardRemoteDataSource {
  const CardRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<Map<String, dynamic>>> fetchCardsRaw() async {
    final res = await _dio.get<Map<String, dynamic>>('/cards');
    return (res.data?['cards'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> toggleFreeze({
    required String cardId,
    required bool isFrozen,
  }) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      '/cards/$cardId/freeze',
      data: {'isFrozen': isFrozen},
    );
    return res.data!['card'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateControls({
    required String cardId,
    bool? contactlessEnabled,
    bool? onlinePaymentsEnabled,
    bool? internationalEnabled,
    double? monthlyLimit,
  }) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      '/cards/$cardId/controls',
      data: {
        'contactlessEnabled': ?contactlessEnabled,
        'onlinePaymentsEnabled': ?onlinePaymentsEnabled,
        'internationalEnabled': ?internationalEnabled,
        'monthlyLimit': ?monthlyLimit,
      },
    );
    return res.data!['card'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateCategoryLimits({
    required String cardId,
    double? monthlyLimit,
    required List<CategoryLimit> categoryLimits,
  }) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/cards/$cardId/limits',
      data: {
        'monthlyLimit': ?monthlyLimit,
        'categoryLimits': categoryLimits
            .map(
              (c) => {
                'category': c.category.name,
                'monthlyLimit': c.monthlyLimit,
                'enabled': c.enabled,
              },
            )
            .toList(),
      },
    );
    return res.data!['card'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> generateDynamicCvv({
    required String cardId,
    required int ttlSeconds,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/cards/$cardId/cvv',
      data: {'ttlSeconds': ttlSeconds},
    );
    return res.data!['card'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> simulatePurchase({
    required String cardId,
    required String merchant,
    required SpendingCategory category,
    required double amount,
    required bool isOnline,
    String? dynamicCvv,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/cards/$cardId/authorize',
      data: {
        'merchant': merchant,
        'category': category.name,
        'amount': amount,
        'isOnline': isOnline,
        if (dynamicCvv != null && dynamicCvv.trim().isNotEmpty)
          'dynamicCvv': dynamicCvv.trim(),
      },
      options: Options(
        validateStatus: (status) => status != null && (status < 400 || status == 422),
      ),
    );
    return res.data!;
  }
}
