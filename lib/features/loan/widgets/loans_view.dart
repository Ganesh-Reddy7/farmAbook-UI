import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/widgets/feedback_widgets.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/lent_loan_dto.dart';
import '../providers/loan_providers.dart';

/// Page of a loan tab: loads the loans, shows errors with a retry, and
/// reloads when pulled down.
class LoansView extends ConsumerWidget {
  const LoansView({super.key, required this.builder, this.floatingButton});

  final List<Widget> Function(List<LentLoanDTO> loans) builder;
  final Widget? floatingButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> refresh() async {
      refreshLoans(ref);
      try {
        await ref.read(loansProvider.future);
      } catch (_) {
        // the page shows the error
      }
    }

    return Scaffold(
      backgroundColor: appColorsOf(context).card,
      floatingActionButton: floatingButton,
      body: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          children: ref.watch(loansProvider).when(
                loading: () => const [
                  Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
                error: (error, _) => [
                  StateMessage(
                    icon: Icons.cloud_off,
                    message: apiErrorText(error),
                    actionLabel: context.texts.tryAgain,
                    onAction: refresh,
                  ),
                ],
                data: builder,
              ),
        ),
      ),
    );
  }
}
