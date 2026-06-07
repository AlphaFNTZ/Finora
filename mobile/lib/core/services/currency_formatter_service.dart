import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final _currency = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
  );

  static String full(double value) => _currency.format(value);

  static String compact(double value) {
    final sign = value < 0 ? '-' : '';
    final abs = value.abs();

    if (abs >= 1_000_000) {
      return 'R\$ $sign${(abs / 1_000_000).toStringAsFixed(1)}M';
    }

    if (abs >= 1_000) {
      return 'R\$ $sign${(abs / 1_000).toStringAsFixed(1)}k';
    }

    return 'R\$ $sign${abs.toStringAsFixed(0)}';
  }
}
