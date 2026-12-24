import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:farmabook/features/tractor/widgets/tractor_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:farmabook/theme/app_colors.dart';
import 'package:farmabook/utils/slide_route.dart';
import 'package:farmabook/widgets/no_data_widget.dart';
import 'package:farmabook/features/tractor/screens/add_client.dart';
import 'package:farmabook/features/tractor/screens/client_details.dart';
import '../models/tractor_labels.dart';

class ViewClientsPage extends ConsumerStatefulWidget {
  const ViewClientsPage({Key? key}) : super(key: key);

  @override
  ConsumerState<ViewClientsPage> createState() => _ViewClientsPageState();
}

class _ViewClientsPageState extends ConsumerState<ViewClientsPage> {
  bool isSearching = false;
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness != Brightness.dark;
    final colors = AppColors.fromTheme(isDark);

    return Scaffold(
      backgroundColor: colors.card,
      appBar: _buildAppBar(colors),
      body: TractorRefresh(
        waitFor: [tractorClientsProvider.future],
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
          children: [
            TractorAsync(
              value: ref.watch(tractorClientsProvider),
              builder: (clients) => _buildClientList(clients, colors, isDark),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.green,
        icon: const Icon(Icons.person_add_alt_1, color: Colors.white),
        label: Text(
          context.texts.addClient,
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        onPressed: () => Navigator.of(context)
            .push(SlideFromRightRoute(page: const AddClientPage())),
      ),
    );
  }

  AppBar _buildAppBar(AppColors colors) {
    return AppBar(
      elevation: 0,
      backgroundColor: colors.card,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: colors.text),
        onPressed: () => Navigator.pop(context),
      ),
      title: isSearching
          ? TextField(
        controller: searchController,
        autofocus: true,
        onChanged: (_) => setState(() {}),
        style: TextStyle(color: colors.text),
        cursorColor: Colors.green,
        decoration: InputDecoration(
          hintText: context.texts.searchClients,
          hintStyle: TextStyle(color: colors.text.withOpacity(0.6)),
          border: InputBorder.none,
        ),
      )
          : Text(
        context.texts.clients,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: colors.text,
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(
            isSearching ? Icons.close : Icons.search,
            color: colors.text.withOpacity(0.8),
          ),
          onPressed: () {
            setState(() {
              if (isSearching) {
                searchController.clear();
              }
              isSearching = !isSearching;
            });
          },
        ),
      ],
    );
  }

  Widget _buildClientList(
      List<JsonRow> clients, AppColors colors, bool isDark) {
    final query = searchController.text.trim().toLowerCase();
    final shown = clients
        .where((c) => clientLabel(c['name']).toLowerCase().contains(query))
        .toList();
    if (shown.isEmpty) {
      return NoDataWidget(message: context.texts.noClients, isDark: isDark);
    }
    return Column(children: [
      for (final (index, client) in shown.indexed) ...[
        if (index > 0)
          Divider(
              height: 0,
              indent: 64,
              color: colors.text.withValues(alpha: 0.08)),
        InkWell(
          onTap: () => Navigator.of(context).push(SlideFromRightRoute(
            page: ClientDetailsPage(
              clientId: client["id"],
              clientName: client["name"],
              phone: client["phone"],
            ),
          )),
          child: _buildClientTile(client, colors),
        ),
      ],
    ]);
  }

  Widget _buildClientTile(Map<String, dynamic> client, AppColors colors) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              "${clientLabel(client["name"])} "[0].toUpperCase(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green[700],
              ),
            ),
          ),
          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  clientLabel(client["name"]),
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w600,
                    color: colors.text,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  context.texts.dueAndAcres(
                      formatMoney(client["pendingAmount"]),
                      formatNumber(client["totalAcresWorked"])),
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.text.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),

          Icon(Icons.chevron_right, color: colors.text.withOpacity(0.4))
        ],
      ),
    );
  }
}
