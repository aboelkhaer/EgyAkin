import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../draft_keeper.dart';

/// Says that unsaved answers of an earlier visit are back in the form, and
/// offers to take them out again.
class PutBackNotice extends StatelessWidget {
  const PutBackNotice({super.key, required this.keeper});

  final DraftKeeper keeper;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<PutBack?>(
    valueListenable: keeper.putBack,
    builder: (context, putBack, _) {
      if (putBack == null) return const SizedBox.shrink();
      final back = putBack.count > 0;
      return Padding(
        key: const ValueKey('put-back-notice'),
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NLNotice(
              kind: NLNoticeKind.info,
              icon: Icons.history_rounded,
              text: [
                if (back)
                  context.tr(
                    'Answers you had not saved are back. Check them, then save.',
                  ),
                if (putBack.changed > 0)
                  context.tr(
                    'Some of your unsaved answers were left out: they were changed or locked meanwhile.',
                  ),
              ].join(' '),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                key: const ValueKey('put-back-action'),
                onPressed: back ? keeper.undoPutBack : keeper.dismiss,
                icon: Icon(
                  back ? Icons.undo_rounded : Icons.check_rounded,
                  size: 18,
                ),
                label: Text(context.tr(back ? 'Remove them' : 'OK')),
              ),
            ),
          ],
        ),
      );
    },
  );
}
