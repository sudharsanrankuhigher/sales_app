import 'package:intl/intl.dart';

String formatCurrency(num value) {
  return NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 2).format(value);
}
