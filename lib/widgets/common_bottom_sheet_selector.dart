import 'package:farmabook/core/l10n/texts.dart';
import 'package:flutter/material.dart';

/// The app's way to pick one item from a list: a sheet from the bottom of the
/// screen. Long lists get a search box.
class CommonBottomSheetSelector {
  static const _searchFrom = 15;

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<T> items,
    required String Function(T) displayText,
    required Color backgroundColor,
    required Color textColor,
    T? selected,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: backgroundColor,
      // Lets the sheet move above the keyboard while searching
      isScrollControlled: items.length >= _searchFrom,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _SelectorSheet<T>(
        title: title,
        items: items,
        displayText: displayText,
        textColor: textColor,
        selected: selected,
        searchable: items.length >= _searchFrom,
      ),
    );
  }
}

class _SelectorSheet<T> extends StatefulWidget {
  const _SelectorSheet({
    required this.title,
    required this.items,
    required this.displayText,
    required this.textColor,
    required this.selected,
    required this.searchable,
  });

  final String title;
  final List<T> items;
  final String Function(T) displayText;
  final Color textColor;
  final T? selected;
  final bool searchable;

  @override
  State<_SelectorSheet<T>> createState() => _SelectorSheetState<T>();
}

class _SelectorSheetState<T> extends State<_SelectorSheet<T>> {
  late List<T> _shown = widget.items;

  void _search(String text) {
    final query = text.trim().toLowerCase();
    setState(() => _shown = widget.items
        .where((item) => widget.displayText(item).toLowerCase().contains(query))
        .toList());
  }

  @override
  Widget build(BuildContext context) {
    final textColor = widget.textColor;
    final faded = textColor.withValues(alpha: 0.6);
    final content = Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top indicator
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          if (widget.searchable)
            TextField(
              onChanged: _search,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                hintText: context.texts.search,
                hintStyle: TextStyle(color: faded),
                prefixIcon: Icon(Icons.search, color: faded),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: faded),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.green.shade600),
                ),
              ),
            ),
          if (_shown.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(context.texts.nothingFound, style: TextStyle(color: faded)),
            ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _shown.length,
              itemBuilder: (_, i) => _tile(_shown[i]),
            ),
          ),
        ],
      ),
    );
    // A steady height keeps the search box still while the list shrinks
    return SafeArea(
      child: widget.searchable
          ? FractionallySizedBox(heightFactor: 0.85, child: content)
          : content,
    );
  }

  Widget _tile(T item) {
    final isSelected = item == widget.selected;
    // ListTile paints its ink on the nearest Material
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        title: Text(
          widget.displayText(item),
          style: TextStyle(
            color: widget.textColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        trailing: isSelected
            ? Icon(Icons.check_circle, color: Colors.green.shade600)
            : Icon(Icons.chevron_right,
                color: widget.textColor.withValues(alpha: 0.6)),
        onTap: () => Navigator.pop(context, item),
      ),
    );
  }
}
