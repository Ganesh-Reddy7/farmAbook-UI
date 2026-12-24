import 'package:farmabook/core/l10n/texts.dart';
import 'package:intl/intl.dart';

// The backend stores and sends these values in English. Only what the user
// sees is translated; values that are not known are shown as they are.

String tractorStatusLabel(String status) => switch (status) {
      'Active' => appTexts.tractorActive,
      'Inactive' => appTexts.tractorInactive,
      'Maintenance' => appTexts.tractorMaintenance,
      _ => status,
    };

String expenseTypeLabel(String type) => switch (type.toLowerCase()) {
      'fuel' => appTexts.fuel,
      'repair' => appTexts.expenseRepair,
      'maintenance' => appTexts.expenseMaintenance,
      'other' => appTexts.expenseOther,
      _ => type,
    };

String paymentStatusLabel(String status) => switch (status) {
      'PENDING' => appTexts.workPending,
      'PARTIALLY_PAID' => appTexts.workPartlyPaid,
      'PAID' => appTexts.workPaid,
      _ => status.replaceAll('_', ' '),
    };

/// "Others" is the backend's name for clients that are not saved.
String clientLabel(String name) =>
    name == 'Others' ? appTexts.othersClient : name;

/// "Apr" or "APR" of the backend for the narrow space under a chart. Other
/// languages use their one-letter form, as their short names would overlap.
String monthLabel(String month) {
  const names = [
    'jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', //
    'nov', 'dec',
  ];
  final index =
      month.length < 3 ? -1 : names.indexOf(month.substring(0, 3).toLowerCase());
  if (index < 0) return month;
  return appTexts.localeName == 'en'
      ? shortMonthName(index + 1)
      : DateFormat('LLLLL').format(DateTime(2000, index + 1));
}

String monthName(int month) => DateFormat('MMMM').format(DateTime(2000, month));

String shortMonthName(int month) =>
    DateFormat('MMM').format(DateTime(2000, month));
