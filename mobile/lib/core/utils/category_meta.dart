import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

enum SpendingCategory {
  food,
  transport,
  entertainment,
  shopping,
  health,
  travel,
  services;

  static SpendingCategory fromApi(String raw) {
    return SpendingCategory.values.firstWhere(
      (c) => c.name == raw.toLowerCase(),
      orElse: () => SpendingCategory.services,
    );
  }

  IconData get icon {
    return switch (this) {
      SpendingCategory.food => Icons.restaurant_rounded,
      SpendingCategory.transport => Icons.directions_car_rounded,
      SpendingCategory.entertainment => Icons.movie_creation_outlined,
      SpendingCategory.shopping => Icons.shopping_bag_outlined,
      SpendingCategory.health => Icons.medical_services_outlined,
      SpendingCategory.travel => Icons.flight_takeoff_rounded,
      SpendingCategory.services => Icons.receipt_long_rounded,
    };
  }

  Color get color {
    return switch (this) {
      SpendingCategory.food => const Color(0xFFE76F51),
      SpendingCategory.transport => const Color(0xFF2A9D8F),
      SpendingCategory.entertainment => const Color(0xFF8338EC),
      SpendingCategory.shopping => const Color(0xFF3A86FF),
      SpendingCategory.health => const Color(0xFFEF476F),
      SpendingCategory.travel => const Color(0xFFF4A261),
      SpendingCategory.services => const Color(0xFF457B9D),
    };
  }

  String localizedLabel(AppLocalizations l10n) {
    return switch (this) {
      SpendingCategory.food => l10n.categoryFood,
      SpendingCategory.transport => l10n.categoryTransport,
      SpendingCategory.entertainment => l10n.categoryEntertainment,
      SpendingCategory.shopping => l10n.categoryShopping,
      SpendingCategory.health => l10n.categoryHealth,
      SpendingCategory.travel => l10n.categoryTravel,
      SpendingCategory.services => l10n.categoryServices,
    };
  }
}
