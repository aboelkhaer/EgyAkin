import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../../v4_form/domain/form_models.dart';
import '../../../v4_form/domain/form_status.dart';

/// One section of what is being submitted: how many of its questions have
/// an answer.
class SubmittedSection {
  const SubmittedSection({
    required this.id,
    required this.name,
    required this.answered,
    required this.total,
    this.progress = SectionProgress.partial,
    this.afterDischarge = false,
  });

  final String id;
  final String name;
  final int answered;
  final int total;

  /// The Data tab's own state, so the two never tick differently.
  final SectionProgress progress;

  /// Filled in once the patient left.
  final bool afterDischarge;

  /// The sections of the episode's form that apply to this patient. Sections
  /// of dated records (labs, sessions) hold no answers of their own.
  static List<SubmittedSection> of(
    PatientForm form, {
    String language = 'en',
    Set<String> activeClassifications = const {},
  }) {
    final reader = FormReader(
      form,
      activeClassifications: activeClassifications,
    );
    return [
      for (final s in form.sections)
        if (reader.summaryOf(s) case final sum
            when sum.visible && sum.total > 0)
          SubmittedSection(
            id: s.id,
            name: s.nameFor(language),
            answered: sum.answered,
            total: sum.total,
            progress: sum.progress,
            afterDischarge: s.afterDischarge,
          ),
    ];
  }
}

/// "What you are submitting": the sections with their answered counts, in
/// two columns, so the doctor sees the case before the final submit.
class SubmittedSectionsCard extends StatelessWidget {
  const SubmittedSectionsCard({
    super.key,
    required this.sections,
  });

  final List<SubmittedSection> sections;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;

    Widget row(SubmittedSection s) => Padding(
      key: ValueKey('submitted-section-${s.id}'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            switch (s.progress) {
              SectionProgress.complete => Icons.check_circle_rounded,
              SectionProgress.partial => Icons.incomplete_circle_rounded,
              _ => Icons.radio_button_unchecked_rounded,
            },
            size: 18,
            color: s.progress == SectionProgress.complete ? c.success : c.muted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: NLOwnText(s.name, style: type.small.copyWith(color: c.text)),
          ),
          const SizedBox(width: 8),
          Text(
            s.afterDischarge && s.progress == SectionProgress.notStarted
                ? context.tr('After discharge')
                : s.progress == SectionProgress.notStarted
                ? context.tr('Not started')
                : context
                      .tr('{n} of {total} answered')
                      .replaceAll('{n}', '${s.answered}')
                      .replaceAll('{total}', '${s.total}'),
            style: type.small.copyWith(color: c.muted),
          ),
        ],
      ),
    );

    final half = (sections.length + 1) ~/ 2;
    Widget column(Iterable<SubmittedSection> part) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: part.map(row).toList(),
    );
    return NLCard(
      key: const ValueKey('submitted-sections'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('What you are submitting'),
            style: type.label.copyWith(
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: column(sections.take(half))),
              const SizedBox(width: 24),
              Expanded(child: column(sections.skip(half))),
            ],
          ),
        ],
      ),
    );
  }
}
