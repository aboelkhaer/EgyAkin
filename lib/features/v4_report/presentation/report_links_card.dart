import 'dart:async';

import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/theme/new_look/new_look.dart';
import '../../../app/utilities/translation_extension.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../domain/report_link.dart';
import 'report_links_cubit.dart';

/// The links made to this report, with Stop on those that still open it.
/// Needs a [ReportLinksCubit] above it. Nothing while there are none.
class ReportLinksCard extends StatefulWidget {
  const ReportLinksCard({super.key});

  @override
  State<ReportLinksCard> createState() => _ReportLinksCardState();
}

class _ReportLinksCardState extends State<ReportLinksCard> {
  static const _shownFirst = 3;

  bool _all = false;

  Future<void> _stop(ReportLink link) async {
    final cubit = context.read<ReportLinksCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final stopped = context.tr('The link no longer opens the report.');
    final failed = context.tr("Couldn't stop the link. Try again.");
    if (!await _confirm(context)) return;
    String message;
    try {
      await cubit.stop(link);
      message = stopped;
    } on PatientApiException catch (e) {
      final reason = e.message?.trim() ?? '';
      message = reason.isEmpty || reason == 'Server Error' ? failed : reason;
    }
    if (mounted) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _stopAll(int working) async {
    final cubit = context.read<ReportLinksCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final stopped = context.tr('None of the links opens the report now.');
    final failed = context.tr("Couldn't stop the links. Try again.");
    final sure = await askToDelete(
      context,
      title: context.tr('Stop all links?'),
      message: context
          .tr(
            '{count} links still open the report. None of them will. A PDF that was already downloaded stays with whoever has it.',
          )
          .replaceAll('{count}', '$working'),
      yes: context.tr('Stop all'),
      yesIcon: Icons.link_off_rounded,
    );
    if (!sure) return;
    String message;
    try {
      await cubit.stopAll();
      message = stopped;
    } on PatientApiException catch (e) {
      final reason = e.message?.trim() ?? '';
      message = reason.isEmpty || reason == 'Server Error' ? failed : reason;
    }
    if (mounted) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  static Future<bool> _confirm(BuildContext context) => askToDelete(
    context,
    title: context.tr('Stop this link?'),
    message: context.tr(
      'It will not open the report any more. A PDF that was already downloaded stays with whoever has it.',
    ),
    yes: context.tr('Stop the link'),
    yesIcon: Icons.link_off_rounded,
  );

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ReportLinksCubit, ReportLinksState>(
        builder: (context, state) {
          final links = state.links;
          if (links.isEmpty && !state.failed) return const SizedBox.shrink();
          final c = context.nl;
          final type = context.nlType;
          final shown = _all ? links : links.take(_shownFirst).toList();
          return Padding(
            padding: const EdgeInsets.only(top: 12),
            child: NLCard(
              key: const ValueKey('report-links'),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            // An administrator's links are in it too.
                            context.tr('Links to this report'),
                            style: type.label.copyWith(
                              fontWeight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                        ),
                      ),
                      if (state.working > 1)
                        state.stoppingAll
                            ? Padding(
                                padding: const EdgeInsets.all(14),
                                child: SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: c.accent,
                                  ),
                                ),
                              )
                            : _TextAction(
                                key: const ValueKey('report-links-stop-all'),
                                icon: Icons.link_off_rounded,
                                label: context.tr('Stop all'),
                                danger: true,
                                onPressed: () =>
                                    unawaited(_stopAll(state.working)),
                              ),
                    ],
                  ),
                  if (state.failed)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.tr("Couldn't load the links."),
                            style: type.small.copyWith(color: c.muted),
                          ),
                        ),
                        _TextAction(
                          key: const ValueKey('report-links-retry'),
                          icon: Icons.refresh_rounded,
                          label: context.tr('Try again'),
                          onPressed: () => unawaited(
                            context.read<ReportLinksCubit>().load(),
                          ),
                        ),
                      ],
                    ),
                  for (final (i, link) in shown.indexed) ...[
                    if (i > 0) Divider(height: 1, color: c.hairline),
                    _LinkRow(
                      key: ValueKey('report-link-${link.id}'),
                      link: link,
                      stopping: state.stopping.contains(link.id),
                      onStop: () => unawaited(_stop(link)),
                    ),
                  ],
                  if (shown.length < links.length)
                    _TextAction(
                      key: const ValueKey('report-links-all'),
                      icon: Icons.expand_more_rounded,
                      label: '${context.tr('Show all')} (${links.length})',
                      onPressed: () => setState(() => _all = true),
                    ),
                ],
              ),
            ),
          );
        },
      );
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    super.key,
    required this.link,
    required this.stopping,
    required this.onStop,
  });

  final ReportLink link;
  final bool stopping;
  final VoidCallback onStop;

  String? _until(BuildContext context) {
    final (text, date) = switch (link.status) {
      ReportLinkStatus.active => ('Open until {date}', link.expiresAt),
      ReportLinkStatus.expired => ('Expired on {date}', link.expiresAt),
      ReportLinkStatus.revoked => ('Stopped on {date}', link.revokedAt),
      ReportLinkStatus.stopped => (null, null),
    };
    if (text == null) {
      return context.tr('Closed: its sender no longer owns this patient');
    }
    if (date == null) return null;
    return context
        .tr(text)
        .replaceAll('{date}', context.nlDates('d MMM').format(date));
  }

  /// Who made it, who it went to and what it opens, to tell it from the
  /// others.
  List<String> _about(BuildContext context) => [
    if (link.sentTo case final name?)
      context.tr('To {name}').replaceAll('{name}', '\u2068$name\u2069'),
    if (link.sharedBy case final name?)
      context.tr('Made by {name}').replaceAll('{name}', '\u2068$name\u2069'),
    [
      context.tr(link.forPatient ? 'For the patient' : 'For a doctor'),
      ?link.episodeName,
      if (link.nameHidden) context.tr("without the patient's name"),
      if (link.withConsultations) context.tr('with the consultations'),
    ].join(' · '),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final small = type.small.copyWith(color: c.muted);
    final code = link.code;
    final made = link.createdAt;
    final (label, ink, fill) = switch (link.status) {
      ReportLinkStatus.active => ('Works', c.success, c.successFill),
      ReportLinkStatus.expired => ('Expired', c.muted, c.segmentTrack),
      ReportLinkStatus.revoked => ('Turned off', c.danger, c.dangerFill),
      ReportLinkStatus.stopped => ('Closed', c.muted, c.segmentTrack),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(
            link.byEmail
                ? Icons.mail_outline_rounded
                : link.copied
                ? Icons.copy_rounded
                : Icons.share_outlined,
            size: 20,
            color: c.muted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      [
                        context.tr(
                          link.byEmail
                              ? 'Sent by e-mail'
                              : link.copied
                              ? 'Copied link'
                              : 'Shared link',
                        ),
                        if (made != null)
                          context.nlDates('d MMM, h:mm a').format(made),
                      ].join(' · '),
                      style: type.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: BorderRadius.circular(
                          NewLookMetrics.pillRadius,
                        ),
                      ),
                      child: Text(
                        context.tr(label),
                        style: type.small.copyWith(fontSize: 12, color: ink),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                for (final line in _about(context)) Text(line, style: small),
                if (_until(context) case final until?)
                  Text(until, style: small),
                if (code != null)
                  Text(
                    // The code reads left to right in Arabic too.
                    '${context.tr('Code')} \u2066$code\u2069',
                    style: small,
                  ),
              ],
            ),
          ),
          if (link.isActive)
            stopping
                ? Padding(
                    padding: const EdgeInsets.all(14),
                    child: SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: c.accent,
                      ),
                    ),
                  )
                : _TextAction(
                    icon: Icons.link_off_rounded,
                    key: ValueKey('report-link-stop-${link.id}'),
                    label: context.tr('Stop'),
                    danger: true,
                    onPressed: onStop,
                  ),
        ],
      ),
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.danger = false,
  });

  final IconData? icon;

  final String label;
  final VoidCallback onPressed;
  final bool danger;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onPressed,
    icon: icon == null ? null : Icon(icon, size: 18),
    style: TextButton.styleFrom(
      foregroundColor: danger ? context.nl.danger : context.nl.accent,
      minimumSize: const Size(48, 44),
      textStyle: context.nlType.label,
    ),
    label: Text(label),
  );
}
