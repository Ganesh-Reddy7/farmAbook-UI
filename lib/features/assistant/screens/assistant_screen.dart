import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/network/api_error_text.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:farmabook/core/widgets/surface_card.dart';
import 'package:farmabook/features/profile/widgets/profile_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/answer.dart';
import '../providers/assistant_providers.dart';
import '../widgets/answer_card.dart';
import '../widgets/assistant_icon.dart';

/// Opens the chat, for the header.
class AssistantButton extends StatelessWidget {
  const AssistantButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: context.texts.askTitle,
        icon: const AssistantIcon(),
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const AssistantScreen())),
      );
}

/// A question with its answer, or with the error. Neither while waiting.
class _Turn {
  _Turn(this.question);

  final String question;
  Answer? answer;
  Object? error;

  bool get waiting => answer == null && error == null;
}

/// Farmers ask about their own records. The chat is not kept.
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _input = TextEditingController();
  final _turns = <_Turn>[];

  bool get _waiting => _turns.isNotEmpty && _turns.last.waiting;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _ask(String question, Future<Answer> Function() load) async {
    if (_waiting) return;
    final turn = _Turn(question);
    setState(() => _turns.add(turn));
    try {
      turn.answer = await load();
    } catch (e) {
      turn.error = e;
    }
    if (mounted) setState(() {});
  }

  void _send() {
    final question = _input.text.trim();
    if (question.isEmpty || _waiting) return;
    _input.clear();
    _ask(question, () => ref.read(assistantServiceProvider).ask(question));
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    // While it is not known the question is just tried
    final ready = ref.watch(assistantReadyProvider).valueOrNull ?? true;
    return ProfilePage(
      title: texts.askTitle,
      child: Column(children: [
        Expanded(
          // Starts at the bottom, where the newest answer is
          child: ListView(
            reverse: _turns.isNotEmpty,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            children: _turns.isEmpty
                ? const [_Intro()]
                : [
                    for (final turn in _turns.reversed)
                      _TurnView(turn, key: ObjectKey(turn)),
                  ],
          ),
        ),
        _Suggestions(
          wrap: _turns.isEmpty,
          onSelected: _waiting
              ? null
              : (topic) => _ask(topic.question(texts),
                  () => ref.read(assistantServiceProvider).askTopic(topic)),
        ),
        _InputBar(
            controller: _input, ready: ready, onSend: _waiting ? null : _send),
      ]),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(children: [
        const AssistantIcon(size: 76),
        const SizedBox(height: 14),
        Text(texts.askHello,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: colors.primaryText)),
        const SizedBox(height: 8),
        Text(texts.askHow,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 13, height: 1.4, color: colors.secondaryText)),
      ]),
    );
  }
}

class _TurnView extends StatelessWidget {
  const _TurnView(this.turn, {super.key});

  final _Turn turn;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(left: 48, top: 8, bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16)),
          child: Text(turn.question,
              style: TextStyle(fontSize: 15, color: colors.primaryText)),
        ),
      ),
      if (turn.answer != null)
        AnswerCard(turn.answer!)
      else if (turn.error != null)
        SurfaceCard(
          child: Text(apiErrorText(turn.error!),
              style: TextStyle(fontSize: 15, color: colors.primaryText)),
        )
      else
        const _Waiting(),
    ]);
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    return SurfaceCard(
      child: Row(children: [
        SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: colors.accent)),
        const SizedBox(width: 12),
        Expanded(
          // The second text explains a long wait
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(seconds: 8),
            builder: (context, done, _) => Text(
                done < 1
                    ? texts.askThinking
                    : '${texts.askThinking}\n${texts.askSlow}',
                style: TextStyle(fontSize: 14, color: colors.secondaryText)),
          ),
        ),
      ]),
    );
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.wrap, required this.onSelected});

  /// All at once, or in one line that scrolls.
  final bool wrap;
  final ValueChanged<Topic>? onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    final chips = [
      for (final topic in Topic.suggested)
        ActionChip(
          label: Text(topic.question(texts)),
          labelStyle: TextStyle(fontSize: 13, color: colors.primaryText),
          color: WidgetStatePropertyAll(colors.card),
          side: BorderSide(color: colors.border),
          shape: const StadiumBorder(),
          onPressed: onSelected == null ? null : () => onSelected!(topic),
        ),
    ];
    const padding = EdgeInsets.symmetric(horizontal: 16);
    return wrap
        ? Padding(
            padding: padding,
            child: Wrap(
                spacing: 8, alignment: WrapAlignment.center, children: chips))
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: padding,
            child: Row(spacing: 8, children: chips));
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar(
      {required this.controller, required this.ready, required this.onSend});

  final TextEditingController controller;
  final bool ready;
  final VoidCallback? onSend;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final texts = context.texts;
    if (!ready) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: Text(texts.askNotReady,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: colors.secondaryText)),
      );
    }
    final border = OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide(color: colors.border));
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 10),
      child: Row(children: [
        Expanded(
          child: TextField(
            controller: controller,
            maxLength: 300,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => onSend?.call(),
            style: TextStyle(fontSize: 15, color: colors.primaryText),
            decoration: InputDecoration(
              hintText: texts.askHint,
              hintStyle: TextStyle(color: colors.secondaryText),
              counterText: '',
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: border,
              enabledBorder: border,
              focusedBorder:
                  border.copyWith(borderSide: BorderSide(color: colors.accent)),
            ),
          ),
        ),
        IconButton(
            tooltip: texts.askSend,
            icon: const Icon(Icons.send),
            color: colors.accent,
            onPressed: onSend),
      ]),
    );
  }
}
