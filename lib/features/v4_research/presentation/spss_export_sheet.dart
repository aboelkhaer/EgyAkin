import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:share_plus/share_plus.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_form/presentation/widgets/v4_question_field.dart'
    show LongOptionPicker;
import '../../v4_medications/presentation/medicine_editor_sheet.dart'
    show OptionPill;
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/research_api.dart';
import 'snapshot_study.dart' show ResearchTrack;

/// Opens the own-cases SPSS export (spec 5.4).
Future<void> showSpssExportSheet(
  BuildContext context,
  ResearchApi api, {
  Map<String, Object?> filters = const {},
  int? filteredCount,
}) =>
    showCentersSheet<void>(
      context,
      builder: (_) => NewLookTheme(
        child: SpssExportSheet(
          api: api,
          filters: filters,
          filteredCount: filteredCount,
        ),
      ),
    );

/// Variables (all / pick sections), labs wide or long, dates exact or
/// relative, the missing codes; Build → "Ready: N cases, M variables"
/// with Share / Open. No identity in the file, even for the owner.
class SpssExportSheet extends StatefulWidget {
  const SpssExportSheet({
    super.key,
    required this.api,
    this.openUrl,
    this.shareUrl,
    this.track,
    this.filters = const {},
    this.filteredCount,
  });

  final ResearchApi api;

  /// The filters on the page the sheet opened from: the file follows them
  /// unless the doctor picks all their patients.
  final Map<String, Object?> filters;

  /// How many patients the page shows with [filters].
  final int? filteredCount;
  final Future<void> Function(String url)? openUrl;
  final Future<void> Function(String url)? shareUrl;
  final ResearchTrack? track;

  @override
  State<SpssExportSheet> createState() => _SpssExportSheetState();
}

class _SpssExportSheetState extends State<SpssExportSheet> {
  List<ExportSection> _sections = const [];
  late bool _filtered = widget.filters.isNotEmpty;
  bool _pickSections = false;
  final _picked = <String>{};
  bool _labsWide = true;
  bool _exactDates = true;
  bool _building = false;
  String? _error;
  SpssExportResult? _result;

  @override
  void initState() {
    super.initState();
    widget.api.exportSections().then((v) {
      if (mounted) setState(() => _sections = v);
    }, onError: (Object _) {});
  }

  Future<void> _build() async {
    setState(() {
      _building = true;
      _error = null;
    });
    final failed = context.tr("Couldn't build the file. Try again.");
    try {
      final r = await widget.api.buildSpssExport(
        SpssExportOptions(
          sections: _pickSections ? _picked.toList() : null,
          labsWide: _labsWide,
          exactDates: _exactDates,
          filters: _filtered ? widget.filters : const {},
        ),
      );
      final props = <String, Object>{
        'cases': r.cases,
        'variables': r.variables,
      };
      (widget.track ?? (e, p) => unawaited(AppAnalytics.track(e, p)))(
        'spss_export_built',
        props,
      );
      if (mounted) setState(() => _result = r);
    } catch (e) {
      // 429 (5 builds a minute) and 422 come with the server's reason.
      final message = e is PatientApiException &&
              (e.failure == PatientApiFailure.throttled ||
                  e.failure == PatientApiFailure.invalid)
          ? e.message
          : null;
      if (mounted) setState(() => _error = message ?? failed);
    } finally {
      if (mounted) setState(() => _building = false);
    }
  }

  Future<void> _open(String url) => (widget.openUrl ??
      (u) =>
          launchUrl(Uri.parse(u), mode: LaunchMode.externalApplication))(url);

  Future<void> _share(String url) => (widget.shareUrl ??
      (u) => SharePlus.instance.share(ShareParams(text: u)))(url);

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    Widget title(String t) => Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 6),
          child: Text(t, style: type.small.copyWith(color: c.muted)),
        );
    final r = _result;
    return SingleChildScrollView(
      key: const ValueKey('spss-export-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Export for SPSS (my patients)'),
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr(
              'One file for SPSS with your patients’ answers and a list of what each column means. No names or IDs are in it.',
            ),
            style: type.small.copyWith(color: c.muted),
          ),
          if (r != null) ...[
            const SizedBox(height: 16),
            NLNotice(
              key: const ValueKey('spss-ready'),
              text: context
                  .tr('Ready: {cases} patients, {variables} columns')
                  .replaceAll('{cases}', '${r.cases}')
                  .replaceAll('{variables}', '${r.variables}')
                  .followedBy(
                    // The version to cite, e.g. "D12 v3".
                    r.label == null
                        ? null
                        : context
                              .tr('its number when you cite it: {n}')
                              .replaceAll('{n}', r.label!),
                  ),
              kind: NLNoticeKind.success,
            ),
            if (r.fileUrl != null) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  // A computer has no list of apps to share with.
                  if (!context.isWideWindow) ...[
                    Expanded(
                    child: NLSecondaryButton(
                      key: const ValueKey('spss-share'),
                      label: context.tr('Share'),
                      leading: const Icon(Icons.ios_share_rounded, size: 18),
                      onPressed: () => _share(r.fileUrl!),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: NLPrimaryButton(
                      key: const ValueKey('spss-open'),
                      label: context.tr('Download'),
                      icon: Icons.download_rounded,
                      arrow: false,
                      onPressed: () => _open(r.fileUrl!),
                    ),
                  ),
                ],
              ),
            ],
          ] else ...[
            if (widget.filters.isNotEmpty) ...[
              title(context.tr('Patients')),
              NLSegmented(
                key: const ValueKey('spss-patients'),
                options: [
                  (widget.filteredCount ?? 0) > 0
                      ? context
                          .tr('Filtered patients ({n})')
                          .replaceAll('{n}', '${widget.filteredCount}')
                      : context.tr('Filtered patients'),
                  context.tr('All my patients'),
                ],
                selected: _filtered ? 0 : 1,
                onSelect: (i) => setState(() => _filtered = i == 0),
              ),
            ],
            title(context.tr('Questions')),
            NLSegmented(
              key: const ValueKey('spss-variables'),
              options: [context.tr('All'), context.tr('Pick sections')],
              selected: _pickSections ? 1 : 0,
              onSelect: (i) => setState(() => _pickSections = i == 1),
            ),
            if (_pickSections) ...[
              const SizedBox(height: 10),
              if (_sections.length > LongOptionPicker.threshold)
                LongOptionPicker(
                  key: const ValueKey('spss-sections-picker'),
                  pickerId: 'spss-sections',
                  multiple: true,
                  labels: [for (final s in _sections) s.nameFor(lang)],
                  selected: {
                    for (final s in _sections)
                      if (_picked.contains(s.id)) s.nameFor(lang),
                  },
                  onPick: (_) {},
                  onSetMany: (labels) => setState(() {
                    _picked
                      ..clear()
                      ..addAll([
                        for (final s in _sections)
                          if (labels.contains(s.nameFor(lang))) s.id,
                      ]);
                  }),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in _sections)
                      OptionPill(
                        key: ValueKey('spss-section-${s.id}'),
                        label: s.nameFor(lang),
                        selected: _picked.contains(s.id),
                        onTap: () => setState(
                          () => _picked.contains(s.id)
                              ? _picked.remove(s.id)
                              : _picked.add(s.id),
                        ),
                      ),
                  ],
                ),
            ],
            title(context.tr('Labs')),
            NLSegmented(
              key: const ValueKey('spss-labs'),
              options: [
                context.tr('Wide (one column per day)'),
                context.tr('Long (one row per result)'),
              ],
              selected: _labsWide ? 0 : 1,
              onSelect: (i) => setState(() => _labsWide = i == 0),
            ),
            title(context.tr('Dates')),
            NLSegmented(
              key: const ValueKey('spss-dates'),
              options: [
                context.tr('Exact'),
                context.tr('Days from the episode start'),
              ],
              selected: _exactDates ? 0 : 1,
              onSelect: (i) => setState(() => _exactDates = i == 0),
            ),
            title(context.tr('Missing codes')),
            for (final (code, label) in const [
              ('-99', 'Unknown'),
              ('-98', 'Not assessed'),
              ('-97', 'Not applicable'),
              ('-96', 'Declined'),
              ('', 'Not answered'),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 44,
                      child: Text(
                        code.isEmpty ? context.tr('empty') : code,
                        textDirection: TextDirection.ltr,
                        style: type.small.copyWith(
                          color: c.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      context.tr(label),
                      style: type.small.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              NLNotice(
                text: _error!,
                kind: NLNoticeKind.danger,
                icon: Icons.warning_amber_rounded,
              ),
            ],
            const SizedBox(height: 18),
            NLPrimaryButton(
              key: const ValueKey('spss-build'),
              label: context.tr('Prepare the file'),
              icon: Icons.table_view_outlined,
              loading: _building,
              loadingLabel: context.tr('Preparing the file…'),
              missing: [
                if (_pickSections && _picked.isEmpty) context.tr('Sections'),
              ],
              onPressed: _build,
            ),
          ],
        ],
      ),
    );
  }
}

extension on String {
  /// "Ready: 47 cases, 186 variables · D12 v3".
  String followedBy(String? more) => more == null ? this : '$this · $more';
}
