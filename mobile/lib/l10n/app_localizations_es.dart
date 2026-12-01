// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Smart Card Manager';

  @override
  String get appSubtitle => 'Control de Tarjetas y Presupuestos Inteligentes';

  @override
  String get navCards => 'Tarjetas';

  @override
  String get navTransactions => 'Movimientos';

  @override
  String get navAnalytics => 'Presupuesto';

  @override
  String get navSecurity => 'Seguridad';

  @override
  String get loginTitle => 'Bienvenido a Smart Card Manager';

  @override
  String get loginSubtitle =>
      'Gestiona tus tarjetas y límites en tiempo real con seguridad bancaria.';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get fullNameLabel => 'Nombre completo';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get register => 'Crear cuenta';

  @override
  String get useDemoAccount => 'Autocompletar cuenta demo BAM';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get cardsTitle => 'Mis Tarjetas';

  @override
  String get cardFrozenBadge => 'CONGELADA';

  @override
  String get cardActiveBadge => 'ACTIVA';

  @override
  String get freezeCard => 'Congelar tarjeta';

  @override
  String get unfreezeCard => 'Descongelar tarjeta';

  @override
  String get revealPan => 'Ver últimos dígitos';

  @override
  String get hidePan => 'Ocultar datos';

  @override
  String get dynamicCvvTitle => 'CVV Dinámico';

  @override
  String get generateCvv => 'Generar CVV temporal';

  @override
  String cvvExpiresIn(int seconds) {
    return 'Expira en ${seconds}s';
  }

  @override
  String get categoryLimitsTitle => 'Límites por categoría';

  @override
  String get editLimits => 'Configurar límites';

  @override
  String get simulatePurchase => 'Simular compra';

  @override
  String get monthlyLimitLabel => 'Límite mensual';

  @override
  String get availableCreditLabel => 'Disponible';

  @override
  String get currentBalanceLabel => 'Saldo actual';

  @override
  String get transactionsTitle => 'Historial de Movimientos';

  @override
  String get searchHint => 'Buscar comercio o categoría...';

  @override
  String get filterAll => 'Todos';

  @override
  String get statusApproved => 'Aprobada';

  @override
  String get statusDeclined => 'Rechazada';

  @override
  String get statusPending => 'Pendiente';

  @override
  String get offlineCacheBanner =>
      'Mostrando caché local (sin conexión con el servidor)';

  @override
  String get noTransactions =>
      'No hay movimientos que coincidan con tus filtros';

  @override
  String get loadMore => 'Cargar más';

  @override
  String get analyticsTitle => 'Control de Presupuestos';

  @override
  String get totalSpentLabel => 'Gasto acumulado';

  @override
  String get totalBudgetLabel => 'Presupuesto mensual';

  @override
  String get remainingBudgetLabel => 'Disponible del mes';

  @override
  String get budgetStatusOk => 'Saludable';

  @override
  String get budgetStatusWarning => 'Cerca del límite';

  @override
  String get budgetStatusExceeded => 'Límite excedido';

  @override
  String get biometricReason =>
      'Confirma tu identidad para autorizar esta operación bancaria';

  @override
  String get pinFallbackTitle => 'Confirmación de seguridad';

  @override
  String get pinFallbackSubtitle =>
      'Ingresa tu PIN de seguridad de 4 dígitos (Demo: 1234)';

  @override
  String get confirm => 'Confirmar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get retry => 'Reintentar';

  @override
  String get save => 'Guardar cambios';

  @override
  String get themeLight => 'Tema claro';

  @override
  String get themeDark => 'Tema oscuro';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get categoryFood => 'Alimentación';

  @override
  String get categoryTransport => 'Transporte';

  @override
  String get categoryEntertainment => 'Entretenimiento';

  @override
  String get categoryShopping => 'Compras';

  @override
  String get categoryHealth => 'Salud';

  @override
  String get categoryTravel => 'Viajes';

  @override
  String get categoryServices => 'Servicios';

  @override
  String get realtimeSecurityControlsTitle =>
      'Controles de seguridad en tiempo real';

  @override
  String get onlinePaymentsLabel => 'Compras en línea (e-commerce)';

  @override
  String get contactlessPaymentsLabel => 'Pagos sin contacto (NFC)';

  @override
  String get internationalPaymentsLabel => 'Compras internacionales';

  @override
  String get categoryBlockedLabel => 'Bloqueado';

  @override
  String get loadingCardsMessage => 'Cargando tus tarjetas...';

  @override
  String get noCardsFound => 'No tienes tarjetas registradas';

  @override
  String get cardFrozenSuccess => 'Tarjeta congelada en tiempo real.';

  @override
  String get cardUnfrozenSuccess => 'Tarjeta descongelada en tiempo real.';

  @override
  String get cvvGeneratedSuccess =>
      'CVV dinámico temporal generado (TTL 120s).';

  @override
  String get limitsUpdatedSuccess => 'Límites actualizados correctamente.';

  @override
  String get panAutoHideNotice =>
      'Datos visibles durante 15 segundos por seguridad.';

  @override
  String get simulatorDescription =>
      'Prueba en vivo las reglas del motor bancario Node.js: tarjeta congelada, límite por categoría, compras en línea y CVV dinámico TTL.';

  @override
  String get merchantLabel => 'Comercio';

  @override
  String get categoryLabel => 'Categoría';

  @override
  String get amountLabel => 'Monto';

  @override
  String get onlineToggleSubtitle =>
      'Valida canal online y CVV dinámico si se ingresa';

  @override
  String get dynamicCvvOptionalLabel => 'CVV dinámico (opcional, 3 dígitos)';

  @override
  String get jwtStorageTitle => 'Almacenamiento cifrado JWT';

  @override
  String get jwtStorageSubtitle =>
      'Tokens Access (15m) + Refresh rotativo (7d) protegidos en Keychain / Keystore';

  @override
  String get biometricConfirmTitle => 'Confirmación biométrica';

  @override
  String get biometricActiveSubtitle =>
      'FaceID / Huella activa para congelar tarjetas, revelar PAN y CVV';

  @override
  String get biometricFallbackSubtitle =>
      'Biometría no disponible en este dispositivo (respaldo activo con PIN bancario)';

  @override
  String get biometricBadge => 'Biometría';

  @override
  String get pinFallbackBadge => 'PIN Fallback';

  @override
  String get clearCacheTitle => 'Limpiar caché local';

  @override
  String get clearCacheSubtitle =>
      'Elimina respuestas en caché de tarjetas, movimientos y presupuestos';

  @override
  String get clearCacheSuccess => 'Caché local limpiada correctamente.';

  @override
  String get loadingTransactionsMessage => 'Consultando movimientos...';

  @override
  String get channelOnline => 'Online';

  @override
  String get channelInPerson => 'Presencial';

  @override
  String get declineReasonPrefix => 'Motivo';

  @override
  String get loadingAnalyticsMessage => 'Calculando presupuesto mensual...';

  @override
  String get periodLabel => 'Periodo';

  @override
  String get approvedCountLabel => 'Aprobadas';

  @override
  String get declinedCountLabel => 'Bloqueadas/Rechazadas';

  @override
  String get transactionsCountSuffix => 'movimientos';
}
