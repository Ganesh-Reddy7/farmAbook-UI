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

/// 123456 -> "₹1,23,456", -500 -> "-₹500"
String formatMoney(num value) =>
    '${value < 0 ? '-' : ''}₹${NumberFormat('#,##,##0.##', 'en').format(value.abs())}';

/// A number with at most two decimals, or null when [text] is not one, is
/// below [min] or is unreasonably large.
double? parseAmount(String? text, {double min = 0.01}) {
  final value = double.tryParse(text?.trim() ?? '');
  if (value == null || value < min || value >= 100000000) return null;
  return double.parse(value.toStringAsFixed(2));
}

/// "5 Jul 2026"
String formatDate(DateTime date) => DateFormat('d MMM yyyy').format(date);

/// "5 Jul, 4:30 PM"
String formatDateTime(DateTime time) =>
    DateFormat('d MMM, h:mm a').format(time);
