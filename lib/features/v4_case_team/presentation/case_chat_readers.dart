import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';

/// Under the header of a case's chat: who reads it.
class CaseChatReaders extends StatelessWidget {
  const CaseChatReaders({super.key});

  @override
  Widget build(BuildContext context) => NewLookTheme(
    child: Builder(
      builder: (context) {
        final c = context.nl;
        return Container(
          key: const ValueKey('case-chat-readers'),
          width: double.infinity,
          color: c.infoFill,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(Icons.visibility_outlined, size: 16, color: c.info),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr(
                    'The case’s doctor, its team and the administrators read this chat. Add a colleague from Care team in the patient’s file.',
                  ),
                  style: context.nlType.small.copyWith(
                    fontSize: 12.5,
                    color: c.text,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
