import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/shared/functions/chat_text_direction.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../domain/patient_overview.dart';

/// A registry's name among the patient's [all] episodes: "CKD · G3b", and
/// "AKI · Dec 2026" for one that ends with its submit, so a second admission
/// never reads the same. Two in one month have the day too.
String registryName(
  BuildContext context,
  Iterable<PatientEpisode> all,
  PatientEpisode e, {
  bool stage = true,
  bool badge = false,
}) {
  final start = _startOf(context, all, e);
  return [
    if (stage) registryWithStage(context, all, e) else e.name,
    ?start,
    if (badge) ?e.badge,
  ].join(' · ');
}

/// "CKD · G3a", or "CKD stage before this AKI: G3a" while an AKI is open.
String registryWithStage(
  BuildContext context,
  Iterable<PatientEpisode> all,
  PatientEpisode e,
) {
  final before = e.stageBeforeAki(all);
  return before != null
      ? context
            .tr('CKD stage before this AKI: {stage}')
            .replaceAll('{stage}', before)
      : [e.name, ?e.stageLabel].join(' · ');
}

String? _startOf(
  BuildContext context,
  Iterable<PatientEpisode> all,
  PatientEpisode e,
) {
  final start = e.startedAt;
  if (start == null || e.isPopulation) return null;
  final same = [
    for (final o in all)
      if (o.id != e.id && o.name == e.name && !o.isPopulation) o.startedAt,
  ];
  if (e.endsOn != 'submit' && same.isEmpty) return null;
  final sameMonth = same.any(
    (d) => d != null && d.year == start.year && d.month == start.month,
  );
  return context.nlDates(sameMonth ? 'd MMM yyyy' : 'MMM yyyy').format(start);
}

/// Whose case a page is about: "Ahmed Ali · 58 y · AKI · Dec 2026". In Arabic
/// each part is isolated, else a Latin name pulls the age away from "سنة"; in
/// English an Arabic name is, else it takes the age to its other side.
String patientLine(
  BuildContext context, {
  required String name,
  int? age,
  String? registry,
}) {
  final rtl = Directionality.of(context) == TextDirection.rtl;
  final parts = [
    !rtl && NLOwnText.directionOf(name) == TextDirection.rtl
        ? ChatTextDirection.isolate(name)
        : name,
    if (age != null) context.trCount('{n} y', age),
    ?registry,
  ];
  return rtl
      ? parts.map(ChatTextDirection.isolate).join(' · ')
      : parts.join(' · ');
}

/// The patient's name, or "Patient #45" where the server hides it.
String patientNameOf(BuildContext context, PatientOverview o) =>
    o.name ?? context.tr('Patient #{id}').replaceAll('{id}', o.id);

/// [patientLine] of a patient's file, with the open registries.
String patientLineOf(BuildContext context, PatientOverview o) {
  final registries = [
    for (final e in o.openRegistries) registryName(context, o.episodes, e),
  ];
  return patientLine(
    context,
    name: patientNameOf(context, o),
    age: o.age,
    registry: registries.isEmpty ? null : registries.join(' · '),
  );
}
