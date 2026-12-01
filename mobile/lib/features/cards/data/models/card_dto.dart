import '../../../../core/utils/category_meta.dart';
import '../../domain/entities/smart_card.dart';

SmartCard parseSmartCard(Map<String, dynamic> json) {
  final rawLimits = (json['categoryLimits'] as List<dynamic>? ?? const [])
      .cast<Map<String, dynamic>>();

  final rawCvv = json['dynamicCvv'] as Map<String, dynamic>?;

  return SmartCard(
    id: json['id'] as String,
    alias: json['alias'] as String,
    holderName: json['holderName'] as String,
    type: (json['type'] as String) == 'debit'
        ? CardType.debit
        : CardType.credit,
    network: (json['network'] as String) == 'mastercard'
        ? CardNetwork.mastercard
        : CardNetwork.visa,
    currency: json['currency'] as String? ?? 'GTQ',
    maskedPan: json['maskedPan'] as String,
    panBin: json['panBin'] as String? ?? '453289',
    panLast4: json['panLast4'] as String,
    expiryMonth: (json['expiryMonth'] as num).toInt(),
    expiryYear: (json['expiryYear'] as num).toInt(),
    creditLimit: (json['creditLimit'] as num).toDouble(),
    currentBalance: (json['currentBalance'] as num).toDouble(),
    availableCredit: (json['availableCredit'] as num).toDouble(),
    monthlyLimit: (json['monthlyLimit'] as num).toDouble(),
    isFrozen: json['isFrozen'] as bool,
    contactlessEnabled: json['contactlessEnabled'] as bool? ?? true,
    onlinePaymentsEnabled: json['onlinePaymentsEnabled'] as bool? ?? true,
    internationalEnabled: json['internationalEnabled'] as bool? ?? true,
    themeColorHex: json['themeColorHex'] as String? ?? '0xFF0A1E3D',
    categoryLimits: rawLimits
        .map(
          (item) => CategoryLimit(
            category: SpendingCategory.fromApi(item['category'] as String),
            monthlyLimit: (item['monthlyLimit'] as num).toDouble(),
            enabled: item['enabled'] as bool? ?? true,
          ),
        )
        .toList(),
    dynamicCvv: rawCvv == null
        ? null
        : DynamicCvv(
            code: rawCvv['code'] as String,
            expiresAt: DateTime.parse(rawCvv['expiresAt'] as String),
            ttlSeconds: (rawCvv['ttlSeconds'] as num).toInt(),
            generatedAt: DateTime.parse(rawCvv['generatedAt'] as String),
          ),
  );
}

Map<String, dynamic> serializeCardForCache(Map<String, dynamic> rawJson) {
  // Security policy: never persist dynamic CVV in SharedPreferences cache
  final copy = Map<String, dynamic>.from(rawJson);
  copy.remove('dynamicCvv');
  return copy;
}
