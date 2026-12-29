import 'package:egy_akin/app/theme/new_look/new_look.dart';

import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../../exports.dart';
import '../../../send_consultation/presentation/widgets/consult_look.dart'
    show ConsultArt, consultInset;
import '../../../v4_ai/data/ai_api.dart';
import '../../../v4_ai/presentation/ai_credits_widgets.dart';

/// Where Ask AI is asked (v4): the balance and the price once, an optional
/// question, and the button. A refusal says why above it.
class AskAiBox extends StatefulWidget {
  const AskAiBox({
    super.key,
    required this.onAsk,
    this.credits,
    this.refusal,
    this.isAsking = false,
  });

  /// True once there is an answer: the question box empties.
  final Future<bool> Function(String? question) onAsk;
  final AiCredits? credits;
  final AiRefusal? refusal;
  final bool isAsking;

  /// The longest question the server takes, in letters.
  static const maxQuestion = 300;

  @override
  State<AskAiBox> createState() => _AskAiBoxState();
}

class _AskAiBoxState extends State<AskAiBox> {
  final _question = TextEditingController();

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    if (widget.isAsking) return;
    FocusScope.of(context).unfocus();
    final typed = _question.text.trim();
    final answered = await widget.onAsk(typed.isEmpty ? null : typed);
    if (answered && mounted) _question.clear();
  }

  OutlineInputBorder _edge(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final credits = widget.credits;
    final cost = credits?.feature('case_consultation')?.costNow ?? 1;
    final short = credits != null && credits.balance < cost;
    final refusal =
        widget.refusal ??
        (short
            ? const AiRefusal(code: AiRefusal.noCredits, message: '')
            : null);
    return NewLookTheme(
      child: Builder(
        builder: (context) {
          final c = context.nl;
          final type = context.nlType;
          return Container(
            key: const ValueKey('ask-ai-box'),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: c.hairline.withValues(alpha: .9)),
              boxShadow: c.isDark
                  ? null
                  : [
                      BoxShadow(
                        color: c.primary.withValues(alpha: .09),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (refusal != null)
                  AiRefusalCard(refusal: refusal, credits: credits)
                else if (credits != null)
                  AiBalanceCard(
                    credits: credits,
                    onDetails: () =>
                        unawaited(showAiCreditsSheet(context, credits)),
                  ),
                if (!short) ...[
                  if (refusal != null || credits != null)
                    const SizedBox(height: 10),
                  TextField(
                    key: const ValueKey('ask-ai-question'),
                    controller: _question,
                    enabled: !widget.isAsking,
                    minLines: 1,
                    maxLines: 3,
                    maxLength: AskAiBox.maxQuestion,
                    style: type.body.copyWith(fontSize: 15, color: c.text),
                    // The count shows only near the end of the room.
                    buildCounter:
                        (
                          _, {
                          required currentLength,
                          required isFocused,
                          required maxLength,
                        }) => currentLength < AskAiBox.maxQuestion - 50
                        ? null
                        : Text(
                            '$currentLength/$maxLength',
                            textDirection: TextDirection.ltr,
                            style: type.small.copyWith(color: c.muted),
                          ),
                    decoration: InputDecoration(
                      labelText: context.tr('Your question (optional)'),
                      labelStyle: type.body.copyWith(
                        fontSize: 14.5,
                        color: c.muted,
                      ),
                      floatingLabelStyle: type.small.copyWith(
                        color: context.nlFocus,
                      ),
                      prefixIcon: Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 19,
                        color: c.accent,
                      ),
                      filled: true,
                      fillColor: consultInset(c),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      border: _edge(c.border),
                      enabledBorder: _edge(c.border),
                      disabledBorder: _edge(c.hairline),
                      focusedBorder: _edge(context.nlFocus, 1.5),
                    ),
                  ),
                  const SizedBox(height: 10),
                  NLPrimaryButton(
                    key: const ValueKey('ask-ai-button'),
                    icon: Icons.auto_awesome_rounded,
                    arrow: false,
                    radius: 15,
                    fontSize: 16,
                    loading: widget.isAsking,
                    label: context.tr(AppStrings.askAi),
                    onPressed: _ask,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Before the first question: what the doctor will get.
class AskAiEmpty extends StatelessWidget {
  const AskAiEmpty({super.key});

  static const _parts = [
    (Icons.summarize_outlined, 'Summary'),
    (Icons.psychology_alt_outlined, 'Possible causes to consider'),
    (Icons.science_outlined, 'Tests to consider'),
    (Icons.fact_check_outlined, 'Points for the treating doctor'),
  ];

  @override
  Widget build(BuildContext context) => NewLookTheme(
    child: Builder(
      builder: (context) {
        final c = context.nl;
        final type = context.nlType;
        Widget part((IconData, String) p) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.hairline.withValues(alpha: .9)),
              boxShadow: homeShadow(c),
            ),
            child: Row(
              children: [
                NLIconTile(p.$1, size: 30),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr(p.$2),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.small.copyWith(
                      fontSize: 12.5,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                      color: c.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        Widget row(int i) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              part(_parts[i]),
              const SizedBox(width: 8),
              part(_parts[i + 1]),
            ],
          ),
        );
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                key: const ValueKey('ask-ai-empty'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  ConsultArt(
                    colors: c,
                    icon: Icons.auto_awesome_rounded,
                    first: Icons.monitor_heart_outlined,
                    second: Icons.science_outlined,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    context.tr('Nothing asked yet'),
                    textAlign: TextAlign.center,
                    style: type.heading2.copyWith(fontSize: 20, color: c.text),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.tr(
                      "The AI reads this patient's file and gives you a short summary, causes to think of, tests to consider and points to check. You can also type one question.",
                    ),
                    textAlign: TextAlign.center,
                    style: type.body.copyWith(
                      fontSize: 14,
                      height: 1.5,
                      color: c.muted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ExcludeSemantics(
                    child: Column(
                      children: [row(0), const SizedBox(height: 8), row(2)],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
