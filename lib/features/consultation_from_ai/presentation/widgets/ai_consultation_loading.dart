import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';

class AiConsultationLoadingList extends StatelessWidget {
  final bool isDark;
  final int count;

  const AiConsultationLoadingList({
    super.key,
    required this.isDark,
    this.count = 4,
  });

  @override
  Widget build(BuildContext context) => NLSkeleton(
    kind: NLSkeletonKind.cards,
    count: count,
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
    isDark: isDark,
  );
}
