// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Smart Card Manager';

  @override
  String get appSubtitle => 'Smart Card Control & Budgeting';

  @override
  String get navCards => 'Cards';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navAnalytics => 'Budgets';

  @override
  String get navSecurity => 'Security';

  @override
  String get loginTitle => 'Welcome to Smart Card Manager';

  @override
  String get loginSubtitle =>
      'Manage your cards and spending limits in real time with banking-grade security.';

  @override
  String get emailLabel => 'Email address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get signIn => 'Sign in';

  @override
  String get register => 'Create account';

  @override
  String get useDemoAccount => 'Fill BAM demo credentials';

  @override
  String get logout => 'Sign out';

  @override
  String get cardsTitle => 'My Cards';

  @override
  String get cardFrozenBadge => 'FROZEN';

  @override
  String get cardActiveBadge => 'ACTIVE';

  @override
  String get freezeCard => 'Freeze card';

  @override
  String get unfreezeCard => 'Unfreeze card';

  @override
  String get revealPan => 'Reveal BIN/Last 4';

  @override
  String get hidePan => 'Mask details';

  @override
  String get dynamicCvvTitle => 'Dynamic CVV';

  @override
  String get generateCvv => 'Generate temporary CVV';

  @override
  String cvvExpiresIn(int seconds) {
    return 'Expires in ${seconds}s';
  }

  @override
  String get categoryLimitsTitle => 'Category limits';

  @override
  String get editLimits => 'Configure limits';

  @override
  String get simulatePurchase => 'Simulate purchase';

  @override
  String get monthlyLimitLabel => 'Monthly limit';

  @override
  String get availableCreditLabel => 'Available';

  @override
  String get currentBalanceLabel => 'Current balance';

  @override
  String get transactionsTitle => 'Transaction History';

  @override
  String get searchHint => 'Search merchant or category...';

  @override
  String get filterAll => 'All';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusDeclined => 'Declined';

  @override
  String get statusPending => 'Pending';

  @override
  String get offlineCacheBanner => 'Showing local cache (server unreachable)';

  @override
  String get noTransactions => 'No transactions match your current filters';

  @override
  String get loadMore => 'Load more';

  @override
  String get analyticsTitle => 'Budget Control';

  @override
  String get totalSpentLabel => 'Accumulated spend';

  @override
  String get totalBudgetLabel => 'Monthly budget';

  @override
  String get remainingBudgetLabel => 'Remaining budget';

  @override
  String get budgetStatusOk => 'On track';

  @override
  String get budgetStatusWarning => 'Near limit';

  @override
  String get budgetStatusExceeded => 'Limit exceeded';

  @override
  String get biometricReason =>
      'Verify your identity to authorize this banking action';

  @override
  String get pinFallbackTitle => 'Security confirmation';

  @override
  String get pinFallbackSubtitle =>
      'Enter your 4-digit security PIN (Demo: 1234)';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Retry';

  @override
  String get save => 'Save changes';

  @override
  String get themeLight => 'Light mode';

  @override
  String get themeDark => 'Dark mode';

  @override
  String get languageLabel => 'Language';

  @override
  String get categoryFood => 'Dining & Food';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryTravel => 'Travel';

  @override
  String get categoryServices => 'Services';

  @override
  String get realtimeSecurityControlsTitle => 'Real-time security controls';

  @override
  String get onlinePaymentsLabel => 'Online purchases (e-commerce)';

  @override
  String get contactlessPaymentsLabel => 'Contactless payments (NFC)';

  @override
  String get internationalPaymentsLabel => 'International purchases';

  @override
  String get categoryBlockedLabel => 'Blocked';

  @override
  String get loadingCardsMessage => 'Loading your cards...';

  @override
  String get noCardsFound => 'You have no registered cards';

  @override
  String get cardFrozenSuccess => 'Card frozen in real time.';

  @override
  String get cardUnfrozenSuccess => 'Card unfrozen in real time.';

  @override
  String get cvvGeneratedSuccess =>
      'Temporary dynamic CVV generated (120s TTL).';

  @override
  String get limitsUpdatedSuccess => 'Spending limits updated successfully.';

  @override
  String get panAutoHideNotice =>
      'Details visible for 15 seconds for security.';

  @override
  String get simulatorDescription =>
      'Test live Node.js banking authorization rules: frozen card, category limit, online channel, and dynamic CVV TTL.';

  @override
  String get merchantLabel => 'Merchant';

  @override
  String get categoryLabel => 'Category';

  @override
  String get amountLabel => 'Amount';

  @override
  String get onlineToggleSubtitle =>
      'Validates online channel and dynamic CVV if provided';

  @override
  String get dynamicCvvOptionalLabel => 'Dynamic CVV (optional, 3 digits)';

  @override
  String get jwtStorageTitle => 'Encrypted JWT storage';

  @override
  String get jwtStorageSubtitle =>
      'Access (15m) + rotating Refresh (7d) tokens stored in Keychain / Keystore';

  @override
  String get biometricConfirmTitle => 'Biometric confirmation';

  @override
  String get biometricActiveSubtitle =>
      'Face ID / Touch ID active for card freeze, PAN reveal, and CVV';

  @override
  String get biometricFallbackSubtitle =>
      'Biometrics unavailable on this device (banking PIN fallback active)';

  @override
  String get biometricBadge => 'Biometrics';

  @override
  String get pinFallbackBadge => 'PIN Fallback';

  @override
  String get clearCacheTitle => 'Clear local cache';

  @override
  String get clearCacheSubtitle =>
      'Removes cached responses for cards, transactions, and budgets';

  @override
  String get clearCacheSuccess => 'Local cache cleared successfully.';

  @override
  String get loadingTransactionsMessage => 'Fetching transactions...';

  @override
  String get channelOnline => 'Online';

  @override
  String get channelInPerson => 'In-person';

  @override
  String get declineReasonPrefix => 'Reason';

  @override
  String get loadingAnalyticsMessage => 'Calculating monthly budget...';

  @override
  String get periodLabel => 'Period';

  @override
  String get approvedCountLabel => 'Approved';

  @override
  String get declinedCountLabel => 'Blocked/Declined';

  @override
  String get transactionsCountSuffix => 'transactions';
}
