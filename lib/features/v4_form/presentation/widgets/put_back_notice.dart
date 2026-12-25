import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../draft_keeper.dart';

/// Says that unsaved answers of an earlier visit are back in the form and
/// where, with a way there ([onOpen]), and offers to take them out again.
class PutBackNotice extends StatelessWidget {
  const PutBackNotice({super.key, required this.keeper, this.onOpen});

  final DraftKeeper keeper;
  final void Function(String episodeId, String sectionId, String questionId)?
  onOpen;

  String _text(BuildContext context, PutBack putBack) {
    final lang = context.currentLocale?.languageCode ?? 'en';
    final names = {for (final p in putBack.places) p.section.nameFor(lang)};
    return [
      if (putBack.count == 1)
        context
            .tr('An answer you had not saved in {section} is back.')
            .replaceAll('{section}', names.join(', '))
      else if (putBack.count > 1)
        context
            .tr('{n} answers you had not saved in {section} are back.')
            .replaceAll('{n}', '${putBack.count}')
            .replaceAll('{section}', names.join(', ')),
      if (putBack.count > 0) context.tr('Check, then save.'),
      if (putBack.changed > 0)
        context.tr(
          'Some of your unsaved answers were left out: they were changed or locked meanwhile.',
        ),
    ].join(' ');
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<PutBack?>(
    valueListenable: keeper.putBack,
    builder: (context, putBack, _) {
      if (putBack == null) return const SizedBox.shrink();
      final back = putBack.count > 0;
      final first = putBack.places.firstOrNull;
      return Padding(
        key: const ValueKey('put-back-notice'),
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NLNotice(
              kind: NLNoticeKind.info,
              icon: Icons.history_rounded,
              text: _text(context, putBack),
            ),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                if (first != null && onOpen != null)
                  TextButton.icon(
                    key: const ValueKey('put-back-open'),
                    onPressed: () => onOpen!(
                      first.episodeId,
                      first.section.id,
                      first.questionId,
                    ),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: Text(context.tr('Open')),
                  ),
                TextButton.icon(
                  key: const ValueKey('put-back-action'),
                  onPressed: back ? keeper.undoPutBack : keeper.dismiss,
                  icon: Icon(
                    back ? Icons.undo_rounded : Icons.check_rounded,
                    size: 18,
                  ),
                  label: Text(context.tr(back ? 'Remove them' : 'OK')),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
