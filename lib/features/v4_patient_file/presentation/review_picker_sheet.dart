import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart'
    show showCentersSheet;
import '../domain/patient_overview.dart';
import 'registry_names.dart';

/// "9 missing" or "Nothing missing"; null when the server did not say.
String? missingText(BuildContext context, PatientEpisode e) =>
    switch (e.completeness?.missingCount) {
      null => null,
      0 => context.tr('Nothing missing'),
      final n => context.tr('{n} missing').replaceAll('{n}', '$n'),
    };

/// Which open registry to review: each one with what it misses.
Future<PatientEpisode?> showReviewPicker(
  BuildContext context,
  PatientOverview overview,
) => showCentersSheet<PatientEpisode>(
  context,
  builder: (sheetContext) {
    final c = sheetContext.nl;
    final type = sheetContext.nlType;
    return SingleChildScrollView(
      key: const ValueKey('review-picker'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            sheetContext.tr('Which registry do you want to review?'),
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sheetContext.tr('Each registry is reviewed and submitted alone.'),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 8),
          for (final e in overview.openRegistries)
            ListTile(
              key: ValueKey('review-pick-${e.id}'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.fact_check_outlined, color: c.accent),
              title: Text(
                registryName(sheetContext, overview.episodes, e),
                style: type.label.copyWith(color: c.text),
              ),
              subtitle: switch (missingText(sheetContext, e)) {
                final text? => Text(
                  text,
                  style: type.small.copyWith(
                    color: e.completeness?.missingCount == 0
                        ? c.success
                        : c.warning,
                  ),
                ),
                null => null,
              },
              trailing: Icon(
                Directionality.of(sheetContext) == TextDirection.rtl
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                color: c.muted,
              ),
              onTap: () => Navigator.of(sheetContext).pop(e),
            ),
        ],
      ),
    );
  },
);
