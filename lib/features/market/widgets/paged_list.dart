import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/settings/app_settings.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/market_page.dart';
import '../providers/market_providers.dart';

/// A list that loads more while scrolling. Loads again after a change in the
/// market and when [query] changes.
class PagedList<T> extends ConsumerStatefulWidget {
  const PagedList({
    super.key,
    required this.query,
    required this.load,
    required this.itemBuilder,
    required this.emptyIcon,
    required this.emptyMessage,
    this.header = const [],
    this.bottomSpace = 24,
  });

  /// Everything [load] depends on.
  final Object query;
  final Future<MarketPage<T>> Function(int page) load;
  final Widget Function(T item) itemBuilder;
  final IconData emptyIcon;
  final String emptyMessage;

  /// Scrolls with the list.
  final List<Widget> header;

  /// Leaves room for a floating button.
  final double bottomSpace;

  @override
  ConsumerState<PagedList<T>> createState() => _PagedListState<T>();
}

class _PagedListState<T> extends ConsumerState<PagedList<T>> {
  var _items = <T>[];
  var _nextPage = 0;
  var _hasMore = true;
  var _loading = false;
  Object? _error;

  /// Raised with every new start, so late answers to an old query are dropped.
  var _run = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(PagedList<T> old) {
    super.didUpdateWidget(old);
    if (old.query != widget.query) {
      _items = [];
      _restart();
    }
  }

  Future<void> _restart() {
    _run++;
    _nextPage = 0;
    _hasMore = true;
    _loading = false;
    return _load();
  }

  Future<void> _load() async {
    if (_loading || !_hasMore) return;
    final run = _run;
    final page = _nextPage;
    _loading = true;
    _error = null;
    try {
      final result = await widget.load(page);
      if (!mounted || run != _run) return;
      setState(() {
        _items = [if (page > 0) ..._items, ...result.items];
        _hasMore = result.hasMore;
        _nextPage = page + 1;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || run != _run) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _reload() => setState(() {
        _restart();
      });

  @override
  Widget build(BuildContext context) {
    ref.listen(marketVersionProvider, (_, __) => _reload());
    ref.listen(languageProvider, (_, __) => _reload());
    final header = widget.header.length;
    return RefreshIndicator(
      onRefresh: _restart,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 12, 16, widget.bottomSpace),
        itemCount: header + _items.length + 1,
        itemBuilder: (context, index) {
          if (index < header) return widget.header[index];
          if (index < header + _items.length) {
            return widget.itemBuilder(_items[index - header]);
          }
          return _end();
        },
      ),
    );
  }

  Widget _end() {
    if (_error != null) {
      return StateMessage(
        icon: Icons.cloud_off,
        message: apiErrorText(_error!),
        actionLabel: context.texts.tryAgain,
        onAction: () => setState(() {
          _load();
        }),
      );
    }
    if (_hasMore || _loading) {
      // Built only when the end comes into view
      if (!_loading) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _load();
        });
      }
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return _items.isEmpty
        ? StateMessage(icon: widget.emptyIcon, message: widget.emptyMessage)
        : const SizedBox.shrink();
  }
}
