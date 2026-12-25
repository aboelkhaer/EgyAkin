import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_form/domain/form_models.dart';
import '../../v4_form/presentation/data_tab_cubit.dart';
import '../../v4_form/presentation/section_form.dart';

/// The study's own questions as one list, open to answer: no folders to go
/// through, and "Complete" only when every one of them is answered.
class StudyQuestionsList extends StatelessWidget {
  const StudyQuestionsList({super.key, this.canEdit = true});

  final bool canEdit;

  /// The admissions to answer in: the open ones, else all, to read.
  static List<DataEpisode> _shown(DataTabState state) {
    final open = state.episodes.where((e) => e.isOpen).toList();
    return open.isEmpty ? state.episodes : open;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DataTabCubit, DataTabState>(
      builder: (context, state) {
        final cubit = context.read<DataTabCubit>();
        if (state.isLoading) return const _Loading();
        final episodes = _shown(state);
        // The patient's own answers belong to no admission: once only.
        final shared = episodes.any((e) => e.id == state.patientLevelEpisodeId)
            ? state.patientLevelEpisodeId
            : episodes.firstOrNull?.id;
        var answered = 0, total = 0, waiting = false;
        final groups = <Widget>[];
        for (final e in episodes) {
          final load = state.forms[e.id];
          if (load is EpisodeFormFailed) {
            waiting = true;
            groups.add(_Retry(onRetry: () => cubit.retry(e.id)));
            continue;
          }
          final reader = cubit.readerFor(e.id);
          if (reader == null) {
            waiting = true;
            groups.add(const _Loading());
            continue;
          }
          final sections = [
            for (final s in reader.form.sections)
              if (!s.isPatientLevel || e.id == shared)
                if (reader.summaryOf(s) case final sum
                    when sum.visible && (sum.total > 0 || s.repeating))
                  (s, sum),
          ];
          if (sections.isEmpty) continue;
          for (final (_, sum) in sections) {
            answered += sum.answered;
            total += sum.total;
          }
          groups.add(
            _Episode(
              key: ValueKey('study-questions-${e.id}'),
              episode: e,
              named: episodes.length > 1,
              sections: [for (final (s, _) in sections) s],
              canEdit: canEdit,
            ),
          );
        }
        if (groups.isEmpty) {
          return NLNotice(
            key: const ValueKey('study-no-questions'),
            text: context.tr('This study has no questions of its own.'),
            kind: NLNoticeKind.info,
            icon: Icons.info_outline_rounded,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!waiting && total > 0) ...[
              _Progress(answered: answered, total: total),
              const SizedBox(height: 12),
            ],
            for (final g in groups) ...[g, const SizedBox(height: 12)],
          ],
        );
      },
    );
  }
}

class _Episode extends StatelessWidget {
  const _Episode({
    super.key,
    required this.episode,
    required this.named,
    required this.sections,
    required this.canEdit,
  });

  final DataEpisode episode;

  /// With more than one admission, each list says which one it is.
  final bool named;
  final List<FormSection> sections;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final cubit = context.read<DataTabCubit>();
    final lang = context.currentLocale?.languageCode ?? 'en';
    return NLCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (named) ...[
            NLCardTitle(episode.name, icon: Icons.folder_open_rounded),
            const SizedBox(height: 8),
          ],
          for (final (i, s) in sections.indexed) ...[
            if (i > 0) const SizedBox(height: 16),
            if (sections.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: NLOwnText(
                  s.nameFor(lang),
                  style: context.nlType.small.copyWith(
                    fontWeight: FontWeight.w600,
                    color: c.muted,
                  ),
                ),
              ),
            SectionFormView(
              key: ValueKey('study-section-${episode.id}-${s.id}'),
              episodeId: episode.id,
              sectionId: s.id,
              canEdit: canEdit && cubit.canEditSection(episode.id, s.id),
              saveWhenChanged: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.answered, required this.total});

  final int answered;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final done = answered >= total;
    return Row(
      key: const ValueKey('study-progress'),
      children: [
        Icon(
          done
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 18,
          color: done ? c.success : c.warning,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            done
                ? context.tr('Complete')
                : context
                      .tr('{n} of {total} answered')
                      .replaceAll('{n}', '$answered')
                      .replaceAll('{total}', '$total'),
            style: context.nlType.small.copyWith(
              fontWeight: FontWeight.w600,
              color: c.text,
            ),
          ),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 32),
    child: Center(
      child: SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2.5),
      ),
    ),
  );
}

class _Retry extends StatelessWidget {
  const _Retry({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NLNotice(
        text: context.tr("Couldn't load. Try again."),
        kind: NLNoticeKind.warning,
        icon: Icons.warning_amber_rounded,
      ),
      const SizedBox(height: 8),
      NLSecondaryButton(
        icon: Icons.refresh_rounded,
        label: context.tr('Retry'),
        onPressed: onRetry,
      ),
    ],
  );
}
