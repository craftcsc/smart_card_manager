import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Smart Card Manager'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Control de Tarjetas y Presupuestos Inteligentes'**
  String get appSubtitle;

  /// No description provided for @navCards.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas'**
  String get navCards;

  /// No description provided for @navTransactions.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get navTransactions;

  /// No description provided for @navAnalytics.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto'**
  String get navAnalytics;

  /// No description provided for @navSecurity.
  ///
  /// In es, this message translates to:
  /// **'Seguridad'**
  String get navSecurity;

  /// No description provided for @loginTitle.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido a Smart Card Manager'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Gestiona tus tarjetas y límites en tiempo real con seguridad bancaria.'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordLabel;

  /// No description provided for @fullNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre completo'**
  String get fullNameLabel;

  /// No description provided for @signIn.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get signIn;

  /// No description provided for @register.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get register;

  /// No description provided for @useDemoAccount.
  ///
  /// In es, this message translates to:
  /// **'Autocompletar cuenta demo BAM'**
  String get useDemoAccount;

  /// No description provided for @logout.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get logout;

  /// No description provided for @cardsTitle.
  ///
  /// In es, this message translates to:
  /// **'Mis Tarjetas'**
  String get cardsTitle;

  /// No description provided for @cardFrozenBadge.
  ///
  /// In es, this message translates to:
  /// **'CONGELADA'**
  String get cardFrozenBadge;

  /// No description provided for @cardActiveBadge.
  ///
  /// In es, this message translates to:
  /// **'ACTIVA'**
  String get cardActiveBadge;

  /// No description provided for @freezeCard.
  ///
  /// In es, this message translates to:
  /// **'Congelar tarjeta'**
  String get freezeCard;

  /// No description provided for @unfreezeCard.
  ///
  /// In es, this message translates to:
  /// **'Descongelar tarjeta'**
  String get unfreezeCard;

  /// No description provided for @revealPan.
  ///
  /// In es, this message translates to:
  /// **'Ver últimos dígitos'**
  String get revealPan;

  /// No description provided for @hidePan.
  ///
  /// In es, this message translates to:
  /// **'Ocultar datos'**
  String get hidePan;

  /// No description provided for @dynamicCvvTitle.
  ///
  /// In es, this message translates to:
  /// **'CVV Dinámico'**
  String get dynamicCvvTitle;

  /// No description provided for @generateCvv.
  ///
  /// In es, this message translates to:
  /// **'Generar CVV temporal'**
  String get generateCvv;

  /// No description provided for @cvvExpiresIn.
  ///
  /// In es, this message translates to:
  /// **'Expira en {seconds}s'**
  String cvvExpiresIn(int seconds);

  /// No description provided for @categoryLimitsTitle.
  ///
  /// In es, this message translates to:
  /// **'Límites por categoría'**
  String get categoryLimitsTitle;

  /// No description provided for @editLimits.
  ///
  /// In es, this message translates to:
  /// **'Configurar límites'**
  String get editLimits;

  /// No description provided for @simulatePurchase.
  ///
  /// In es, this message translates to:
  /// **'Simular compra'**
  String get simulatePurchase;

  /// No description provided for @monthlyLimitLabel.
  ///
  /// In es, this message translates to:
  /// **'Límite mensual'**
  String get monthlyLimitLabel;

  /// No description provided for @availableCreditLabel.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get availableCreditLabel;

  /// No description provided for @currentBalanceLabel.
  ///
  /// In es, this message translates to:
  /// **'Saldo actual'**
  String get currentBalanceLabel;

  /// No description provided for @transactionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial de Movimientos'**
  String get transactionsTitle;

  /// No description provided for @searchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar comercio o categoría...'**
  String get searchHint;

  /// No description provided for @filterAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get filterAll;

  /// No description provided for @statusApproved.
  ///
  /// In es, this message translates to:
  /// **'Aprobada'**
  String get statusApproved;

  /// No description provided for @statusDeclined.
  ///
  /// In es, this message translates to:
  /// **'Rechazada'**
  String get statusDeclined;

  /// No description provided for @statusPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get statusPending;

  /// No description provided for @offlineCacheBanner.
  ///
  /// In es, this message translates to:
  /// **'Mostrando caché local (sin conexión con el servidor)'**
  String get offlineCacheBanner;

  /// No description provided for @noTransactions.
  ///
  /// In es, this message translates to:
  /// **'No hay movimientos que coincidan con tus filtros'**
  String get noTransactions;

  /// No description provided for @loadMore.
  ///
  /// In es, this message translates to:
  /// **'Cargar más'**
  String get loadMore;

  /// No description provided for @analyticsTitle.
  ///
  /// In es, this message translates to:
  /// **'Control de Presupuestos'**
  String get analyticsTitle;

  /// No description provided for @totalSpentLabel.
  ///
  /// In es, this message translates to:
  /// **'Gasto acumulado'**
  String get totalSpentLabel;

  /// No description provided for @totalBudgetLabel.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto mensual'**
  String get totalBudgetLabel;

  /// No description provided for @remainingBudgetLabel.
  ///
  /// In es, this message translates to:
  /// **'Disponible del mes'**
  String get remainingBudgetLabel;

  /// No description provided for @budgetStatusOk.
  ///
  /// In es, this message translates to:
  /// **'Saludable'**
  String get budgetStatusOk;

  /// No description provided for @budgetStatusWarning.
  ///
  /// In es, this message translates to:
  /// **'Cerca del límite'**
  String get budgetStatusWarning;

  /// No description provided for @budgetStatusExceeded.
  ///
  /// In es, this message translates to:
  /// **'Límite excedido'**
  String get budgetStatusExceeded;

  /// No description provided for @biometricReason.
  ///
  /// In es, this message translates to:
  /// **'Confirma tu identidad para autorizar esta operación bancaria'**
  String get biometricReason;

  /// No description provided for @pinFallbackTitle.
  ///
  /// In es, this message translates to:
  /// **'Confirmación de seguridad'**
  String get pinFallbackTitle;

  /// No description provided for @pinFallbackSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu PIN de seguridad de 4 dígitos (Demo: 1234)'**
  String get pinFallbackSubtitle;

  /// No description provided for @confirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get save;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Tema claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Tema oscuro'**
  String get themeDark;

  /// No description provided for @languageLabel.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get languageLabel;

  /// No description provided for @categoryFood.
  ///
  /// In es, this message translates to:
  /// **'Alimentación'**
  String get categoryFood;

  /// No description provided for @categoryTransport.
  ///
  /// In es, this message translates to:
  /// **'Transporte'**
  String get categoryTransport;

  /// No description provided for @categoryEntertainment.
  ///
  /// In es, this message translates to:
  /// **'Entretenimiento'**
  String get categoryEntertainment;

  /// No description provided for @categoryShopping.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get categoryShopping;

  /// No description provided for @categoryHealth.
  ///
  /// In es, this message translates to:
  /// **'Salud'**
  String get categoryHealth;

  /// No description provided for @categoryTravel.
  ///
  /// In es, this message translates to:
  /// **'Viajes'**
  String get categoryTravel;

  /// No description provided for @categoryServices.
  ///
  /// In es, this message translates to:
  /// **'Servicios'**
  String get categoryServices;

  /// No description provided for @realtimeSecurityControlsTitle.
  ///
  /// In es, this message translates to:
  /// **'Controles de seguridad en tiempo real'**
  String get realtimeSecurityControlsTitle;

  /// No description provided for @onlinePaymentsLabel.
  ///
  /// In es, this message translates to:
  /// **'Compras en línea (e-commerce)'**
  String get onlinePaymentsLabel;

  /// No description provided for @contactlessPaymentsLabel.
  ///
  /// In es, this message translates to:
  /// **'Pagos sin contacto (NFC)'**
  String get contactlessPaymentsLabel;

  /// No description provided for @internationalPaymentsLabel.
  ///
  /// In es, this message translates to:
  /// **'Compras internacionales'**
  String get internationalPaymentsLabel;

  /// No description provided for @categoryBlockedLabel.
  ///
  /// In es, this message translates to:
  /// **'Bloqueado'**
  String get categoryBlockedLabel;

  /// No description provided for @loadingCardsMessage.
  ///
  /// In es, this message translates to:
  /// **'Cargando tus tarjetas...'**
  String get loadingCardsMessage;

  /// No description provided for @noCardsFound.
  ///
  /// In es, this message translates to:
  /// **'No tienes tarjetas registradas'**
  String get noCardsFound;

  /// No description provided for @cardFrozenSuccess.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta congelada en tiempo real.'**
  String get cardFrozenSuccess;

  /// No description provided for @cardUnfrozenSuccess.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta descongelada en tiempo real.'**
  String get cardUnfrozenSuccess;

  /// No description provided for @cvvGeneratedSuccess.
  ///
  /// In es, this message translates to:
  /// **'CVV dinámico temporal generado (TTL 120s).'**
  String get cvvGeneratedSuccess;

  /// No description provided for @limitsUpdatedSuccess.
  ///
  /// In es, this message translates to:
  /// **'Límites actualizados correctamente.'**
  String get limitsUpdatedSuccess;

  /// No description provided for @panAutoHideNotice.
  ///
  /// In es, this message translates to:
  /// **'Datos visibles durante 15 segundos por seguridad.'**
  String get panAutoHideNotice;

  /// No description provided for @simulatorDescription.
  ///
  /// In es, this message translates to:
  /// **'Prueba en vivo las reglas del motor bancario Node.js: tarjeta congelada, límite por categoría, compras en línea y CVV dinámico TTL.'**
  String get simulatorDescription;

  /// No description provided for @merchantLabel.
  ///
  /// In es, this message translates to:
  /// **'Comercio'**
  String get merchantLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get categoryLabel;

  /// No description provided for @amountLabel.
  ///
  /// In es, this message translates to:
  /// **'Monto'**
  String get amountLabel;

  /// No description provided for @onlineToggleSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Valida canal online y CVV dinámico si se ingresa'**
  String get onlineToggleSubtitle;

  /// No description provided for @dynamicCvvOptionalLabel.
  ///
  /// In es, this message translates to:
  /// **'CVV dinámico (opcional, 3 dígitos)'**
  String get dynamicCvvOptionalLabel;

  /// No description provided for @jwtStorageTitle.
  ///
  /// In es, this message translates to:
  /// **'Almacenamiento cifrado JWT'**
  String get jwtStorageTitle;

  /// No description provided for @jwtStorageSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tokens Access (15m) + Refresh rotativo (7d) protegidos en Keychain / Keystore'**
  String get jwtStorageSubtitle;

  /// No description provided for @biometricConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'Confirmación biométrica'**
  String get biometricConfirmTitle;

  /// No description provided for @biometricActiveSubtitle.
  ///
  /// In es, this message translates to:
  /// **'FaceID / Huella activa para congelar tarjetas, revelar PAN y CVV'**
  String get biometricActiveSubtitle;

  /// No description provided for @biometricFallbackSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Biometría no disponible en este dispositivo (respaldo activo con PIN bancario)'**
  String get biometricFallbackSubtitle;

  /// No description provided for @biometricBadge.
  ///
  /// In es, this message translates to:
  /// **'Biometría'**
  String get biometricBadge;

  /// No description provided for @pinFallbackBadge.
  ///
  /// In es, this message translates to:
  /// **'PIN Fallback'**
  String get pinFallbackBadge;

  /// No description provided for @clearCacheTitle.
  ///
  /// In es, this message translates to:
  /// **'Limpiar caché local'**
  String get clearCacheTitle;

  /// No description provided for @clearCacheSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elimina respuestas en caché de tarjetas, movimientos y presupuestos'**
  String get clearCacheSubtitle;

  /// No description provided for @clearCacheSuccess.
  ///
  /// In es, this message translates to:
  /// **'Caché local limpiada correctamente.'**
  String get clearCacheSuccess;

  /// No description provided for @loadingTransactionsMessage.
  ///
  /// In es, this message translates to:
  /// **'Consultando movimientos...'**
  String get loadingTransactionsMessage;

  /// No description provided for @channelOnline.
  ///
  /// In es, this message translates to:
  /// **'Online'**
  String get channelOnline;

  /// No description provided for @channelInPerson.
  ///
  /// In es, this message translates to:
  /// **'Presencial'**
  String get channelInPerson;

  /// No description provided for @declineReasonPrefix.
  ///
  /// In es, this message translates to:
  /// **'Motivo'**
  String get declineReasonPrefix;

  /// No description provided for @loadingAnalyticsMessage.
  ///
  /// In es, this message translates to:
  /// **'Calculando presupuesto mensual...'**
  String get loadingAnalyticsMessage;

  /// No description provided for @periodLabel.
  ///
  /// In es, this message translates to:
  /// **'Periodo'**
  String get periodLabel;

  /// No description provided for @approvedCountLabel.
  ///
  /// In es, this message translates to:
  /// **'Aprobadas'**
  String get approvedCountLabel;

  /// No description provided for @declinedCountLabel.
  ///
  /// In es, this message translates to:
  /// **'Bloqueadas/Rechazadas'**
  String get declinedCountLabel;

  /// No description provided for @transactionsCountSuffix.
  ///
  /// In es, this message translates to:
  /// **'movimientos'**
  String get transactionsCountSuffix;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
