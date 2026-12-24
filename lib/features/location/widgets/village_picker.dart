import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/widgets/common_bottom_sheet_selector.dart';
import 'package:flutter/material.dart';

import '../data/location_service.dart';
import '../models/location_option.dart';

/// Colours of the picker. The defaults match the profile form.
class VillagePickerColors {
  const VillagePickerColors({
    this.fill = const Color(0xFF111E0E),
    this.border = const Color(0xFF243820),
    this.hint = const Color(0xFF4E6B3C),
    this.secondaryText = const Color(0xFF8FAF78),
    this.text = const Color(0xFFEAF3DC),
    this.accent = const Color(0xFF7CB950),
    this.error = const Color(0xFFFF6B6B),
  });

  final Color fill;
  final Color border;
  final Color hint;
  final Color secondaryText;
  final Color text;
  final Color accent;
  final Color error;
}

/// One selector in the chain, with its options and loading state.
class _Level {
  _Level(this.name, this.choose, [this.chooseFirst]);

  final String Function(AppTexts) name;

  /// context.texts.selectState
  final String Function(AppTexts) choose;

  /// Shown on the level below while this one is empty.
  final String Function(AppTexts)? chooseFirst;
  List<LocationOption> options = [];
  LocationOption? selected;
  bool loading = false;
  bool error = false;

  void reset() {
    options = [];
    selected = null;
    loading = false;
    error = false;
  }
}

/// State, district, sub-district and village selectors, each loading from the
/// one above. [onChanged] gets the village, or null while none is chosen.
class VillagePicker extends StatefulWidget {
  const VillagePicker({
    super.key,
    required this.onChanged,
    required this.labelBuilder,
    this.onStateChanged,
    this.colors = const VillagePickerColors(),
  });

  final ValueChanged<LocationOption?> onChanged;
  final ValueChanged<LocationOption?>? onStateChanged;
  final Widget Function(String label) labelBuilder;
  final VillagePickerColors colors;

  @override
  State<VillagePicker> createState() => _VillagePickerState();
}

class _VillagePickerState extends State<VillagePicker> {
  final _service = LocationService();
  final _levels = [
    _Level((t) => t.state, (t) => t.selectState, (t) => t.selectStateFirst),
    _Level((t) => t.district, (t) => t.selectDistrict,
        (t) => t.selectDistrictFirst),
    _Level((t) => t.subDistrict, (t) => t.selectSubDistrict,
        (t) => t.selectSubDistrictFirst),
    _Level((t) => t.village, (t) => t.selectVillage),
  ];

  @override
  void initState() {
    super.initState();
    _load(0);
  }

  Future<List<LocationOption>> _fetch(int index, String? parentId) =>
      switch (index) {
        0 => _service.fetchStates(),
        1 => _service.fetchDistricts(parentId!),
        2 => _service.fetchSubDistricts(parentId!),
        _ => _service.fetchVillages(parentId!),
      };

  Future<void> _load(int index) async {
    final level = _levels[index];
    final parent = index == 0 ? null : _levels[index - 1].selected;
    setState(() {
      level.loading = true;
      level.error = false;
    });

    List<LocationOption>? options;
    try {
      options = await _fetch(index, parent?.id);
    } catch (_) {
      // shown as "Tap to retry" below
    }

    // Ignore a slow reply for a parent the user has since changed
    if (!mounted || (index > 0 && _levels[index - 1].selected != parent)) {
      return;
    }
    setState(() {
      level.loading = false;
      level.error = options == null;
      level.options = options ?? [];
    });
  }

  void _select(int index, LocationOption? option) {
    if (option == _levels[index].selected) return;
    setState(() {
      _levels[index].selected = option;
      for (final level in _levels.skip(index + 1)) {
        level.reset();
      }
    });
    if (index == 0) widget.onStateChanged?.call(option);
    widget.onChanged(_levels.last.selected);
    if (option != null && index + 1 < _levels.length) _load(index + 1);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _levels.length; i++) ...[
          if (i > 0) const SizedBox(height: 20),
          widget.labelBuilder(_levels[i].name(context.texts)),
          const SizedBox(height: 8),
          _selector(i),
        ],
      ],
    );
  }

  Widget _box({required Widget child, Color? border, double opacity = 1}) {
    final colors = widget.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: 50),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: colors.fill.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border ?? colors.border, width: 0.8),
      ),
      child: child,
    );
  }

  Widget _selector(int index) {
    final colors = widget.colors;
    final level = _levels[index];
    final hintStyle = TextStyle(fontSize: 14, color: colors.hint);

    if (index > 0 && _levels[index - 1].selected == null) {
      return _box(
          opacity: 0.5,
          child: Text(_levels[index - 1].chooseFirst!(context.texts),
              style: hintStyle));
    }

    if (level.loading) {
      return _box(
        child: Row(children: [
          SizedBox(
            width: 15,
            height: 15,
            child:
                CircularProgressIndicator(strokeWidth: 2, color: colors.accent),
          ),
          const SizedBox(width: 10),
          Text(context.texts.loading,
              style: TextStyle(fontSize: 13, color: colors.secondaryText)),
        ]),
      );
    }

    if (level.options.isEmpty) {
      return GestureDetector(
        onTap: () => _load(index),
        child: _box(
          border: colors.error.withValues(alpha: 0.3),
          child: Row(children: [
            Icon(Icons.error_outline_rounded, size: 16, color: colors.error),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                level.error
                    ? context.texts.couldNotLoadRetry
                    : context.texts.noOptions,
                style: TextStyle(fontSize: 13, color: colors.secondaryText),
              ),
            ),
            Icon(Icons.refresh_rounded, size: 16, color: colors.hint),
          ]),
        ),
      );
    }

    final selected = level.selected;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: () => _choose(index),
        child: _box(
          child: Row(children: [
            Expanded(
              child: Text(
                selected?.name ?? level.choose(context.texts),
                overflow: TextOverflow.ellipsis,
                style: selected == null
                    ? hintStyle
                    : TextStyle(fontSize: 15, color: colors.text),
              ),
            ),
            Icon(Icons.keyboard_arrow_down_rounded,
                size: 18, color: colors.hint),
          ]),
        ),
      ),
    );
  }

  Future<void> _choose(int index) async {
    FocusScope.of(context).unfocus();
    final level = _levels[index];
    final option = await CommonBottomSheetSelector.show<LocationOption>(
      context: context,
      title: level.choose(context.texts),
      items: level.options,
      displayText: (option) => option.name,
      backgroundColor: widget.colors.fill,
      textColor: widget.colors.text,
      selected: level.selected,
    );
    if (option != null && mounted) _select(index, option);
  }
}
