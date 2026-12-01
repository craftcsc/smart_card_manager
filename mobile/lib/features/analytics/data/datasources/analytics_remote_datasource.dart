import 'package:dio/dio.dart';

final class AnalyticsRemoteDataSource {
  const AnalyticsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> fetchSummaryRaw({String? cardId}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/analytics/summary',
      queryParameters: {
        'cardId': ?cardId,
      },
    );
    return res.data!;
  }
}
