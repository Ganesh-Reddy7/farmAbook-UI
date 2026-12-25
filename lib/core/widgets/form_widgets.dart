import 'package:farmabook/core/l10n/texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';
import '../../widgets/common_bottom_sheet_selector.dart';

/// Colours for the current theme. The app maps its light mode to the dark
/// palette, so keep that rule in this one place.
AppColors appColorsOf(BuildContext context) =>
    AppColors.fromTheme(Theme.of(context).brightness != Brightness.dark);

InputDecoration appInputDecoration(
  AppColors colors,
  String label,
  IconData icon, {
  Widget? suffixIcon,
}) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color),
      );
  return InputDecoration(
    labelText: label,
    labelStyle: TextStyle(color: colors.secondaryText, fontSize: 14),
    prefixIcon: Icon(icon, color: colors.secondaryText, size: 20),
    suffixIcon: suffixIcon,
    enabledBorder: border(colors.border),
    focusedBorder: border(colors.accent),
    errorBorder: border(Colors.redAccent),
    focusedErrorBorder: border(Colors.redAccent),
  );
}

/// Text input. [decimal] allows only numbers with up to four decimals.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    this.decimal = false,
    this.validator,
    this.maxLength = 100,
    this.maxLines = 1,
    this.keyboardType,
    this.onChanged,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool decimal;
  final String? Function(String?)? validator;
  final int maxLength;

  /// With more than one line the field grows up to this height.
  final int maxLines;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return TextFormField(
      controller: controller,
      validator: validator,
      onChanged: onChanged,
      minLines: 1,
      maxLines: maxLines,
      keyboardType: decimal
          ? const TextInputType.numberWithOptions(decimal: true)
          : keyboardType,
      inputFormatters: [
        if (decimal)
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,4}'))
        else
          LengthLimitingTextInputFormatter(maxLength),
      ],
      style: TextStyle(color: colors.primaryText, fontSize: 15),
      cursorColor: colors.accent,
      decoration: appInputDecoration(colors, label, icon),
    );
  }
}

/// Opens a bottom sheet to choose one of [items], like the year selection.
class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.label,
    required this.icon,
    required this.items,
    required this.itemLabel,
    required this.value,
    required this.onChanged,
    this.onClear,
  });

  final String label;
  final IconData icon;
  final List<T> items;
  final String Function(T) itemLabel;
  final T? value;
  final ValueChanged<T> onChanged;

  /// For optional fields: shows a clear button when there is a value.
  final VoidCallback? onClear;

  Future<void> _choose(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final colors = appColorsOf(context);
    final picked = await CommonBottomSheetSelector.show<T>(
      context: context,
      title: label,
      items: items,
      displayText: itemLabel,
      backgroundColor: colors.card,
      textColor: colors.primaryText,
      selected: value,
    );
    if (picked != null && context.mounted) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final current = value;
    return AppTapField(
      label: label,
      icon: icon,
      value: current == null ? null : itemLabel(current),
      trailingIcon: Icons.keyboard_arrow_down,
      onTap: () => _choose(context),
      onClear: onClear,
    );
  }
}

/// Looks like an input but opens something else, such as a date picker.
class AppTapField extends StatelessWidget {
  const AppTapField({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
    required this.onTap,
    this.onClear,
    this.trailingIcon = Icons.chevron_right,
  });

  final String label;
  final IconData icon;
  final IconData trailingIcon;
  final String? value;
  final VoidCallback onTap;

  /// Shows a clear button when there is a value.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          isEmpty: value == null,
          decoration: appInputDecoration(
            colors,
            label,
            icon,
            suffixIcon: value != null && onClear != null
                ? IconButton(
                    tooltip: context.texts.clear,
                    icon: Icon(Icons.close, size: 18, color: colors.secondaryText),
                    onPressed: onClear,
                  )
                : Icon(trailingIcon, color: colors.secondaryText),
          ),
          child: value == null
              ? null
              : Text(value!,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: colors.primaryText, fontSize: 15)),
        ),
      ),
    );
  }
}

class AppSaveButton extends StatelessWidget {
  const AppSaveButton({
    super.key,
    required this.label,
    required this.saving,
    required this.onPressed,
  });

  final String label;
  final bool saving;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: saving ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: appColorsOf(context).accent,
          foregroundColor: Colors.black87,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: saving
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}
