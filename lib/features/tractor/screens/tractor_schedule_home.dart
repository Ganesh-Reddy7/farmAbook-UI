import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:farmabook/theme/app_colors.dart';

// ====================== MAIN SCREEN ======================
class TractorDashboard extends StatefulWidget {
  const TractorDashboard({super.key});

  @override
  State<TractorDashboard> createState() => _TractorDashboardState();
}

class _TractorDashboardState extends State<TractorDashboard>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  Map<String, dynamic>? activeTask;
  List<Map<String, dynamic>> upcomingTasks = [];
  Timer? _timer;
  Duration elapsed = Duration.zero;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    if (!mounted) return;
    setState(() => isLoading = true);

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;

    setState(() {
      activeTask = {
        "title": "Ploughing",
        "farmer": "Ramesh",
        "startTime": DateTime.now().subtract(const Duration(minutes: 20)),
        "status": "IN_PROGRESS",
      };

      upcomingTasks = [
        {"title": "Seeding", "farmer": "Suresh", "time": "4:00 PM"},
        {"title": "Harvesting", "farmer": "Mahesh", "time": "6:00 PM"},
      ];

      _startTimer();
      isLoading = false;
    });
  }

  void _startTimer() {
    final start = activeTask?["startTime"] as DateTime?;
    if (start == null) return;

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => elapsed = DateTime.now().difference(start));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final colors = AppColors.fromTheme(theme.brightness == Brightness.light);
    final textTheme = theme.textTheme;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: colors.card,
        title: Text(
          "Tractor Dashboard",
          style: textTheme.titleLarge?.copyWith(color: colors.text),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboard,
            color: colors.text,
          ),
        ],
      ),
      body: isLoading
          ? Center(
        child: CircularProgressIndicator(
          color: colors.primaryText,
        ),
      )
          : RefreshIndicator(
        color: colors.primaryText,
        onRefresh: _loadDashboard,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Active Task
              _SectionTitle(title: "Active Task", textTheme: textTheme),
              const SizedBox(height: 12),
              activeTask != null
                  ? ActiveTaskCard(
                elapsed: elapsed,
                task: activeTask!,
                onPause: () => _showActionDialog("Pause Task"),
                onEnd: () => _showActionDialog("End Task"),
                onCancel: () => _showActionDialog("Cancel Task"),
                colors: colors,
                textTheme: textTheme,
              )
                  : _EmptyState(
                icon: Icons.hourglass_empty,
                message: "No active task",
                colors: colors,
                textTheme: textTheme,
              ),
              const SizedBox(height: 24),

              // Today Summary
              _SectionTitle(title: "Today Summary", textTheme: textTheme),
              const SizedBox(height: 12),
              _SummaryRow(colors: colors, textTheme: textTheme),
              const SizedBox(height: 24),

              // Upcoming Tasks
              _SectionTitle(title: "Upcoming Tasks", textTheme: textTheme),
              const SizedBox(height: 12),
              upcomingTasks.isEmpty
                  ? _EmptyState(
                icon: Icons.calendar_today,
                message: "No upcoming tasks",
                colors: colors,
                textTheme: textTheme,
              )
                  : Column(
                children: upcomingTasks
                    .map((task) => _TaskCard(
                  task: task,
                  colors: colors,
                  textTheme: textTheme,
                ))
                    .toList(),
              ),
              const SizedBox(height: 24),

              // Quick Actions
              _SectionTitle(title: "Quick Actions", textTheme: textTheme),
              const SizedBox(height: 12),
              _QuickActions(colors: colors, textTheme: textTheme),
              const SizedBox(height: 24),

              // Tractor Status
              _SectionTitle(title: "Tractor Status", textTheme: textTheme),
              const SizedBox(height: 12),
              _InfoCard(
                icon: Icons.check_circle,
                text: "Active • Service in 10 days",
                color: colors.secondaryText,
                colors: colors,
                textTheme: textTheme,
              ),
              const SizedBox(height: 16),

              // Performance
              _SectionTitle(title: "Performance", textTheme: textTheme),
              const SizedBox(height: 12),
              _InfoCard(
                icon: Icons.monetization_on,
                text: "₹25,000 this week • ₹800/hr",
                color: colors.secondaryText,
                colors: colors,
                textTheme: textTheme,
              ),
              const SizedBox(height: 16),

              // Fuel
              _SectionTitle(title: "Fuel", textTheme: textTheme),
              const SizedBox(height: 12),
              _InfoCard(
                icon: Icons.local_gas_station,
                text: "18L today • ₹1800",
                color: colors.primaryText,
                colors: colors,
                textTheme: textTheme,
              ),
              const SizedBox(height: 16),

              // Alerts
              _SectionTitle(title: "Alerts", textTheme: textTheme),
              const SizedBox(height: 12),
              _InfoCard(
                icon: Icons.notification_important,
                text: "Upcoming job in 30 mins",
                color: colors.primaryText,
                colors: colors,
                textTheme: textTheme,
              ),
              const SizedBox(height: 16),

              // Recent Activity
              _SectionTitle(title: "Recent Activity", textTheme: textTheme),
              const SizedBox(height: 12),
              _InfoCard(
                icon: Icons.history,
                text: "Ploughing ₹2000",
                color: colors.text.withOpacity(0.5),
                colors: colors,
                textTheme: textTheme,
              ),
              const SizedBox(height: 8),
              _InfoCard(
                icon: Icons.history,
                text: "Seeding ₹1500",
                color: colors.text.withOpacity(0.5),
                colors: colors,
                textTheme: textTheme,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _showActionDialog(String action) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("$action Task"),
        content: Text("Are you sure you want to $action the current task?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("$action confirmed")),
              );
            },
            child: Text(action),
          ),
        ],
      ),
    );
  }
}

// ====================== WIDGETS ======================

// Section Title
class _SectionTitle extends StatelessWidget {
  final String title;
  final TextTheme textTheme;

  const _SectionTitle({
    required this.title,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

// Active Task Card
class ActiveTaskCard extends StatelessWidget {
  final Duration elapsed;
  final Map<String, dynamic> task;
  final VoidCallback? onPause;
  final VoidCallback? onEnd;
  final VoidCallback? onCancel;
  final AppColors colors;
  final TextTheme textTheme;

  const ActiveTaskCard({
    super.key,
    required this.elapsed,
    required this.task,
    this.onPause,
    this.onEnd,
    this.onCancel,
    required this.colors,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.primaryText,
            colors.primaryText.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colors.primaryText.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Task Title
          Text(
            task["title"] ?? "Unknown Task",
            style: textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          // Farmer Name
          Text(
            "Farmer: ${task["farmer"] ?? "N/A"}",
            style: textTheme.bodySmall?.copyWith(
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 16),

          // Timer
          SizedBox(
            height: 120,
            width: 120,
            child: CustomPaint(
              painter: _AnalogPainter(elapsed),
            ),
          ),
          const SizedBox(height: 8),

          // Elapsed Time Text
          Text(
            "${elapsed.inHours.toString().padLeft(2, '0')}:"
                "${(elapsed.inMinutes % 60).toString().padLeft(2, '0')}:"
                "${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}",
            style: textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // Action Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ActionBtn(
                text: "Pause",
                color: colors.secondaryText,
                onPressed: onPause,
                textTheme: textTheme,
              ),
              _ActionBtn(
                text: "End",
                color: Colors.white,
                textColor: colors.primaryText,
                onPressed: onEnd,
                textTheme: textTheme,
              ),
              _ActionBtn(
                text: "Cancel",
                color: colors.secondaryText,
                onPressed: onCancel,
                textTheme: textTheme,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Summary Row
class _SummaryRow extends StatelessWidget {
  final AppColors colors;
  final TextTheme textTheme;

  const _SummaryRow({
    required this.colors,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _MiniCard(
          value: "6h",
          label: "Hours",
          icon: Icons.access_time,
          color: colors.primaryText,
          textTheme: textTheme,
        ),
        _MiniCard(
          value: "₹4500",
          label: "Earnings",
          icon: Icons.monetization_on,
          color: colors.secondaryText,
          textTheme: textTheme,
        ),
        _MiniCard(
          value: "18L",
          label: "Fuel",
          icon: Icons.local_gas_station,
          color: colors.secondaryText,
          textTheme: textTheme,
        ),
        _MiniCard(
          value: "12",
          label: "Acres",
          icon: Icons.agriculture,
          color: colors.secondaryText,
          textTheme: textTheme,
        ),
      ],
    );
  }
}

// Mini Card
class _MiniCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  final TextTheme textTheme;

  const _MiniCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }
}

// Task Card
class _TaskCard extends StatelessWidget {
  final Map<String, dynamic> task;
  final AppColors colors;
  final TextTheme textTheme;

  const _TaskCard({
    required this.task,
    required this.colors,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colors.primaryText.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.agriculture, color: Colors.green),
        ),
        title: Text(
          task["title"] ?? "Unknown Task",
          style: textTheme.bodyLarge,
        ),
        subtitle: Text(
          "Farmer: ${task["farmer"] ?? "N/A"}",
          style: textTheme.bodySmall,
        ),
        trailing: Text(
          task["time"] ?? "N/A",
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: colors.primaryText,
          ),
        ),
      ),
    );
  }
}

// Quick Actions
class _QuickActions extends StatelessWidget {
  final AppColors colors;
  final TextTheme textTheme;

  const _QuickActions({
    required this.colors,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ActionIcon(
          icon: Icons.add,
          label: "Add",
          color: colors.primaryText,
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Add task tapped")),
          ),
          textTheme: textTheme,
        ),
        _ActionIcon(
          icon: Icons.play_arrow,
          label: "Start",
          color: colors.secondaryText,
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Start task tapped")),
          ),
          textTheme: textTheme,
        ),
        _ActionIcon(
          icon: Icons.calendar_today,
          label: "Schedules",
          color: colors.secondaryText,
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Schedules tapped")),
          ),
          textTheme: textTheme,
        ),
        _ActionIcon(
          icon: Icons.analytics,
          label: "Reports",
          color: colors.secondaryText,
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Reports tapped")),
          ),
          textTheme: textTheme,
        ),
      ],
    );
  }
}

// Info Card
class _InfoCard extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  final AppColors colors;
  final TextTheme textTheme;

  const _InfoCard({
    required this.text,
    required this.icon,
    required this.color,
    required this.colors,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

// Action Button
class _ActionBtn extends StatelessWidget {
  final String text;
  final Color color;
  final Color? textColor;
  final VoidCallback? onPressed;
  final TextTheme textTheme;

  const _ActionBtn({
    required this.text,
    required this.color,
    this.textColor,
    this.onPressed,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor ?? Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 2,
      ),
      child: Text(
        text,
        style: textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// Action Icon
class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final TextTheme textTheme;

  const _ActionIcon({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

// Empty State
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final AppColors colors;
  final TextTheme textTheme;

  const _EmptyState({
    required this.icon,
    required this.message,
    required this.colors,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: colors.text.withOpacity(0.5)),
          const SizedBox(height: 12),
          Text(
            message,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.text.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}

// Analog Painter
class _AnalogPainter extends CustomPainter {
  final Duration elapsed;

  _AnalogPainter(this.elapsed);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw outer circle
    final outerPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius, outerPaint);

    // Draw inner circle
    final innerPaint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius * 0.8, innerPaint);

    // Draw hour ticks
    for (int i = 0; i < 12; i++) {
      final angle = i * (pi / 6);
      final tickStart = Offset(
        center.dx + radius * 0.7 * cos(angle),
        center.dy + radius * 0.7 * sin(angle),
      );
      final tickEnd = Offset(
        center.dx + radius * 0.8 * cos(angle),
        center.dy + radius * 0.8 * sin(angle),
      );
      canvas.drawLine(
        tickStart,
        tickEnd,
        Paint()
          ..color = Colors.white.withOpacity(0.7)
          ..strokeWidth = 2,
      );
    }

    // Draw hour hand (for elapsed hours)
    final hours = elapsed.inHours % 12;
    final hourAngle = (hours * 30 + elapsed.inMinutes % 60 * 0.5) * pi / 180;
    final hourHandEnd = Offset(
      center.dx + radius * 0.4 * cos(hourAngle),
      center.dy + radius * 0.4 * sin(hourAngle),
    );
    canvas.drawLine(
      center,
      hourHandEnd,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 6,
    );

    // Draw minute hand (for elapsed minutes)
    final minutes = elapsed.inMinutes % 60;
    final minuteAngle = minutes * 6 * pi / 180;
    final minuteHandEnd = Offset(
      center.dx + radius * 0.6 * cos(minuteAngle),
      center.dy + radius * 0.6 * sin(minuteAngle),
    );
    canvas.drawLine(
      center,
      minuteHandEnd,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 4,
    );

    // Draw second hand (for elapsed seconds)
    final seconds = elapsed.inSeconds % 60;
    final secondAngle = seconds * 6 * pi / 180;
    final secondHandEnd = Offset(
      center.dx + radius * 0.8 * cos(secondAngle),
      center.dy + radius * 0.8 * sin(secondAngle),
    );
    canvas.drawLine(
      center,
      secondHandEnd,
      Paint()
        ..color = Colors.red
        ..strokeWidth = 2,
    );

    // Draw center dot
    canvas.drawCircle(
      center,
      4,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}