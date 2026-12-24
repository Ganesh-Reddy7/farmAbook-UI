import 'package:flutter/material.dart';

/// Lets the user pick one of [items] from a sheet coloured [color].
Future<T?> showBottomSheetSelector<T>({
  required BuildContext context,
  required String title,
  required List<T> items,
  required String Function(T) displayText,
  required Color color,
  T? selected,
}) {
  final textColor = color.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: color,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10)),
              ),
              const SizedBox(height: 16),

              Text(title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  )),
              const SizedBox(height: 12),

              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final item = items[i];
                    final isSelected = item == selected;

                    return ListTile(
                      title: Text(
                        displayText(item),
                        style: TextStyle(
                          color: textColor,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(Icons.check_circle,
                          color: Colors.green.shade600)
                          : Icon(Icons.chevron_right,
                          color: textColor.withOpacity(0.6)),
                      onTap: () => Navigator.pop(context, item),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
