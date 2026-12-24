import 'dart:async';

import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/crop_option.dart';
import '../providers/crop_cycle_providers.dart';

/// Search the catalog, or browse it by category. Closes with a [CropOption].
class SelectCropScreen extends ConsumerStatefulWidget {
  const SelectCropScreen({super.key});

  @override
  ConsumerState<SelectCropScreen> createState() => _SelectCropScreenState();
}

class _SelectCropScreenState extends ConsumerState<SelectCropScreen> {
  final _search = TextEditingController();
  Timer? _typing;

  /// The category being browsed, or null for the list of categories.
  CropCategory? _category;

  /// Holds categories or crops, depending on what is being shown.
  late Future<List<Object>> _items;

  @override
  void initState() {
    super.initState();
    _items = _fetch();
  }

  @override
  void dispose() {
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<List<Object>> _fetch() {
    final catalog = ref.read(cropCatalogServiceProvider);
    final text = _search.text.trim();
    if (text.isNotEmpty) return catalog.search(text);
    if (_category != null) return catalog.getCrops(_category!.id);
    return catalog.getCategories();
  }

  void _reload() => setState(() {
        _items = _fetch();
      });

  void _onSearchChanged(String _) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 400), _reload);
  }

  void _open(CropCategory? category) {
    _category = category;
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final browsing = _category != null && _search.text.trim().isEmpty;
    return PopScope(
      // Back from a category returns to the list of categories
      canPop: !browsing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _open(null);
      },
      child: Scaffold(
        backgroundColor: colors.card,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: colors.primaryText),
          title: Text(browsing ? _category!.label(context.texts) : context.texts.chooseCrop,
              style: TextStyle(
                  color: colors.primaryText,
                  fontWeight: FontWeight.bold,
                  fontSize: 18)),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _search,
                onChanged: _onSearchChanged,
                style: TextStyle(color: colors.primaryText, fontSize: 15),
                decoration:
                    appInputDecoration(colors, context.texts.searchCrops, Icons.search),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Object>>(
                future: _items,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return SingleChildScrollView(
                      child: StateMessage(
                        icon: Icons.cloud_off,
                        message: apiErrorText(snapshot.error!),
                        actionLabel: context.texts.tryAgain,
                        onAction: _reload,
                      ),
                    );
                  }
                  final items = snapshot.data!;
                  if (items.isEmpty) {
                    return SingleChildScrollView(
                      child: StateMessage(
                          icon: Icons.search_off, message: context.texts.noCropsFound),
                    );
                  }
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, i) => _tile(items[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(Object item) {
    final colors = appColorsOf(context);
    final style = TextStyle(color: colors.primaryText, fontSize: 15);
    if (item is CropCategory) {
      return ListTile(
        title: Text(item.label(context.texts), style: style),
        trailing: Icon(Icons.chevron_right, color: colors.secondaryText),
        onTap: () => _open(item),
      );
    }
    final crop = item as CropOption;
    return ListTile(
      title: Text(crop.name, style: style),
      onTap: () => Navigator.pop(context, crop),
    );
  }
}
