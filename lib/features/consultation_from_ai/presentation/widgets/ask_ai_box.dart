import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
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
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
              border: Border.all(color: c.border),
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
                    style: type.body.copyWith(color: c.text),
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
                      labelText: context.tr(
                        'What do you want to know? (optional)',
                      ),
                      labelStyle: type.body.copyWith(color: c.muted),
                      filled: true,
                      fillColor: c.field,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          NewLookMetrics.radius,
                        ),
                        borderSide: BorderSide(color: c.fieldBorder),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  NLPrimaryButton(
                    key: const ValueKey('ask-ai-button'),
                    icon: Icons.auto_awesome_rounded,
                    arrow: false,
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

  @override
  Widget build(BuildContext context) => NewLookTheme(
    child: Builder(
      builder: (context) {
        final c = context.nl;
        final type = context.nlType;
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                key: const ValueKey('ask-ai-empty'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome_rounded, size: 32, color: c.primary),
                  const SizedBox(height: 12),
                  Text(
                    context.tr('Nothing asked yet'),
                    textAlign: TextAlign.center,
                    style: type.heading2.copyWith(fontSize: 18, color: c.text),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.tr(
                      "The AI reads this patient's file and gives you a short summary, causes to think of, tests to consider and points to check. You can also type one question.",
                    ),
                    textAlign: TextAlign.center,
                    style: type.body.copyWith(color: c.muted),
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
