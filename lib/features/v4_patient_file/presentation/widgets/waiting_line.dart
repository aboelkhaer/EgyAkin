import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';

/// "Not calculable yet · 5", with an arrow that opens the values under it.
class WaitingLine extends StatelessWidget {
  const WaitingLine({
    super.key,
    required this.count,
    required this.open,
    required this.onTap,
  });

  final int count;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      expanded: open,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: NewLookMetrics.minTap),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${context.tr('Not calculable yet')} · $count',
                  style: context.nlType.small.copyWith(color: c.muted),
                ),
              ),
              Icon(
                open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                size: 20,
                color: c.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
