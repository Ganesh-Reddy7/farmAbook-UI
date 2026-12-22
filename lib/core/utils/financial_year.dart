/// The farming and financial year runs from April to March, as in the backend.
/// It is identified by the year it starts in: 2026 means April 2026 to March 2027.
int financialYearOf(DateTime date) =>
    date.month >= DateTime.april ? date.year : date.year - 1;

/// 2026 -> "2026-27"
String financialYearLabel(int startYear) =>
    '$startYear-${((startYear + 1) % 100).toString().padLeft(2, '0')}';
