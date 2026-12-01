import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_card_manager/features/cards/domain/entities/smart_card.dart';
import 'package:smart_card_manager/features/cards/presentation/widgets/bank_card_widget.dart';
import 'package:smart_card_manager/l10n/app_localizations.dart';

SmartCard _sampleCard({bool isFrozen = false, DynamicCvv? dynamicCvv}) {
  return SmartCard(
    id: 'card_1',
    alias: 'BAM Visa Infinite',
    holderName: 'ESTUARDO SANTOS',
    type: CardType.credit,
    network: CardNetwork.visa,
    currency: 'GTQ',
    maskedPan: '•••• •••• •••• 4821',
    panBin: '453289',
    panLast4: '4821',
    expiryMonth: 9,
    expiryYear: 2029,
    creditLimit: 25000,
    currentBalance: 4000,
    availableCredit: 21000,
    monthlyLimit: 12000,
    isFrozen: isFrozen,
    contactlessEnabled: true,
    onlinePaymentsEnabled: true,
    internationalEnabled: true,
    categoryLimits: const [],
    themeColorHex: '0xFF0A1E3D',
    dynamicCvv: dynamicCvv,
  );
}

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('es'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('BankCardWidget masks PAN by default and reveals BIN when toggled',
      (tester) async {
    await tester.pumpWidget(
      _wrap(
        BankCardWidget(
          card: _sampleCard(),
          isPanRevealed: false,
          onToggleReveal: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('•••• •••• •••• 4821'), findsOneWidget);
    expect(find.text('ACTIVA'), findsOneWidget);

    await tester.pumpWidget(
      _wrap(
        BankCardWidget(
          card: _sampleCard(
            isFrozen: true,
            dynamicCvv: DynamicCvv(
              code: '839',
              generatedAt: DateTime.now().toUtc(),
              expiresAt: DateTime.now().toUtc().add(const Duration(seconds: 90)),
              ttlSeconds: 90,
            ),
          ),
          isPanRevealed: true,
          onToggleReveal: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('4532 89•• •••• 4821'), findsOneWidget);
    expect(find.text('CONGELADA'), findsOneWidget);
    expect(find.text('CVV 839'), findsOneWidget);
  });
}
