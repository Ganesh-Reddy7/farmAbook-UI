import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/financial_year.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/market/widgets/market_widgets.dart';
import 'package:flutter/material.dart';

import '../models/answer.dart';

/// The answer as a sentence, with the figures it comes from.
class AnswerCard extends StatelessWidget {
  const AnswerCard(this.answer, {super.key});

  final Answer answer;

  static double _total(double? amount, double? interest) =>
      (amount ?? 0) + (interest ?? 0);

  String _headline(AppTexts texts) {
    final a = answer;
    final spent = a.spent ?? 0;
    final earned = a.earned ?? 0;
    final noMoney = spent == 0 && earned == 0;
    return switch (a.topic) {
      _ when a.missingCrop != null => texts.askSayMissing(a.missingCrop!),
      Topic.summary => texts.askSaySummary,
      Topic.profit ||
      Topic.spending ||
      Topic.earnings ||
      Topic.crops when noMoney =>
        texts.askSayNoMoney,
      Topic.spending => texts.askSaySpent(formatMoney(spent)),
      Topic.earnings => texts.askSayEarned(formatMoney(earned)),
      Topic.crops when a.rows.length > 1 && a.rows.first.profit! > 0 =>
        texts.askSayBest(a.rows.first.crop ?? ''),
      Topic.profit || Topic.crops => switch (a.profit ?? 0) {
          > 0 && final profit => texts.askSayProfit(formatMoney(profit)),
          < 0 && final loss => texts.askSayLoss(formatMoney(-loss)),
          _ => texts.askSayEven,
        },
      Topic.unpaid => (a.unpaid ?? 0) > 0
          ? texts.askSayUnpaid(formatMoney(a.unpaid!))
          : texts.askSayAllPaid,
      Topic.loansTaken => _total(a.owed, a.owedInterest) > 0
          ? texts.askSayOwed(formatMoney(_total(a.owed, a.owedInterest)))
          : texts.askSayNoneOwed,
      Topic.loansGiven => _total(a.lent, a.lentInterest) > 0
          ? texts.askSayLent(formatMoney(_total(a.lent, a.lentInterest)))
          : texts.askSayNoneLent,
      Topic.sown => a.rows.isEmpty
          ? texts.askSayNoneSown
          : texts.askSaySown('${a.rows.length}'),
      Topic.compare => texts.askSayYears,
      Topic.other => texts.askSayOther,
    };
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = appColorsOf(context);
    final a = answer;
    final small = TextStyle(fontSize: 13, color: colors.secondaryText);
    final figures = a.missingCrop == null && a.topic != Topic.other;
    return SurfaceCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Says what was understood, so that a mistake is noticed
        if (a.hasPeriod)
          Text(
              [
                a.year == null
                    ? texts.askAllYears
                    : financialYearLabel(a.year!),
                if (a.onlyTheseCrops)
                  {for (final row in a.rows) row.crop}.join(', '),
              ].join(' · '),
              style: small),
        Text(_headline(texts),
            style: TextStyle(
                fontSize: a.topic == Topic.other ? 15 : 17,
                height: 1.35,
                fontWeight:
                    a.topic == Topic.other ? FontWeight.w400 : FontWeight.w600,
                color: colors.primaryText)),
        if (figures) ...[
          const SizedBox(height: 6),
          ..._totals(texts),
          if (a.rows.isNotEmpty) Divider(color: colors.border, height: 18),
          for (final row in a.rows) _RowLine(row),
        ],
      ]),
    );
  }

  List<Widget> _totals(AppTexts texts) {
    final a = answer;
    final interest = _total(a.owedInterest, a.lentInterest);
    return [
      if (a.spent != null) DetailRow(texts.askSpent, formatMoney(a.spent!)),
      if (a.earned != null) DetailRow(texts.earned, formatMoney(a.earned!)),
      if (a.profit != null)
        DetailRow(a.profit! < 0 ? texts.loss : texts.profit,
            formatMoney(a.profit!.abs()),
            bold: true, color: profitColor(a.profit!)),
      if (a.topic == Topic.summary && a.unpaid != null)
        DetailRow(texts.askStillToPay, formatMoney(a.unpaid!)),
      if (a.owed != null)
        DetailRow(
            texts.askToRepay, formatMoney(_total(a.owed, a.owedInterest))),
      if (a.lent != null)
        DetailRow(
            texts.askToGetBack, formatMoney(_total(a.lent, a.lentInterest))),
      if (interest > 0)
        Builder(
            builder: (context) => Text(texts.askWithInterest,
                textAlign: TextAlign.end,
                style: TextStyle(
                    fontSize: 12, color: appColorsOf(context).secondaryText))),
    ];
  }
}

Color? profitColor(double profit) => switch (profit) {
      > 0 => Colors.green,
      < 0 => Colors.redAccent,
      _ => null,
    };

class _RowLine extends StatelessWidget {
  const _RowLine(this.row);

  final AnswerRow row;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = appColorsOf(context);
    final r = row;
    final small = TextStyle(fontSize: 13, color: colors.secondaryText);
    final amount = r.amount == null ? null : r.amount! + (r.interest ?? 0);
    final title = [
      if (r.year != null) financialYearLabel(r.year!),
      if (r.crop != null) r.crop!,
      if (r.name?.trim().isNotEmpty ?? false) r.name!.trim(),
    ].join(' · ');
    final details = [
      if (r.workers.isNotEmpty) r.workers.join(', '),
      if (r.area != null) texts.acresValue(formatNumber(r.area!)),
      if (r.season != null) r.season!.label(texts),
      if (r.date != null) formatDate(r.date!),
      if (r.spent != null) '${texts.askSpent} ${formatMoney(r.spent!)}',
      if (r.earned != null) '${texts.earned} ${formatMoney(r.earned!)}',
      if ((r.interest ?? 0) > 0) texts.askOfInterest(formatMoney(r.interest!)),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (title.isNotEmpty)
              Text(title,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: colors.primaryText)),
            if (details.isNotEmpty) Text(details, style: small),
          ]),
        ),
        const SizedBox(width: 12),
        if (r.profit != null)
          Text(formatMoney(r.profit!),
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: profitColor(r.profit!) ?? colors.primaryText))
        else if (amount != null)
          Text(formatMoney(amount),
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors.primaryText)),
      ]),
    );
  }
}
