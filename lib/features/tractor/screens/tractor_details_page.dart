import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/features/tractor/widgets/monthly_tractor_charts.dart';
import 'package:flutter/material.dart';

import 'package:farmabook/theme/app_colors.dart';
import '../models/tractor_labels.dart';

class TractorDetailPage extends StatelessWidget {
  final Map<String, dynamic> tractor;

  const TractorDetailPage({super.key, required this.tractor});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness != Brightness.dark;
    final colors = AppColors.fromTheme(isDark);
    final double screenWidth = MediaQuery.of(context).size.width;

    final String model = (tractor['model'] ?? context.texts.unknownModel).toString();
    final String serial = (tractor['serialNumber'] ?? '-').toString();
    final String make = (tractor['make'] ?? 'N/A').toString();
    final String status = (tractor['status'] ?? 'Inactive').toString();

    double toDouble(dynamic value) => value == null ? 0.0 : double.tryParse(value.toString()) ?? 0.0;

    final double hp = toDouble(tractor['capacityHp']);
    final double expenses = toDouble(tractor['totalExpenses']);
    final double returns = toDouble(tractor['totalReturns']);
    final double fuel = toDouble(tractor['totalFuelLitres']);
    final double area = toDouble(tractor['totalAreaWorked']);
    final double profit = toDouble(tractor['netProfit']);

    double cardWidth = (screenWidth - 48) / 2;
    if (screenWidth < 350) cardWidth = (screenWidth - 40) / 2;

    return Scaffold(
      backgroundColor: colors.card,
      appBar: AppBar(
        title: Text("$model ($serial)",
            style: TextStyle(color: colors.primaryText, fontWeight: FontWeight.w600)),
        iconTheme: IconThemeData(color: colors.primaryText),
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.edit_rounded),
          //   onPressed: () {
          //     debugPrint('Edit button tapped for $model');
          //   },
          // ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.border),
                gradient: LinearGradient(
                  colors: isDark
                      ? [Colors.white.withOpacity(0.05), Colors.transparent]
                      : [Colors.black.withOpacity(0.02), Colors.transparent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.green.shade400, Colors.green.shade600],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.agriculture,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("$model ($serial)",
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: colors.primaryText)),
                        const SizedBox(height: 6),
                        Text(context.texts.makeAndPower(make, hp.toStringAsFixed(0)),
                            style:
                            TextStyle(color: colors.secondaryText, fontSize: 14)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text("${context.texts.statusLabel} ",
                                style: TextStyle(
                                    color: colors.secondaryText, fontSize: 14)),
                            Text(
                              tractorStatusLabel(status),
                              style: TextStyle(
                                  color: status == "Active"
                                      ? Colors.green
                                      : Colors.redAccent,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _metricCard(
                    context.texts.totalExpenses,
                    formatMoney(expenses),
                    Icons.money_off,
                    Colors.red,
                    isDark,
                    cardWidth,
                    colors.border),
                _metricCard(
                    context.texts.totalReturns,
                    formatMoney(returns),
                    Icons.attach_money,
                    Colors.green,
                    isDark,
                    cardWidth,
                    colors.border),
                _metricCard(
                    context.texts.fuelUsed,
                    context.texts.litresValue(formatNumber(fuel)),
                    Icons.local_gas_station,
                    Colors.orange,
                    isDark,
                    cardWidth,
                    colors.border),
                _metricCard(
                    context.texts.areaWorked,
                    context.texts.acresValue(formatNumber(area)),
                    Icons.terrain,
                    Colors.blue,
                    isDark,
                    cardWidth,
                    colors.border),
                _metricCard(
                    context.texts.netProfit,
                    formatMoney(profit),
                    Icons.trending_up,
                    profit >= 0 ? Colors.green : Colors.red,
                    isDark,
                    cardWidth,
                    colors.border),
              ],
            ),
            const SizedBox(height: 28),
            MonthlyTractorCharts(tractorId: tractor['tractorId']),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _metricCard(String title, String value, IconData icon, Color color, bool isDark, double width, Color borderColor) {
    final Color textColor = isDark ? Colors.white : Colors.black87;
    final Color overlay = isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.03);

    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
          gradient: LinearGradient(
            colors: [overlay, Colors.transparent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: textColor)),
            const SizedBox(height: 3),
            Text(title,
                style:
                TextStyle(fontSize: 12.5, color: textColor.withOpacity(0.7))),
          ],
        ),
      ),
    );
  }
}