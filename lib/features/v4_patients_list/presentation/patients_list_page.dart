import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/shared/widgets/case_status_view.dart';
import 'package:egy_akin/app/shared/functions/follow_up_words.dart';
import 'package:egy_akin/app/shared/widgets/no_access_view.dart';
import 'package:egy_akin/app/shared/widgets/desktop/app_data_table.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_patient_api/patient_api_models.dart';
import '../../v4_patient_file/presentation/registry_names.dart';
import '../../v4_research/presentation/snapshot_study.dart' show StudyBadge;
import 'patients_list_cubit.dart';

/// A v4 patients list (`GET v4/patients` with filters), e.g. Follow-up due
/// from the home Tools entry. Needs a [PatientsListCubit] above it.
class V4PatientsListScreen extends StatelessWidget {
  const V4PatientsListScreen({
    super.key,
    required this.title,
    required this.onOpen,
    this.emptyTitle,
    this.emptyHint,
    this.header,
    this.emptyAction,
  });

  final String title;
  final ValueChanged<String> onOpen;
  final String? emptyTitle;
  final String? emptyHint;

  /// Above the list, e.g. active filter chips (P2-F7).
  final Widget? header;

  /// Under the empty state (e.g. "Clear filters").
  final Widget? emptyAction;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final desktop = context.isDesktopLayout;
    return NLPageScaffold(
      title: title,
      maxWidth: 760,
      desktopMaxWidth: ContentWidth.dashboard,
      child: BlocBuilder<PatientsListCubit, PatientsListState>(
        builder: (context, s) {
          final cubit = context.read<PatientsListCubit>();
          var children = <Widget>[
            if (header != null) ...[header!, const SizedBox(height: 12)],
          ];
          if (s.loading) {
            children.add(
              const NLSkeleton(
                key: ValueKey('patients-skeleton'),
                kind: NLSkeletonKind.people,
                count: 5,
                padding: EdgeInsets.zero,
              ),
            );
          } else if (s.failed ? NoAccessView.ofAccount(context) : null
              case final closed?) {
            children = [closed];
          } else if (s.failed) {
            children.addAll([
              NLNotice(
                text: context.tr("Couldn't load. Try again."),
                kind: NLNoticeKind.warning,
                icon: Icons.warning_amber_rounded,
              ),
              const SizedBox(height: 12),
              NLSecondaryButton(
                key: const ValueKey('patients-retry'),
                icon: Icons.refresh_rounded,
                label: context.tr('Retry'),
                onPressed: cubit.load,
              ),
            ]);
          } else if (s.items.isEmpty) {
            children.add(
              Padding(
                key: const ValueKey('patients-empty'),
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    Icon(Icons.inbox_outlined, size: 40, color: c.muted),
                    const SizedBox(height: 10),
                    Text(
                      emptyTitle ?? context.tr('No patients here.'),
                      textAlign: TextAlign.center,
                      style: type.label.copyWith(color: c.text),
                    ),
                    if (emptyHint != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        emptyHint!,
                        textAlign: TextAlign.center,
                        style: type.small.copyWith(color: c.muted),
                      ),
                    ],
                    if (emptyAction != null) ...[
                      const SizedBox(height: 12),
                      emptyAction!,
                    ],
                  ],
                ),
              ),
            );
          } else {
            if (s.total != null) {
              children.add(
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    s.total == 1
                        ? context.tr('1 patient')
                        : context.trCount('{n} patients', s.total!),
                    style: type.small.copyWith(color: c.muted),
                  ),
                ),
              );
            }
            if (desktop) {
              children.add(PatientsTable(items: s.items, onOpen: onOpen));
            } else {
              children.addAll([
                for (final p in s.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PatientListRow(item: p, onTap: () => onOpen(p.id)),
                  ),
              ]);
            }
            if (s.hasMore) {
              if (desktop) children.add(const SizedBox(height: 12));
              if (s.moreFailed) {
                children.addAll([
                  NLNotice(
                    key: const ValueKey('patients-more-failed'),
                    text: context.tr("Couldn't load. Try again."),
                    kind: NLNoticeKind.warning,
                    icon: Icons.warning_amber_rounded,
                  ),
                  const SizedBox(height: 10),
                ]);
              }
              final more = NLSecondaryButton(
                key: const ValueKey('patients-more'),
                label: context.tr('Show more'),
                icon: Icons.expand_more_rounded,
                onPressed: s.loadingMore ? null : cubit.loadMore,
              );
              children.add(
                desktop
                    ? Align(child: SizedBox(width: 240, child: more))
                    : more,
              );
            }
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          );
        },
      ),
    );
  }
}

/// Desktop: the patients as one table across the page (patient, age and
/// sex, hospital, registries, follow-up, studies, completeness). A row opens
/// the file.
class PatientsTable extends StatelessWidget {
  const PatientsTable({super.key, required this.items, required this.onOpen});

  final List<PatientListItem> items;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final cell = type.small.copyWith(color: c.text);
    final muted = type.small.copyWith(color: c.muted);
    Widget text(String? value) => NLOwnText(
      value == null || value.isEmpty ? '—' : value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: value == null || value.isEmpty ? muted : cell,
    );
    return Container(
      key: const ValueKey('patients-table'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
        border: Border.all(color: c.hairline),
      ),
      child: AppDataTable(
        semanticLabel: context.tr('Patients'),
        columns: [
          AppTableColumn(context.tr('Patient'), flex: 22, minWidth: 200),
          AppTableColumn(context.tr('Age · Sex'), width: 110),
          AppTableColumn(context.tr('Hospital'), flex: 16, minWidth: 150),
          AppTableColumn(context.tr('Registries'), flex: 22, minWidth: 180),
          AppTableColumn(context.tr('Status'), width: 120),
          AppTableColumn(context.tr('Follow-up'), width: 120),
          AppTableColumn(context.tr('Studies'), flex: 10, minWidth: 110),
          AppTableColumn(context.tr('Complete'), width: 90, alignEnd: true),
        ],
        onRowTap: (i) => onOpen(items[i].id),
        rows: [
          for (final p in items)
            [
              Row(
                key: ValueKey('patient-row-${p.id}'),
                children: [
                  if (!p.isOwner) ...[
                    Icon(Icons.lock_outline_rounded, size: 14, color: c.muted),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(
                      p.name == null
                          ? context.tr('Case #{id}').replaceAll('{id}', p.id)
                          : context.nameInLine(p.name!),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.label.copyWith(
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                  ),
                ],
              ),
              text(
                [
                  if (p.age != null)
                    context.trCount('{n} y', p.age!),
                  if (p.gender != null)
                    context.tr(p.gender == 'female' ? 'Female' : 'Male'),
                ].join(' · '),
              ),
              text(p.hospital),
              text(
                p.episodes
                    .map((e) => registryWithStage(context, p.episodes, e))
                    .join(', '),
              ),
              p.caseStatus == null
                  ? text(null)
                  : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _Chip(
                        key: ValueKey('patient-status-${p.id}'),
                        label: context.tr(
                          p.outcomeMissing
                              ? 'Outcome missing'
                              : CaseStatus.parse(p.caseStatus).label,
                        ),
                        color: p.outcomeMissing ? c.warning : null,
                        fill: p.outcomeMissing ? c.warningFill : null,
                      ),
                    ),
              p.followUpDate == null
                  ? text(null)
                  : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _FollowUpChip(
                        item: p,
                        later: context.nlDates('d MMM').format(p.followUpDate!),
                      ),
                    ),
              text(p.studyBadges.join(', ')),
              p.completeness?.percent == null
                  ? text(null)
                  : Text(
                      '${p.completeness!.percent}%',
                      textDirection: TextDirection.ltr,
                      style: type.label.copyWith(
                        fontWeight: FontWeight.w700,
                        color: p.completeness?.minimumComplete == false
                            ? c.warning
                            : c.text,
                      ),
                    ),
            ],
        ],
      ),
    );
  }
}

/// One patient: name (masked by the server for non-owners), age, gender,
/// episodes, completeness and follow-up date.
class PatientListRow extends StatelessWidget {
  const PatientListRow({super.key, required this.item, required this.onTap});

  /// The registries named on a card; the rest are a "+2".
  static const shownRegistries = 2;

  final PatientListItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final p = item;
    final details = [
      if (p.age != null) context.trCount('{n} y', p.age!),
      if (p.gender != null)
        context.tr(p.gender == 'female' ? 'Female' : 'Male'),
      ?p.hospital,
    ].join(' · ');
    final percent = p.completeness?.percent;
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
      child: InkWell(
        key: ValueKey('patient-row-${p.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
            border: Border.all(color: c.hairline),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (!p.isOwner) ...[
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 14,
                            color: c.muted,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            p.name == null
                                ? context
                                      .tr('Case #{id}')
                                      .replaceAll('{id}', p.id)
                                : context.nameInLine(p.name!),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.label.copyWith(
                              fontWeight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (details.isNotEmpty)
                      NLOwnText(
                        details,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.small.copyWith(
                          fontSize: 12,
                          color: c.muted,
                        ),
                      ),
                    if (p.caseStatus != null ||
                        p.episodes.isNotEmpty ||
                        p.followUpDate != null ||
                        p.studyBadges.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          // The follow-up chip says it, and since when.
                          if (p.caseStatus case final status?
                              when p.followUpDate == null || !p.followUpDue)
                            _Chip(
                              key: ValueKey('patient-status-${p.id}'),
                              label: context.tr(CaseStatus.parse(status).label),
                            ),
                          if (p.outcomeMissing)
                            _Chip(
                              label: context.tr('Outcome missing'),
                              color: c.warning,
                              fill: c.warningFill,
                            ),
                          // A few names, then how many more: a patient in
                          // many registries keeps a card like the others.
                          for (final e in p.episodes.take(shownRegistries))
                            _Chip(
                              label: registryWithStage(context, p.episodes, e),
                            ),
                          if (p.episodes.length > shownRegistries)
                            Semantics(
                              label: context.trCount(
                                '{n} registries',
                                p.episodes.length,
                              ),
                              excludeSemantics: true,
                              child: _Chip(
                                key: ValueKey('patient-more-${p.id}'),
                                label:
                                    '\u2066+${p.episodes.length - shownRegistries}\u2069',
                                color: c.muted,
                              ),
                            ),
                          if (p.followUpDate != null)
                            _FollowUpChip(
                              item: p,
                              later: context
                                  .tr('Follow-up {date}')
                                  .replaceAll(
                                    '{date}',
                                    context
                                        .nlDates('d MMM')
                                        .format(p.followUpDate!),
                                  ),
                            ),
                          for (final s in p.studyBadges)
                            StudyBadge(
                              key: ValueKey('study-badge-$s'),
                              label: s,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (percent != null) ...[
                const SizedBox(width: 10),
                Text(
                  '$percent%',
                  textDirection: TextDirection.ltr,
                  style: type.label.copyWith(
                    fontWeight: FontWeight.w700,
                    color: p.completeness?.minimumComplete == false
                        ? c.warning
                        : c.text,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// When the follow-up is due, from a week before it: red once it is overdue.
/// Earlier than that, just the date ([later]).
class _FollowUpChip extends StatelessWidget {
  const _FollowUpChip({required this.item, required this.later});

  final PatientListItem item;
  final String later;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final due = item.followUpDue
        ? followUpWords(context, item.followUpDate)
        : null;
    return switch (due?.when) {
      FollowUpWhen.overdue => _Chip(
        label: due!.text,
        color: c.danger,
        fill: c.dangerFill,
      ),
      FollowUpWhen.today => _Chip(
        label: due!.text,
        color: c.warning,
        fill: c.warningFill,
      ),
      FollowUpWhen.coming => _Chip(label: due!.text, color: c.muted),
      null => _Chip(label: later),
    };
  }
}

class _Chip extends StatelessWidget {
  const _Chip({super.key, required this.label, this.color, this.fill});

  final String label;
  final Color? color;
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: fill ?? c.segmentTrack,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: context.nlType.small.copyWith(
          fontSize: 12,
          color: color ?? c.text,
        ),
      ),
    );
  }
}
