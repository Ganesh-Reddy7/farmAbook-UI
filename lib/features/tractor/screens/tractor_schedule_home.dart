import 'dart:async';
import 'dart:math';

import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/features/tractor/models/expense.dart';
import 'package:farmabook/features/tractor/models/tractor_job.dart';
import 'package:farmabook/features/tractor/models/tractor_period.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:farmabook/features/tractor/screens/add_job.dart';
import 'package:farmabook/features/tractor/widgets/tractor_async.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/tractor_labels.dart';

const TractorPeriod _allTime = (filter: 'all', year: null, month: null);

/// Asks first, then moves [job] to [status].
Future<void> _changeJob(BuildContext context, WidgetRef ref, TractorJob job,
    JobStatus status) async {
  final texts = context.texts;
  final (question, action) = switch (status) {
    JobStatus.running => (texts.startJobQ, texts.startJob),
    JobStatus.completed => (texts.endJobQ, texts.endJob),
    _ => (texts.cancelJobQ, texts.cancelJob),
  };
  final sure = await confirm(
    context,
    title: question,
    message: texts.jobFor(job.type, job.client),
    confirmLabel: action,
    cancelLabel: status == JobStatus.cancelled ? texts.keepJob : null,
  );
  if (!sure || !context.mounted) return;
  try {
    await ref.read(tractorServiceProvider).setJobStatus(job.id, status);
    if (!context.mounted) return;
    refreshTractor(ref);
    showMessage(context, texts.jobNow(status.label(texts).toLowerCase()));
  } catch (e) {
    if (context.mounted) showMessage(context, apiErrorText(e));
  }
}

/// Jobs to do now and next, with today's and this week's figures.
class TractorDashboard extends ConsumerWidget {
  const TractorDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final jobs = ref.watch(tractorJobsProvider);
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: colors.card,
        iconTheme: IconThemeData(color: colors.text),
        title:
            Text(context.texts.tractorDashboard, style: TextStyle(color: colors.text)),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: context.texts.refresh,
            icon: const Icon(Icons.refresh),
            onPressed: () => refreshTractor(ref),
          ),
        ],
      ),
      body: TractorRefresh(
        waitFor: [
          tractorJobsProvider.future,
          tractorReturnsProvider(_allTime).future,
          tractorExpensesProvider(_allTime).future,
          tractorListProvider.future,
        ],
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Title(context.texts.activeTask),
            TractorAsync(value: jobs, builder: (jobs) => _active(ref, jobs)),
            _Title(context.texts.todaySummary),
            _WorkFigures(builder: (work) => _SummaryRow(work: work)),
            _Title(context.texts.upcomingTasks),
            TractorAsync(value: jobs, builder: _upcoming),
            _Title(context.texts.quickActions),
            _QuickActions(next: _pending(jobs.valueOrNull ?? []).firstOrNull),
            _Title(context.texts.tractorStatus),
            TractorAsync(
              value: ref.watch(tractorListProvider),
              builder: (tractors) => Column(children: [
                if (tractors.isEmpty)
                  _InfoCard(
                      icon: Icons.agriculture, text: context.texts.noTractorsYet),
                for (final t in tractors)
                  _InfoCard(
                    icon: t['status'] == 'Active'
                        ? Icons.check_circle
                        : Icons.pause_circle,
                    color: t['status'] == 'Active'
                        ? Colors.green
                        : Colors.orange,
                    text: '${t['model']} • ${tractorStatusLabel(t['status'])}',
                  ),
              ]),
            ),
            _Title(context.texts.performance),
            _WorkFigures(
              builder: (work) => _InfoCard(
                icon: Icons.currency_rupee,
                text: [
                  context.texts.earnedInWeek(formatMoney(work.weekEarned)),
                  if (work.weekHours > 0)
                    context.texts.perHour(formatMoney(
                        (work.weekEarned / work.weekHours).round())),
                ].join(' • '),
              ),
            ),
            _Title(context.texts.fuel),
            _WorkFigures(
              builder: (work) => _InfoCard(
                icon: Icons.local_gas_station,
                color: Colors.orange,
                text: '${context.texts.fuelToday(formatNumber(work.fuelLitres))}'
                    ' • ${formatMoney(work.fuelCost)}',
              ),
            ),
            _Title(context.texts.recentActivity),
            _WorkFigures(
              builder: (work) => Column(children: [
                if (work.recent.isEmpty)
                  _InfoCard(icon: Icons.history, text: context.texts.noWorkYet),
                for (final a in work.recent)
                  _InfoCard(
                    icon: Icons.history,
                    text: '${clientLabel(a['clientName'] ?? context.texts.unknownClient)}'
                        ' • ${formatMoney(a['amountEarned'] ?? 0)}'
                        ' • ${formatDate(DateTime.parse(a['activityDate']))}',
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  static Iterable<TractorJob> _pending(List<TractorJob> jobs) =>
      jobs.where((job) => job.status == JobStatus.pending);

  Widget _active(WidgetRef ref, List<TractorJob> jobs) {
    final running = jobs.where((job) => job.status == JobStatus.running);
    if (running.isEmpty) {
      return _EmptyState(
          icon: Icons.hourglass_empty, message: appTexts.noActiveTask);
    }
    return Column(children: [
      for (final job in running) ActiveTaskCard(key: ValueKey(job.id), job: job),
    ]);
  }

  Widget _upcoming(List<TractorJob> jobs) {
    final pending = _pending(jobs);
    if (pending.isEmpty) {
      return _EmptyState(
          icon: Icons.calendar_today, message: appTexts.noUpcomingTasks);
    }
    return Column(
        children: [for (final job in pending.take(5)) _TaskCard(job: job)]);
  }
}

/// Every job with its status, newest first.
class AllJobsPage extends ConsumerWidget {
  const AllJobsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: colors.card,
        iconTheme: IconThemeData(color: colors.text),
        title: Text(context.texts.schedules, style: TextStyle(color: colors.text)),
        centerTitle: true,
      ),
      body: TractorRefresh(
        waitFor: [tractorJobsProvider.future],
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            TractorAsync(
              value: ref.watch(tractorJobsProvider),
              builder: (jobs) => jobs.isEmpty
                  ? _EmptyState(
                      icon: Icons.calendar_today, message: context.texts.noJobsYet)
                  : Column(children: [
                      for (final job in jobs.reversed)
                        _TaskCard(job: job, showStatus: true),
                    ]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figures worked out from the returns and expenses.
class _Work {
  _Work(JsonRow returns, List<Expense> expenses) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = DateTime(now.year, now.month, now.day - 6);
    final activities = List<JsonRow>.from(returns['activities'] ?? [])
      ..sort((a, b) =>
          '${b['activityDate']}'.compareTo('${a['activityDate']}'));
    recent = activities.take(3).toList();
    for (final a in activities) {
      final date = DateTime.parse(a['activityDate']);
      final earned = (a['amountEarned'] as num? ?? 0).toDouble();
      final worked = _hours(a['startTime'], a['endTime']);
      if (!date.isBefore(weekStart) && !date.isAfter(today)) {
        weekEarned += earned;
        weekHours += worked;
      }
      if (date == today) {
        hours += worked;
        this.earned += earned;
        acres += (a['acresWorked'] as num? ?? 0).toDouble();
      }
    }
    for (final e in expenses) {
      if (DateUtils.isSameDay(e.expenseDate, today) &&
          e.type.toLowerCase() == 'fuel') {
        fuelLitres += e.litres;
        fuelCost += e.cost;
      }
    }
  }

  late final List<JsonRow> recent;
  double hours = 0, earned = 0, acres = 0;
  double fuelLitres = 0, fuelCost = 0;
  double weekEarned = 0, weekHours = 0;

  /// Hours between two "09:30:00" times; work may run past midnight.
  static double _hours(String? start, String? end) {
    double? parse(String? time) {
      final parts = time?.split(':').map(int.tryParse).toList();
      if (parts == null || parts.length < 2 || parts.contains(null)) {
        return null;
      }
      return parts[0]! + parts[1]! / 60;
    }

    final from = parse(start), to = parse(end);
    if (from == null || to == null) return 0;
    return to >= from ? to - from : to - from + 24;
  }
}

class _WorkFigures extends ConsumerWidget {
  const _WorkFigures({required this.builder});

  final Widget Function(_Work) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => TractorAsync(
        value: ref.watch(tractorReturnsProvider(_allTime)),
        builder: (returns) => TractorAsync(
          value: ref.watch(tractorExpensesProvider(_allTime)),
          builder: (expenses) => builder(_Work(returns, expenses)),
        ),
      );
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 12),
        child: Text(text,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: appColorsOf(context).text)),
      );
}

/// A running job with a clock counting since it was started.
class ActiveTaskCard extends ConsumerStatefulWidget {
  const ActiveTaskCard({super.key, required this.job});

  final TractorJob job;

  @override
  ConsumerState<ActiveTaskCard> createState() => _ActiveTaskCardState();
}

class _ActiveTaskCardState extends ConsumerState<ActiveTaskCard> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
        const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final startedAt = job.startedAt;
    final elapsed = startedAt == null
        ? Duration.zero
        : DateTime.now().difference(startedAt);
    String two(int value) => value.toString().padLeft(2, '0');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade800, Colors.green.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: [
        Text(job.type,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(context.texts.clientValue(job.client),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 12)),
        if (startedAt != null) ...[
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            width: 120,
            child: CustomPaint(painter: _AnalogPainter(elapsed)),
          ),
          const SizedBox(height: 8),
          Text(
              '${two(elapsed.inHours)}:${two(elapsed.inMinutes % 60)}:'
              '${two(elapsed.inSeconds % 60)}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold)),
        ],
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _button(context.texts.end, Colors.white, Colors.green.shade800,
              () => _changeJob(context, ref, job, JobStatus.completed)),
          _button(
              context.texts.cancelRunningJob,
              Colors.green.shade900,
              Colors.white,
              () => _changeJob(
                  context, ref, job, JobStatus.cancelled)),
        ]),
      ]),
    );
  }

  Widget _button(
          String text, Color color, Color textColor, VoidCallback onPressed) =>
      ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
      );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.work});

  final _Work work;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final (value, label, icon) in [
        (context.texts.hoursValue(formatNumber(work.hours)), context.texts.hours, Icons.access_time),
        (formatMoney(work.earned), context.texts.earnings, Icons.currency_rupee),
        (
          context.texts.litresValue(formatNumber(work.fuelLitres)),
          context.texts.fuel,
          Icons.local_gas_station
        ),
        (formatNumber(work.acres), context.texts.acres, Icons.agriculture),
      ])
        Expanded(
          child: Column(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colors.text.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: colors.text, size: 20),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value,
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: colors.text)),
            ),
            Text(label,
                style: TextStyle(fontSize: 12, color: colors.secondaryText)),
          ]),
        ),
    ]);
  }
}

class _TaskCard extends ConsumerWidget {
  const _TaskCard({required this.job, this.showStatus = false});

  final TractorJob job;
  final bool showStatus;

  Future<void> _choose(BuildContext context, WidgetRef ref) async {
    final colors = appColorsOf(context);
    final pending = job.status == JobStatus.pending;
    final next = await showModalBottomSheet<JobStatus>(
      context: context,
      backgroundColor: colors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 16),
          Text(context.texts.jobFor(job.type, job.client),
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colors.text)),
          const SizedBox(height: 4),
          Text(
              context.texts.acresAndCost(
                  formatNumber(job.acres), formatMoney(job.expectedCost)),
              style: TextStyle(color: colors.secondaryText)),
          const SizedBox(height: 12),
          ListTile(
            leading: Icon(pending ? Icons.play_arrow : Icons.check,
                color: Colors.green),
            title: Text(pending ? context.texts.startJob : context.texts.endJob),
            textColor: colors.text,
            onTap: () => Navigator.pop(
                sheet, pending ? JobStatus.running : JobStatus.completed),
          ),
          ListTile(
            leading: const Icon(Icons.close, color: Colors.redAccent),
            title: Text(context.texts.cancelJob),
            textColor: colors.text,
            onTap: () => Navigator.pop(sheet, JobStatus.cancelled),
          ),
        ]),
      ),
    );
    if (next == null || !context.mounted) return;
    await _changeJob(context, ref, job, next);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final when = job.when;
    final open =
        job.status == JobStatus.pending || job.status == JobStatus.running;
    return Card(
      color: colors.card,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.border),
      ),
      child: ListTile(
        onTap: open ? () => _choose(context, ref) : null,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.green.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.agriculture, color: Colors.green),
        ),
        title: Text(job.type, style: TextStyle(color: colors.text)),
        subtitle: Text(
            showStatus
                ? '${job.client} • ${job.status.label(context.texts)}'
                : context.texts.clientValue(job.client),
            style: TextStyle(color: colors.secondaryText)),
        trailing: when == null
            ? null
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(DateFormat('h:mm a').format(when),
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: colors.text)),
                  Text(
                      DateUtils.isSameDay(when, DateTime.now())
                          ? context.texts.today
                          : formatDate(when),
                      style: TextStyle(
                          fontSize: 11, color: colors.secondaryText)),
                ],
              ),
      ),
    );
  }
}

class _QuickActions extends ConsumerWidget {
  const _QuickActions({required this.next});

  /// The job that "Start" begins.
  final TractorJob? next;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = appColorsOf(context);
    final job = next;
    return Row(children: [
      for (final (icon, label, onTap) in [
        (
          Icons.add,
          context.texts.add,
          () => Navigator.of(context)
              .push(SlideFromRightRoute(page: const AddJobPage()))
        ),
        (
          Icons.play_arrow,
          context.texts.start,
          () => job == null
              ? showMessage(context, context.texts.noPlannedJob)
              : _changeJob(context, ref, job, JobStatus.running)
        ),
        (
          Icons.calendar_today,
          context.texts.schedules,
          () => Navigator.of(context)
              .push(SlideFromRightRoute(page: const AllJobsPage()))
        ),
        // The charts are on the Tractor tab, just below this page
        (Icons.analytics, context.texts.reports, () => Navigator.of(context).pop()),
      ])
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Column(children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.green, size: 24),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label,
                    style: TextStyle(fontSize: 12, color: colors.text)),
              ),
            ]),
          ),
        ),
    ]);
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Row(children: [
        Icon(icon, color: color ?? colors.secondaryText, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: TextStyle(color: colors.text))),
      ]),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(children: [
        Icon(icon, size: 48, color: colors.secondaryText),
        const SizedBox(height: 12),
        Text(message, style: TextStyle(color: colors.secondaryText)),
      ]),
    );
  }
}

/// Clock face showing the elapsed time.
class _AnalogPainter extends CustomPainter {
  _AnalogPainter(this.elapsed);

  final Duration elapsed;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    // Turns are clockwise from the top
    Offset at(double turns, double length) {
      final angle = turns * 2 * pi - pi / 2;
      return center + Offset(cos(angle), sin(angle)) * (radius * length);
    }

    Paint line(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    canvas.drawCircle(center, radius, line(Colors.white30, 4));
    canvas.drawCircle(center, radius * 0.8, line(Colors.white54, 2));
    for (var hour = 0; hour < 12; hour++) {
      canvas.drawLine(
          at(hour / 12, 0.7), at(hour / 12, 0.8), line(Colors.white70, 2));
    }
    final seconds = elapsed.inSeconds;
    canvas.drawLine(center, at(seconds / 43200, 0.4), line(Colors.white, 6));
    canvas.drawLine(center, at(seconds / 3600, 0.6), line(Colors.white, 4));
    canvas.drawLine(center, at(seconds / 60, 0.8), line(Colors.red, 2));
    canvas.drawCircle(center, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_AnalogPainter old) => old.elapsed != elapsed;
}
