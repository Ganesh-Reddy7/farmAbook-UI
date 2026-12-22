import 'package:intl/intl.dart';

/// Date format the backend expects: 2026-07-05.
String apiDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// 2.0 -> "2", 1.6400 -> "1.64"
String formatNumber(num value) {
  final text = value.toStringAsFixed(2);
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// 123456 -> "₹1,23,456"
String formatMoney(num value) =>
    '₹${NumberFormat('#,##,##0.##').format(value)}';

/// "5 Jul 2026"
String formatDate(DateTime date) => DateFormat('d MMM yyyy').format(date);
