import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/features/tractor/providers/tractor_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shows a spinner, an error with a retry, or the loaded data. While data is
/// reloaded the old data stays on screen.
class TractorAsync<T> extends ConsumerWidget {
  const TractorAsync({super.key, required this.value, required this.builder});

  final AsyncValue<T> value;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => value.when(
        skipLoadingOnReload: true,
        loading: () => const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator(color: Colors.green)),
        ),
        error: (error, _) => StateMessage(
          icon: Icons.cloud_off,
          message: apiErrorText(error),
          actionLabel: context.texts.tryAgain,
          onAction: () => refreshTractor(ref),
        ),
        data: builder,
      );
}

/// Pull-to-refresh that ends when everything in [waitFor] has loaded.
class TractorRefresh extends ConsumerWidget {
  const TractorRefresh({super.key, required this.waitFor, required this.child});

  final List<ProviderListenable<Future<Object?>>> waitFor;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => RefreshIndicator(
        color: Colors.green,
        onRefresh: () async {
          refreshTractor(ref);
          try {
            await Future.wait([for (final p in waitFor) ref.read(p)]);
          } catch (_) {
            // The screen shows the error itself
          }
        },
        child: child,
      );
}
