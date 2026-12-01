import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

final class CachedEntry {
  const CachedEntry({
    required this.payload,
    required this.cachedAt,
    required this.isExpired,
  });

  final Map<String, dynamic> payload;
  final DateTime cachedAt;
  final bool isExpired;
}

/// TTL-based JSON cache backed by SharedPreferences for non-sensitive cached
/// API responses (transactions list, masked cards, analytics summary).
/// Never stores tokens, full PANs, or dynamic CVVs.
final class LocalCacheService {
  LocalCacheService(this._prefs);

  static const _prefix = 'scm_cache_v1_';
  final SharedPreferences _prefs;

  Future<void> write({
    required String key,
    required Map<String, dynamic> data,
    required Duration ttl,
  }) async {
    final now = DateTime.now().toUtc();
    final envelope = <String, dynamic>{
      'cachedAt': now.toIso8601String(),
      'expiresAt': now.add(ttl).toIso8601String(),
      'payload': data,
    };
    await _prefs.setString('$_prefix$key', jsonEncode(envelope));
  }

  /// Reads cached data. When [allowStale] is true, returns expired cache entries
  /// for offline resilience while flagging `isExpired = true`.
  CachedEntry? read(String key, {bool allowStale = false}) {
    final raw = _prefs.getString('$_prefix$key');
    if (raw == null) return null;

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final cachedAt = DateTime.parse(decoded['cachedAt'] as String);
      final expiresAt = DateTime.parse(decoded['expiresAt'] as String);
      final payload = decoded['payload'] as Map<String, dynamic>;
      final isExpired = DateTime.now().toUtc().isAfter(expiresAt);

      if (isExpired && !allowStale) {
        return null;
      }

      return CachedEntry(
        payload: payload,
        cachedAt: cachedAt,
        isExpired: isExpired,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> invalidatePrefix(String prefix) async {
    final fullPrefix = '$_prefix$prefix';
    final keysToRemove =
        _prefs.getKeys().where((k) => k.startsWith(fullPrefix)).toList();
    for (final k in keysToRemove) {
      await _prefs.remove(k);
    }
  }

  Future<void> clearAllCache() async {
    await invalidatePrefix('');
  }
}
