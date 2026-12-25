import '../../../../../exports.dart';

String criticalCaseName(BuildContext context, CriticalCaseModel item) {
  final name = item.name?.trim() ?? '';
  return name.isNotEmpty
      ? name
      : context.tr('Patient #{id}').replaceAll('{id}', '${item.patientId}');
}

/// The alert, and how many more the case has.
String criticalCaseWords(BuildContext context, CriticalCaseModel item) => [
  item.title ?? item.message ?? '',
  if ((item.more ?? 0) > 0)
    context.tr('More alerts: {n}').replaceAll('{n}', '${item.more}'),
].where((words) => words.isNotEmpty).join(' · ');

/// How far a draft is: "10% complete · 52 missing". A server without these
/// numbers gives "3 of 37 sections".
String draftProgressWords(BuildContext context, PatientHomeDataModel draft) {
  final percent = draft.completenessPercent;
  final missing = draft.missingCount ?? 0;
  final total = draft.sectionsTotal ?? 0;
  return [
    if (percent != null)
      context.tr('{n}% complete').replaceAll('{n}', '${percent.round()}')
    else if (draft.sectionsCompleted != null && total > 0)
      '${draft.sectionsCompleted} ${context.tr(AppStrings.ofSections)} $total '
          '${context.tr(AppStrings.sectionsLabel)}',
    if (missing > 0)
      context.tr('{n} missing').replaceAll('{n}', '$missing'),
  ].join(' · ');
}
