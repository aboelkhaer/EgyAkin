import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';

/// Small muted info pill, e.g. "beta" (spec 3.1).
class RegistryBadge extends StatelessWidget {
  const RegistryBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: c.infoFill,
        borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
      ),
      child: Text(
        label,
        style: context.nlType.small.copyWith(fontSize: 11, color: c.info),
      ),
    );
  }
}
