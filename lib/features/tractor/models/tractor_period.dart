import 'package:farmabook/core/utils/financial_year.dart';

const monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', //
  'August', 'September', 'October', 'November', 'December',
];

/// What a list shows: everything, one financial year or one month of it.
/// [year] is the year the financial year starts in, also for a month.
typedef TractorPeriod = ({String filter, int? year, int? month});

TractorPeriod currentTractorYear() =>
    (filter: 'yearly', year: financialYearOf(DateTime.now()), month: null);

/// January to March belong to the second calendar year of a financial year.
int calendarYearOf(int financialYear, int month) =>
    month >= DateTime.april ? financialYear : financialYear + 1;

/// "Returns for 2026-27", "Returns for January 2027" or "All Returns"
String periodTitle(String what, TractorPeriod period) =>
    switch (period.filter) {
      'monthly' => '$what for ${monthNames[period.month! - 1]} '
          '${calendarYearOf(period.year!, period.month!)}',
      'yearly' => '$what for ${financialYearLabel(period.year!)}',
      _ => 'All $what',
    };

/// Short label for chart axes: 2026 -> "26-27"
String shortYearLabel(int year) => financialYearLabel(year).substring(2);
