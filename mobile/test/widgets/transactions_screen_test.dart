import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_card_manager/core/utils/category_meta.dart';
import 'package:smart_card_manager/features/transactions/domain/entities/card_transaction.dart';
import 'package:smart_card_manager/features/transactions/presentation/providers/transactions_providers.dart';
import 'package:smart_card_manager/features/transactions/presentation/screens/transactions_screen.dart';
import 'package:smart_card_manager/l10n/app_localizations.dart';

class _StubTransactionsNotifier extends TransactionsNotifier {
  _StubTransactionsNotifier(this._initial);

  final TransactionsState _initial;
  int loadNextPageCalls = 0;

  @override
  TransactionsState build() => _initial;

  @override
  Future<void> loadNextPage() async {
    loadNextPageCalls++;
  }
}

Widget _wrap(TransactionsNotifier notifier, {Locale locale = const Locale('es')}) {
  return ProviderScope(
    overrides: [
      transactionsNotifierProvider.overrideWith(() => notifier),
    ],
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const TransactionsScreen(),
    ),
  );
}

void main() {
  testWidgets(
      'TransactionsScreen displays cached banner, approved/declined items, and pagination button',
      (tester) async {
    final notifier = _StubTransactionsNotifier(
      TransactionsState(
        fromCache: true,
        hasMore: true,
        currentPage: 1,
        totalItems: 20,
        items: [
          CardTransaction(
            id: 'tx_1',
            cardId: 'card_1',
            cardAlias: 'BAM Visa Infinite',
            cardLast4: '4821',
            merchant: 'Supermercado La Torre',
            category: SpendingCategory.food,
            amount: 320.50,
            currency: 'GTQ',
            status: TransactionStatus.approved,
            isOnline: false,
            createdAt: DateTime(2026, 12, 1, 10, 30),
          ),
          CardTransaction(
            id: 'tx_2',
            cardId: 'card_3',
            cardAlias: 'BAM Digital Compras',
            cardLast4: '3370',
            merchant: 'Amazon Marketplace',
            category: SpendingCategory.shopping,
            amount: 890.00,
            currency: 'GTQ',
            status: TransactionStatus.declined,
            declineReason: 'CARD_FROZEN',
            isOnline: true,
            createdAt: DateTime(2026, 11, 30, 15, 0),
          ),
        ],
      ),
    );

    await tester.pumpWidget(_wrap(notifier));
    await tester.pumpAndSettle();

    expect(
      find.text('Mostrando caché local (sin conexión con el servidor)'),
      findsOneWidget,
    );
    expect(find.text('Supermercado La Torre'), findsOneWidget);
    expect(find.text('Amazon Marketplace'), findsOneWidget);
    expect(find.text('Motivo: CARD_FROZEN'), findsOneWidget);

    await tester.tap(find.text('Cargar más'));
    await tester.pump();
    expect(notifier.loadNextPageCalls, 1);
  });

  testWidgets('TransactionsScreen switches fully to English locale',
      (tester) async {
    final notifier = _StubTransactionsNotifier(
      const TransactionsState(items: [], hasMore: false),
    );

    await tester.pumpWidget(_wrap(notifier, locale: const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('Transaction History'), findsOneWidget);
    expect(
      find.text('No transactions match your current filters'),
      findsOneWidget,
    );
  });
}
