import 'package:equatable/equatable.dart';
import '../../../../core/utils/category_meta.dart';

enum CardType { credit, debit }

enum CardNetwork { visa, mastercard }

final class CategoryLimit extends Equatable {
  const CategoryLimit({
    required this.category,
    required this.monthlyLimit,
    required this.enabled,
  });

  final SpendingCategory category;
  final double monthlyLimit;
  final bool enabled;

  CategoryLimit copyWith({
    double? monthlyLimit,
    bool? enabled,
  }) {
    return CategoryLimit(
      category: category,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      enabled: enabled ?? this.enabled,
    );
  }

  @override
  List<Object?> get props => [category, monthlyLimit, enabled];
}

final class DynamicCvv extends Equatable {
  const DynamicCvv({
    required this.code,
    required this.expiresAt,
    required this.ttlSeconds,
    required this.generatedAt,
  });

  final String code;
  final DateTime expiresAt;
  final int ttlSeconds;
  final DateTime generatedAt;

  int remainingSeconds([DateTime? now]) {
    final current = now ?? DateTime.now().toUtc();
    final diff = expiresAt.toUtc().difference(current).inSeconds;
    return diff > 0 ? diff : 0;
  }

  bool isExpired([DateTime? now]) => remainingSeconds(now) <= 0;

  @override
  List<Object?> get props => [code, expiresAt, ttlSeconds, generatedAt];
}

final class SmartCard extends Equatable {
  const SmartCard({
    required this.id,
    required this.alias,
    required this.holderName,
    required this.type,
    required this.network,
    required this.currency,
    required this.maskedPan,
    required this.panBin,
    required this.panLast4,
    required this.expiryMonth,
    required this.expiryYear,
    required this.creditLimit,
    required this.currentBalance,
    required this.availableCredit,
    required this.monthlyLimit,
    required this.isFrozen,
    required this.contactlessEnabled,
    required this.onlinePaymentsEnabled,
    required this.internationalEnabled,
    required this.categoryLimits,
    required this.themeColorHex,
    this.dynamicCvv,
  });

  final String id;
  final String alias;
  final String holderName;
  final CardType type;
  final CardNetwork network;
  final String currency;
  final String maskedPan;
  final String panBin;
  final String panLast4;
  final int expiryMonth;
  final int expiryYear;
  final double creditLimit;
  final double currentBalance;
  final double availableCredit;
  final double monthlyLimit;
  final bool isFrozen;
  final bool contactlessEnabled;
  final bool onlinePaymentsEnabled;
  final bool internationalEnabled;
  final List<CategoryLimit> categoryLimits;
  final String themeColorHex;
  final DynamicCvv? dynamicCvv;

  String get formattedExpiry =>
      '${expiryMonth.toString().padLeft(2, '0')}/${(expiryYear % 100).toString().padLeft(2, '0')}';

  @override
  List<Object?> get props => [
        id,
        alias,
        holderName,
        type,
        network,
        currency,
        maskedPan,
        panBin,
        panLast4,
        expiryMonth,
        expiryYear,
        creditLimit,
        currentBalance,
        availableCredit,
        monthlyLimit,
        isFrozen,
        contactlessEnabled,
        onlinePaymentsEnabled,
        internationalEnabled,
        categoryLimits,
        themeColorHex,
        dynamicCvv,
      ];
}
