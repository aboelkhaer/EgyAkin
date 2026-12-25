import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../domain/ai_draft.dart';

/// Beside the button that sends: what this reading takes, before it is
/// taken. Empty until the server said it.
class AiPriceLine extends StatelessWidget {
  const AiPriceLine({super.key, required this.next});

  final AiNextPrice? next;

  @override
  Widget build(BuildContext context) {
    final p = next;
    if (p == null) return const SizedBox.shrink();
    final c = context.nl;
    final daily = p.freeDaily ?? 0;
    final text = p.free
        ? daily > 0 && p.freeLeftToday != null
              ? context
                    .tr('Free today: {left} of {total} left')
                    .replaceAll('{left}', '${p.freeLeftToday}')
                    .replaceAll('{total}', '$daily')
              : context.tr('Free')
        : p.creditCost == 0
        ? context.tr('Free')
        : p.creditCost == 1
        ? context
              .tr('Takes 1 credit · you have {balance}')
              .replaceAll('{balance}', '${p.balance}')
        : context
              .tr('Takes {n} credits · you have {balance}')
              .replaceAll('{n}', '${p.creditCost}')
              .replaceAll('{balance}', '${p.balance}');
    final ink = p.isShort ? c.warning : c.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        key: const ValueKey('ai-price'),
        children: [
          Icon(
            p.isShort ? Icons.warning_amber_rounded : Icons.toll_outlined,
            size: 18,
            color: ink,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: context.nlType.small.copyWith(color: ink)),
          ),
        ],
      ),
    );
  }
}
