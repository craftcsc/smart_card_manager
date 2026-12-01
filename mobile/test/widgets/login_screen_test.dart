import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_card_manager/features/auth/presentation/providers/auth_providers.dart';
import 'package:smart_card_manager/features/auth/presentation/screens/login_screen.dart';
import 'package:smart_card_manager/l10n/app_localizations.dart';

class _StubAuthNotifier extends AuthNotifier {
  @override
  AuthState build() => const AuthState.unauthenticated();
}

Widget _wrapWithApp(Widget child) {
  return ProviderScope(
    overrides: [
      authNotifierProvider.overrideWith(_StubAuthNotifier.new),
    ],
    child: MaterialApp(
      locale: const Locale('es'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    ),
  );
}

void main() {
  testWidgets('LoginScreen fills demo credentials and toggles register mode',
      (tester) async {
    await tester.pumpWidget(_wrapWithApp(const LoginScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Smart Card Manager'), findsOneWidget);

    // Tap demo credentials quick fill
    await tester.tap(find.text('Autocompletar cuenta demo BAM'));
    await tester.pump();

    expect(find.text('cliente@bam.com.gt'), findsOneWidget);

    // Toggle to register mode shows Full Name input
    await tester.tap(find.text('Crear cuenta'));
    await tester.pump();

    expect(find.text('Nombre completo'), findsOneWidget);
  });
}
