import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';

/// Placeholders for the outcome fields while they load.
class OutcomeLoadingShimmer extends StatelessWidget {
  final bool isDark;
  final int itemCount;

  const OutcomeLoadingShimmer({
    super.key,
    required this.isDark,
    this.itemCount = 6,
  });

  @override
  Widget build(BuildContext context) => NLSkeleton(
    kind: NLSkeletonKind.form,
    count: itemCount,
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
    isDark: isDark,
  );
}
