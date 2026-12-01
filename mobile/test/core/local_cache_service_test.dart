import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_card_manager/core/cache/local_cache_service.dart';

void main() {
  group('LocalCacheService', () {
    late LocalCacheService cache;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      cache = LocalCacheService(prefs);
    });

    test('stores and reads fresh cached entry before TTL expires', () async {
      await cache.write(
        key: 'transactions_page_1',
        data: {'items': [1, 2, 3]},
        ttl: const Duration(minutes: 5),
      );

      final entry = cache.read('transactions_page_1');
      expect(entry, isNotNull);
      expect(entry!.isExpired, isFalse);
      expect(entry.payload['items'], [1, 2, 3]);
    });

    test('hides expired cache unless allowStale is true', () async {
      await cache.write(
        key: 'expired_key',
        data: {'ok': true},
        ttl: const Duration(seconds: -5),
      );

      expect(cache.read('expired_key'), isNull);

      final stale = cache.read('expired_key', allowStale: true);
      expect(stale, isNotNull);
      expect(stale!.isExpired, isTrue);
      expect(stale.payload['ok'], isTrue);
    });

    test('invalidates keys matching prefix without touching other caches',
        () async {
      await cache.write(
        key: 'transactions_p1',
        data: {'a': 1},
        ttl: const Duration(minutes: 5),
      );
      await cache.write(
        key: 'cards_list',
        data: {'b': 2},
        ttl: const Duration(minutes: 5),
      );

      await cache.invalidatePrefix('transactions_');

      expect(cache.read('transactions_p1'), isNull);
      expect(cache.read('cards_list'), isNotNull);
    });
  });
}
