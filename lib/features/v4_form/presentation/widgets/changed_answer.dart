import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../domain/form_models.dart';

/// Under a question that another person answered while this form was open:
/// both answers, and which one to keep.
class ChangedAnswer extends StatelessWidget {
  const ChangedAnswer({
    super.key,
    required this.question,
    required this.mine,
    required this.onKeepMine,
    required this.onUseTheirs,
  });

  /// With the stored answer in it.
  final FormQuestion question;
  final FormAnswer? mine;

  /// Null while the section is being saved.
  final VoidCallback? onKeepMine;
  final VoidCallback? onUseTheirs;

  String _words(BuildContext context, FormAnswer? a) {
    if (a != null && a.isPickedState) return context.tr(AnswerState.label(a.state));
    final lang = context.currentLocale?.languageCode ?? 'en';
    final text = [
      for (final v in FormValues.texts(a?.value))
        question.optionLabel(v, lang) ?? context.tr(v),
      if (a?.other?.trim() case final other? when other.isNotEmpty) other,
    ].join(', ');
    return text.isEmpty ? context.tr('No answer') : text;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    Widget line(String key, String label, FormAnswer? answer) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Wrap(
        spacing: 6,
        children: [
          Text(label, style: context.nlType.small.copyWith(color: c.muted)),
          NLOwnText(
            _words(context, answer),
            key: ValueKey('changed-$key-${question.id}'),
            style: context.nlType.small.copyWith(
              color: c.text,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
    return Padding(
      key: ValueKey('changed-${question.id}'),
      padding: const EdgeInsets.only(top: 6, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          line('stored', context.tr('Saved now:'), question.answer),
          line('mine', context.tr('You wrote:'), mine),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                key: ValueKey('changed-keep-${question.id}'),
                onPressed: onKeepMine,
                icon: const Icon(Icons.check_rounded, size: 18),
                label: Text(context.tr('Save mine')),
              ),
              TextButton.icon(
                key: ValueKey('changed-theirs-${question.id}'),
                onPressed: onUseTheirs,
                icon: const Icon(Icons.undo_rounded, size: 18),
                label: Text(context.tr('Keep the saved one')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
