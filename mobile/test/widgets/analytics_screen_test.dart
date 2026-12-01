import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_card_manager/core/utils/category_meta.dart';
import 'package:smart_card_manager/features/analytics/domain/entities/budget_summary.dart';
import 'package:smart_card_manager/features/analytics/presentation/providers/analytics_providers.dart';
import 'package:smart_card_manager/features/analytics/presentation/screens/analytics_screen.dart';
import 'package:smart_card_manager/features/cards/presentation/providers/cards_providers.dart';
import 'package:smart_card_manager/l10n/app_localizations.dart';

class _StubCardsNotifier extends CardsNotifier {
  @override
  CardsState build() => const CardsState();
}

class _StubAnalyticsNotifier extends AnalyticsNotifier {
  @override
  Future<BudgetSummary> build() async {
    return const BudgetSummary(
      period: '2026-12',
      currency: 'GTQ',
      totalSpent: 4500,
      totalBudget: 10000,
      remainingBudget: 5500,
      utilizationPercent: 45.0,
      approvedTransactionsCount: 12,
      declinedTransactionsCount: 2,
      fromCache: false,
      categories: [
        CategoryBudgetItem(
          category: SpendingCategory.food,
          spent: 1800,
          limit: 2000,
          remaining: 200,
          utilizationPercent: 90.0,
          transactionCount: 5,
          alertLevel: BudgetAlertLevel.warning,
        ),
      ],
    );
  }
}

void main() {
  testWidgets('AnalyticsScreen renders budget KPIs and category alerts',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cardsNotifierProvider.overrideWith(_StubCardsNotifier.new),
          analyticsNotifierProvider.overrideWith(_StubAnalyticsNotifier.new),
        ],
        child: const MaterialApp(
          locale: Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: AnalyticsScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Control de Presupuestos'), findsOneWidget);
    expect(find.text('45.0%'), findsOneWidget);
    expect(find.text('Alimentación'), findsOneWidget);
    expect(find.textContaining('Cerca del límite'), findsOneWidget);
  });
}
