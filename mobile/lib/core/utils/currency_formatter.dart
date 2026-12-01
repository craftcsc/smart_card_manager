import 'package:intl/intl.dart';

final class CurrencyFormatter {
  const CurrencyFormatter._();

  static String format(double amount, {String currency = 'GTQ'}) {
    final symbol = switch (currency.toUpperCase()) {
      'GTQ' => 'Q ',
      'USD' => '\$ ',
      _ => '$currency ',
    };
    return NumberFormat.currency(
      symbol: symbol,
      decimalDigits: 2,
    ).format(amount);
  }

  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd MMM yyyy · HH:mm').format(dateTime.toLocal());
  }
}
