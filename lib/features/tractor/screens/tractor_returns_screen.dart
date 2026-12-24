import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/tractor/models/tractor_period.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:farmabook/features/tractor/screens/add_close_payment.dart';
import 'package:farmabook/features/tractor/screens/add_return.dart';
import 'package:farmabook/features/tractor/screens/client_list.dart';
import 'package:farmabook/features/tractor/widgets/month_groups.dart';
import 'package:farmabook/features/tractor/widgets/period_filter_sheet.dart';
import 'package:farmabook/features/tractor/widgets/tractor_async.dart';
import 'package:farmabook/features/tractor/widgets/tractor_info_card.dart';
import 'package:farmabook/utils/formatIndianNumber.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:farmabook/widgets/barChart.dart';
import 'package:farmabook/widgets/no_data_widget.dart';
import 'package:farmabook/widgets/sectionTitle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tractor_labels.dart';

enum _Sort {
  none(Icons.swap_vert),
  lowToHigh(Icons.arrow_downward),
  highToLow(Icons.arrow_upward);

  const _Sort(this.icon);

  final IconData icon;
}

class TractorReturnsScreen extends ConsumerStatefulWidget {
  const TractorReturnsScreen({super.key});

  @override
  ConsumerState<TractorReturnsScreen> createState() =>
      _TractorReturnsScreenState();
}

class _TractorReturnsScreenState extends ConsumerState<TractorReturnsScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  Map<String, String> get _tabs => {
    'ALL': context.texts.all,
    'PENDING': context.texts.pending,
    'PARTIALLY_PAID': context.texts.partiallyPaid,
    'PAID': context.texts.paid,
  };

  TractorPeriod _period = currentTractorYear();
  String _status = 'ALL';
  _Sort _sort = _Sort.none;

  bool get _isDark => Theme.of(context).brightness != Brightness.dark;

  Future<void> _filter() async {
    final period = await showPeriodFilterSheet(context,
        title: context.texts.filterReturns, period: _period);
    if (period != null && mounted) setState(() => _period = period);
  }

  Future<void> _chooseSort() async {
    final colors = appColorsOf(context);
    final sort = await showModalBottomSheet<_Sort>(
      context: context,
      backgroundColor: colors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 16),
          Text(context.texts.sortByAmount,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colors.text)),
          const SizedBox(height: 20),
          for (final (sort, icon, label) in [
            (_Sort.lowToHigh, Icons.arrow_downward, context.texts.lowToHigh),
            (_Sort.highToLow, Icons.arrow_upward, context.texts.highToLow),
            (_Sort.none, Icons.close, context.texts.clearSort),
          ])
            ListTile(
              leading: Icon(icon, color: colors.text),
              title: Text(label),
              textColor: colors.text,
              onTap: () => Navigator.pop(sheet, sort),
            ),
        ]),
      ),
    );
    if (sort != null && mounted) setState(() => _sort = sort);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colors = appColorsOf(context);
    return Scaffold(
      backgroundColor: colors.card,
      body: TractorRefresh(
        waitFor: [
          tractorYearlyReturnsProvider.future,
          tractorReturnsProvider(_period).future,
        ],
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 160),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            TractorAsync(
              value: ref.watch(tractorYearlyReturnsProvider),
              builder: _charts,
            ),
            const SizedBox(height: 6),
            Divider(color: colors.divider),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: SectionTitle(
                    title: periodTitle(context.texts.returns, _period), isDark: _isDark),
              ),
              IconButton(
                onPressed: _chooseSort,
                icon: Icon(_sort.icon),
                color: colors.text,
                tooltip: context.texts.sort,
              ),
              IconButton(
                onPressed: _filter,
                icon: const Icon(Icons.filter_list),
                color: colors.text,
                tooltip: context.texts.filter,
              ),
            ]),
            const SizedBox(height: 12),
            TractorAsync(
              value: ref.watch(tractorReturnsProvider(_period)),
              builder: _list,
            ),
          ]),
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'viewClients',
            tooltip: context.texts.clients,
            backgroundColor: Colors.blueGrey,
            onPressed: () => Navigator.of(context)
                .push(SlideFromRightRoute(page: const ViewClientsPage())),
            child: const Icon(Icons.people, color: Colors.white),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'addReturn',
            tooltip: context.texts.addReturn,
            backgroundColor: Colors.green,
            onPressed: () => Navigator.of(context)
                .push(SlideFromRightRoute(page: const AddReturnPage())),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _charts(List<JsonRow> rows) {
    final colors = appColorsOf(context);
    final JsonRow year = rows.isEmpty ? {} : rows.last;
    final List months = year['monthlyActivities'] ?? [];
    List<double> monthly(String key) =>
        [for (final m in months) (m[key] as num).toDouble()];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle(title: context.texts.yearlyReturns, isDark: _isDark),
      const SizedBox(height: 12),
      CommonBarChart(
        isDark: _isDark,
        chartBg: colors.card,
        labels: [for (final r in rows) shortYearLabel(r['year'])],
        values: [
          for (final r in rows) (r['totalYearAmount'] as num).toDouble()
        ],
        legend1: context.texts.totalReturns,
        barColor: Colors.blueAccent,
        barWidth: 20,
      ),
      Divider(color: colors.divider),
      const SizedBox(height: 12),
      SectionTitle(title: context.texts.monthlyReturns, isDark: _isDark),
      const SizedBox(height: 12),
      CommonBarChart(
        isDark: _isDark,
        chartBg: colors.card,
        labels: [for (final m in months) monthLabel('${m['month']}')],
        values: monthly('total'),
        values2: monthly('received'),
        legend1: context.texts.calcTotalAmount,
        legend2: context.texts.amountReceivedLabel,
        barColor: Colors.blue,
        barColor2: Colors.green,
        barWidth: 8,
      ),
      const SizedBox(height: 16),
      Divider(color: colors.divider),
      SectionTitle(
          title: context.texts.returnsSummary(
              financialYearLabel(financialYearOf(DateTime.now()))),
          isDark: _isDark),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: _isDark ? Colors.white24 : Colors.black12, width: 1.2),
          ),
          child: Row(spacing: 12, children: [
            for (final (label, key, icon, color) in [
              (
                context.texts.total,
                'totalYearAmount',
                Icons.account_balance,
                Colors.blueAccent
              ),
              (
                context.texts.received,
                'totalYearReceived',
                Icons.currency_rupee,
                Colors.orange
              ),
              (
                context.texts.balance,
                'totalYearRemaining',
                Icons.balance,
                Colors.redAccent
              ),
              (context.texts.acres, 'totalYearAcres', Icons.landscape, Colors.green),
            ])
              Expanded(
                child: InfoCard(
                  icon: icon,
                  iconColor: color,
                  backgroundColor: color.withValues(alpha: 0.2),
                  label: label,
                  value: _summaryValue(key, year[key]),
                  textColor: colors.text,
                ),
              ),
          ]),
        ),
      ),
    ]);
  }

  String _summaryValue(String key, Object? value) {
    final number = value is num ? value : 0;
    return key == 'totalYearAcres'
        ? formatNumber(number)
        : '₹${NumberUtils.formatIndianNumber(number)}';
  }

  Widget _list(JsonRow data) {
    final List<JsonRow> all = List<JsonRow>.from(data['activities'] ?? []);
    List<JsonRow> withStatus(String status) => status == 'ALL'
        ? [...all]
        : all.where((a) => a['paymentStatus'] == status).toList();

    final shown = withStatus(_status);
    num amount(JsonRow a) => a['amountEarned'] ?? 0;
    shown.sort((a, b) => switch (_sort) {
          _Sort.none => '${b['activityDate']}'.compareTo('${a['activityDate']}'),
          _Sort.lowToHigh => amount(a).compareTo(amount(b)),
          _Sort.highToLow => amount(b).compareTo(amount(a)),
        });
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final MapEntry(:key, :value) in _tabs.entries)
            _statusTab(key, value, withStatus(key).length),
        ]),
      ),
      if (shown.isEmpty)
        NoDataWidget(
            message: context.texts.noReturnsForFilter, isDark: _isDark)
      else
        MonthGroups(
          items: shown,
          dateOf: (a) => DateTime.parse(a['activityDate']),
          itemBuilder: (a) => _ReturnListItem(activity: a),
        ),
    ]);
  }

  Widget _statusTab(String status, String label, int count) {
    final colors = appColorsOf(context);
    final active = _status == status;
    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        onTap: () => setState(() => _status = status),
        child: Container(
          margin: const EdgeInsets.only(right: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: active ? Colors.green.shade700 : colors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: active ? Colors.green.shade700 : colors.divider),
          ),
          child: Row(children: [
            Text(label,
                style: TextStyle(
                    color: active ? Colors.white : colors.text,
                    fontWeight: active ? FontWeight.bold : FontWeight.w600)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: active
                    ? Colors.white24
                    : colors.text.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('$count',
                  style: TextStyle(
                      color: active ? Colors.white : colors.text,
                      fontWeight: FontWeight.bold,
                      fontSize: 12)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _ReturnListItem extends StatelessWidget {
  const _ReturnListItem({required this.activity});

  final JsonRow activity;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final String status = activity['paymentStatus'] ?? '';
    final statusColor = switch (status) {
      'PENDING' => Colors.redAccent,
      'PARTIALLY_PAID' => Colors.orange,
      'PAID' => Colors.green,
      _ => Colors.blueGrey,
    };
    final acres = (activity['acresWorked'] as num? ?? 0).toDouble();
    final earned = (activity['amountEarned'] as num? ?? 0).toDouble();
    final date = DateTime.parse(activity['activityDate']);
    final String name = activity['clientName'] ?? context.texts.unknownClient;
    return Column(children: [
      Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.of(context).push(SlideFromRightRoute(
            page: PaymentDetailsPage(
              activityId: activity['id'],
              title: name,
              totalAmount: earned,
              amountReceived: (activity['amountPaid'] as num? ?? 0).toDouble(),
              date: formatDate(date),
              acres: acres,
            ),
          )),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: colors.divider.withValues(alpha: 0.2), width: 0.5),
            ),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(clientLabel(name),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 16,
                              color: colors.text,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('${formatDate(date)} • '
                          '${context.texts.acresValue(formatNumber(acres))}',
                          style: TextStyle(
                              fontSize: 12,
                              color: colors.text.withValues(alpha: 0.6))),
                    ]),
              ),
              const SizedBox(width: 16),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(formatMoney(earned),
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: colors.text)),
                const SizedBox(height: 4),
                Row(children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                        color: statusColor, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(paymentStatusLabel(status),
                      style: TextStyle(
                          fontSize: 10,
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2)),
                ]),
              ]),
            ]),
          ),
        ),
      ),
      Divider(color: colors.divider.withValues(alpha: 0.4), height: 1),
    ]);
  }
}
