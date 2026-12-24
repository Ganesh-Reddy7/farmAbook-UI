import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:farmabook/features/tractor/widgets/tractor_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:farmabook/theme/app_colors.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:farmabook/widgets/no_data_widget.dart';
import 'package:farmabook/features/tractor/screens/add_close_payment.dart';
import 'package:farmabook/features/tractor/screens/add_return.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/tractor_labels.dart';

class ClientDetailsPage extends ConsumerStatefulWidget {
  final int clientId;
  final String clientName;

  /// Missing for "Others", which stands for unsaved clients.
  final String? phone;

  const ClientDetailsPage({
    Key? key,
    required this.clientId,
    required this.clientName,
    this.phone,
  }) : super(key: key);

  @override
  ConsumerState<ClientDetailsPage> createState() => _ClientDetailsPageState();
}

class _ClientDetailsPageState extends ConsumerState<ClientDetailsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  bool isExpanded = false;

  /// Digits only, or null when there is no number to call.
  String? get _phone {
    final digits = widget.phone?.replaceAll(RegExp(r'\D'), '') ?? '';
    return digits.isEmpty ? null : digits;
  }

  /// WhatsApp needs the country code: Indian numbers get 91.
  String get _whatsAppNumber {
    final digits = _phone!.replaceFirst(RegExp(r'^0+'), '');
    return digits.length == 10 ? '91$digits' : digits;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _callClient() async {
    final Uri uri = Uri(scheme: 'tel', path: widget.phone);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication, // REQUIRED
      );

      if (!launched) throw Exception("Launch failed");

    } catch (e) {
      log("Call error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.texts.callFailed), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _sendSMS() async {
    final Uri uri = Uri(
      scheme: 'sms',
      path: widget.phone,
    );

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) throw Exception("SMS launch failed");
    } catch (e) {
      log("SMS error: $e");
      _showError();
    }
  }

  Future<void> _openWhatsApp() async {
    final message = Uri.encodeComponent(
        context.texts.helloClient(widget.clientName));
    final url = Uri.parse("https://wa.me/$_whatsAppNumber?text=$message");

    try {
      final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!launched) throw Exception("Failed");
    } catch (e) {
      log("WhatsApp error: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.texts.whatsAppNotOpened), backgroundColor: Colors.red),
      );
    }
  }

  void _showError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.texts.appFailed),
        backgroundColor: Colors.red,
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness != Brightness.dark;
    final colors = AppColors.fromTheme(isDark);

    return Scaffold(
      backgroundColor: colors.card,
      appBar: AppBar(
        backgroundColor: colors.card,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          clientLabel(widget.clientName),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: colors.text,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: colors.text),
            onPressed: () => refreshTractor(ref),
          ),
        ],
      ),

      body: TractorAsync(
        value: ref.watch(tractorClientActivitiesProvider(widget.clientId)),
        builder: (data) => _content(data, colors, isDark),
      ),
      // ------------------ TWO FLOATING BUTTONS ------------------
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // --- EXPANDED ACTIONS ---
          if (isExpanded && _phone != null) ...[
            // WhatsApp
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: FloatingActionButton(
                heroTag: "whatsappBtn",
                mini: true,
                backgroundColor: Colors.green.shade800,
                onPressed: _openWhatsApp,
                child: const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.white),
              ),
            ),

            // Call
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: FloatingActionButton(
                heroTag: "callBtn",
                mini: true,
                backgroundColor: Colors.green.shade700,
                onPressed: _callClient,
                child: const Icon(Icons.call, color: Colors.white),
              ),
            ),

            // SMS
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: FloatingActionButton(
                heroTag: "smsBtn",
                mini: true,
                backgroundColor: Colors.blue.shade700,
                onPressed: _sendSMS,
                child: const Icon(Icons.message, color: Colors.white),
              ),
            ),
          ],

          if (_phone != null)
          FloatingActionButton(
            heroTag: "expandBtn",
            backgroundColor: Colors.green.shade900,
            onPressed: () {
              setState(() => isExpanded = !isExpanded);
            },
            child: Icon(
              isExpanded ? Icons.close : Icons.perm_phone_msg, // main icon
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),

          FloatingActionButton(
            heroTag: "addBtn",
            backgroundColor: Colors.green,
            onPressed: () {
              Navigator.of(context).push(
                SlideFromRightRoute(
                  page: AddReturnPage(
                    clientId: widget.clientId,
                    clientName: widget.clientName,
                  ),
                ),
              );
            },
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),

    );
  }

  Widget _content(JsonRow data, AppColors colors, bool isDark) {
    double number(String key) => (data[key] as num? ?? 0).toDouble();
    final totalEarned = number("totalAmountToBeReceived");
    final totalReceived = number("totalEarned");
    final totalBalance = number("totalAmountRemaining");
    final totalAcres = number("totalAcres");
    final status = data["statusWise"] ?? {};
    List<JsonRow> withStatus(String key) => List<JsonRow>.from(status[key] ?? [])
      ..sort((a, b) =>
          "${b["activityDate"]}".compareTo("${a["activityDate"]}"));
    final active = withStatus("PENDING");
    final partial = withStatus("PARTIALLY_PAID");
    final completed = withStatus("PAID");
    return Column(
        children: [
          const SizedBox(height: 10),

          // ---------- TOP STATS ----------
          Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoCard(context.texts.total, formatMoney(totalEarned), Colors.orange.shade700, colors),
                _buildInfoCard(context.texts.earned, formatMoney(totalReceived), Colors.green.shade700, colors),
                _buildInfoCard(context.texts.balance, formatMoney(totalBalance), Colors.red.shade700, colors),
                _buildInfoCard(context.texts.acres, formatNumber(totalAcres), Colors.blue.shade700, colors),
              ],
            ),
          ),

          // ---------- Tabs ----------
          TabBar(
            controller: _tabController,
            indicatorColor: Colors.green.shade700,
            labelColor: Colors.green.shade700,
            unselectedLabelColor: colors.text.withOpacity(0.6),
            tabs: [
              Tab(child: FittedBox(child: Text(context.texts.clientWorkActive))),
              Tab(child: FittedBox(child: Text(context.texts.partiallyPaid))),
              Tab(child: FittedBox(child: Text(context.texts.clientWorkCompleted))),
            ],
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPaymentList(active, colors , isDark),
                _buildPaymentList(partial, colors ,isDark),
                _buildPaymentList(completed, colors , isDark),
              ],
            ),
          ),
        ],
      );
  }

  // -------------------- Payment List --------------------
  Widget _buildPaymentList(List<Map<String, dynamic>> list, AppColors colors , bool isDark) {
    final refresh = [tractorClientActivitiesProvider(widget.clientId).future];
    if (list.isEmpty) {
      return TractorRefresh(
        waitFor: refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            NoDataWidget(message: context.texts.noRecords, isDark: isDark),
          ],
        ),
      );
    }

    return TractorRefresh(waitFor: refresh, child: ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 160),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, index) {
        final item = list[index];
        final statusData = _getStatusIcon(item["paymentStatus"] ?? "");

        return InkWell(
          onTap: () {
            Navigator.of(context).push(
              SlideFromRightRoute(
                page: PaymentDetailsPage(
                  activityId: item["id"],
                  title: item["notes"] ?? context.texts.work,
                  totalAmount: (item["amountEarned"] ?? 0).toDouble(),
                  amountReceived: (item["amountPaid"] ?? 0).toDouble(),
                  date: formatDate(DateTime.parse(item["activityDate"])),
                  acres: (item["acresWorked"] ?? 0).toDouble(),
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                // ✓ Dynamic icon + color
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: statusData["bg"],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(statusData["icon"], color: statusData["color"]),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item["notes"] ?? context.texts.work,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: colors.text,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "${formatDate(DateTime.parse(item["activityDate"]))} • "
                        "${context.texts.acresValue(formatNumber(item["acresWorked"] ?? 0))}",
                        style: TextStyle(
                          color: colors.text.withOpacity(0.6),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatMoney(item["amountEarned"] ?? 0),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: statusData["color"],
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ));
  }
  // -------------------- Info Card --------------------
  Widget _buildInfoCard(String title, String value, Color color, AppColors colors) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(
                  color: colors.text.withOpacity(0.6),
                  fontSize: 13,
                )),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Map<String, dynamic> _getStatusIcon(String status) {
  switch (status) {
    case "PENDING":
      return {
        "icon": Icons.timelapse,
        "color": Colors.orange.shade700,
        "bg": Colors.orange.withOpacity(0.15),
      };
    case "PARTIALLY_PAID":
      return {
        "icon": Icons.payments,
        "color": Colors.blue.shade700,
        "bg": Colors.blue.withOpacity(0.15),
      };
    case "PAID":
      return {
        "icon": Icons.check_circle,
        "color": Colors.green.shade700,
        "bg": Colors.green.withOpacity(0.15),
      };
    default:
      return {
        "icon": Icons.work,
        "color": Colors.grey.shade700,
        "bg": Colors.grey.withOpacity(0.15),
      };
  }
}
