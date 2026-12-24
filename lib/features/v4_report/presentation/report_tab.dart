import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:share_plus/share_plus.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../../v4_labs/domain/lab_trends.dart';
import '../../v4_labs/presentation/lab_trend_chart.dart';
import '../data/report_links_api.dart';
import '../domain/patient_report.dart';
import '../domain/report_document.dart';
import 'report_cubit.dart';
import 'report_document_view.dart';
import 'report_links_card.dart';
import 'report_links_cubit.dart';

/// The server's own reason (owner only, too many e-mails, mail refused),
/// or null for a generic failure.
String? reportErrorMessage(Object e) {
  final m = e is PatientApiException ? e.message?.trim() : null;
  return m == null || m.isEmpty || m == 'Server Error' ? null : m;
}

/// Shares a report link through the system share sheet.
typedef ShareReportText = Future<void> Function(String text, Rect? origin);

/// The Report tab of the patient file (spec 4.9). Needs a [ReportCubit]
/// above it. Share, email and PDF show only when the report allows it
/// (the owner); everyone else sees the masked preview (G18).
class ReportTab extends StatefulWidget {
  const ReportTab({
    super.key,
    this.canEdit = true,
    this.wide = false,
    this.loadTrend,
    this.linksApi,
    this.shareText,
    this.openUrl,
    this.copyText,
  });

  /// The note can be written.
  final bool canEdit;
  final bool wide;

  /// The preview's lab chart; null leaves it out.
  final Future<LabSeries> Function(String code)? loadTrend;

  /// The links made before, to see and stop them; null leaves them out.
  final ReportLinksApi? linksApi;

  /// Defaults to the system share sheet.
  final ShareReportText? shareText;

  /// Opens the PDF link; defaults to the system browser or viewer.
  final ValueChanged<String>? openUrl;

  /// Defaults to the clipboard.
  final ValueChanged<String>? copyText;

  @override
  State<ReportTab> createState() => _ReportTabState();
}

class _ReportTabState extends State<ReportTab> {
  final _note = TextEditingController();
  final _noteFocus = FocusNode();
  final _shareKey = GlobalKey();
  bool _noteFilled = false;
  bool _busy = false;
  DateTime? _sentExpiry;
  Future<LabSeries>? _trend;
  String? _trendCode;
  ReportLinksCubit? _links;

  @override
  void initState() {
    super.initState();
    _noteFocus.addListener(() {
      if (!_noteFocus.hasFocus) {
        unawaited(_saveNote());
      }
    });
  }

  Future<void> _saveNote() async {
    final sent = _note.text;
    final saved = await context.read<ReportCubit>().saveNote(sent);
    // A name typed by someone who may not see it comes back hidden.
    if (saved != null &&
        mounted &&
        saved != sent.trim() &&
        _note.text == sent) {
      _note.text = saved;
    }
  }

  @override
  void dispose() {
    unawaited(_links?.close());
    _note.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  Future<LabSeries>? _trendFor(String? code) {
    final load = widget.loadTrend;
    if (code == null || load == null) return null;
    if (code != _trendCode) {
      _trendCode = code;
      _trend = load(code);
    }
    return _trend;
  }

  /// Made once the report says its doctor can share it.
  ReportLinksCubit? _linksCubit() {
    final api = widget.linksApi;
    if (api == null || _links != null) return _links;
    final links = ReportLinksCubit(api, context.read<ReportCubit>().patientId);
    unawaited(links.load());
    return _links = links;
  }

  Rect? _origin() {
    final box = _shareKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _problem(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _withLink(
    String channel,
    Future<void> Function(ReportShare share) use,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final share = await context.read<ReportCubit>().link(channel);
      unawaited(_links?.load());
      await use(share);
    } catch (e) {
      // 403 owner only: the server says why.
      final message = reportErrorMessage(e);
      if (mounted) {
        _problem(message ?? context.tr("Couldn't create the link. Try again."));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() => _withLink('share', (s) async {
    final text = s.text ?? s.url;
    final share =
        widget.shareText ??
        (t, origin) => SharePlus.instance.share(
          ShareParams(text: t, sharePositionOrigin: origin),
        );
    await share(text, _origin());
  });

  Future<void> _copy() => _withLink('copy', (s) async {
    final copy =
        widget.copyText ??
        (t) => unawaited(Clipboard.setData(ClipboardData(text: t)));
    copy(s.url);
    if (mounted) _problem(context.tr('Link copied'));
  });

  Future<void> _pdf() => _withLink('pdf', (s) async {
    final open =
        widget.openUrl ??
        (u) {
          final uri = Uri.tryParse(u);
          if (uri != null) {
            unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
          }
        };
    open(s.url);
  });

  Future<void> _email() async {
    final cubit = context.read<ReportCubit>();
    final expires = await showCentersSheet<DateTime?>(
      context,
      builder: (_) => _EmailSheet(send: cubit.email),
    );
    if (expires == null || !mounted) return;
    unawaited(_links?.load());
    setState(() => _sentExpiry = expires);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportCubit, ReportState>(
      builder: (context, s) {
        final report = s.report;
        if (report == null) {
          if (s.failed) {
            return _Problem(onRetry: context.read<ReportCubit>().load);
          }
          return const _Skeleton();
        }
        if (!_noteFilled) {
          _noteFilled = true;
          _note.text = report.note ?? '';
        }
        final doc = report.document;
        final preview = doc == null
            ? _Preview(report: report, trend: _trendFor(report.trendCode))
            : _DocumentPreview(
                document: doc,
                note: report.note,
                scope: s.scope,
                lang: s.lang,
                loading: s.loading,
                onScope: (v) => context.read<ReportCubit>().choose(scope: v),
                onLang: (v) => context.read<ReportCubit>().choose(lang: v),
              );
        final side = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.canEdit) ...[
              _NoteCard(
                controller: _note,
                focusNode: _noteFocus,
                status: s.note,
                error: s.noteError,
                onSave: () => unawaited(_saveNote()),
              ),
              const SizedBox(height: 12),
            ],
            if (_sentExpiry != null) ...[
              NLNotice(
                key: const ValueKey('report-email-sent'),
                text: context
                    .tr('Sent. The link expires on {date}.')
                    .replaceAll(
                      '{date}',
                      context.nlDates('d MMM').format(_sentExpiry!),
                    ),
                kind: NLNoticeKind.success,
                icon: Icons.check_circle_outline_rounded,
              ),
              const SizedBox(height: 12),
            ],
            if (report.canShare) ...[
              _Actions(
                shareKey: _shareKey,
                busy: _busy,
                onShare: _share,
                onCopy: _copy,
                onEmail: _email,
                onPdf: _pdf,
              ),
              if (_linksCubit() case final links?)
                BlocProvider.value(
                  value: links,
                  child: const ReportLinksCard(),
                ),
            ] else
              NLNotice(
                key: const ValueKey('report-owner-only'),
                text: context.tr(
                  "Only the patient's doctor can share or download this report.",
                ),
                kind: NLNoticeKind.info,
                icon: Icons.lock_outline_rounded,
              ),
          ],
        );
        if (widget.wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: preview),
              const SizedBox(width: 16),
              Expanded(flex: 2, child: side),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [preview, const SizedBox(height: 12), side],
        );
      },
    );
  }
}

String _day(BuildContext context, DateTime d) => context.nlDates().format(d);

class _Preview extends StatelessWidget {
  const _Preview({required this.report, this.trend});

  final PatientReport report;
  final Future<LabSeries>? trend;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(
        text,
        style: type.small.copyWith(fontWeight: FontWeight.w700, color: c.muted),
      ),
    );
    final dates = [
      if (report.admittedAt != null) _day(context, report.admittedAt!),
      if (report.dischargedAt != null) _day(context, report.dischargedAt!),
    ].join(' – ');
    return NLCard(
      key: const ValueKey('report-preview'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('Report preview'),
                  style: type.label.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
              if (report.masked)
                Container(
                  key: const ValueKey('report-masked'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: c.segmentTrack,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    context.tr('Identity hidden'),
                    style: type.small.copyWith(fontSize: 12, color: c.muted),
                  ),
                ),
            ],
          ),
          if (report.diagnosis != null) ...[
            const SizedBox(height: 8),
            Text(
              report.diagnosis!,
              key: const ValueKey('report-diagnosis'),
              style: type.body.copyWith(
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ],
          if (report.episodeName != null || dates.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                [?report.episodeName, if (dates.isNotEmpty) dates].join(' · '),
                style: type.small.copyWith(color: c.muted),
              ),
            ),
          if (trend != null)
            FutureBuilder<LabSeries>(
              future: trend,
              builder: (context, snap) {
                final series = snap.data;
                if (series == null || series.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    heading(
                      series.unit == null
                          ? series.label
                          : '${series.label} (${series.unit})',
                    ),
                    LabTrendChart(series: series, height: 160),
                  ],
                );
              },
            ),
          heading(context.tr('Discharge medicines')),
          if (report.medications.isEmpty)
            Text(
              context.tr('None recorded'),
              style: type.small.copyWith(color: c.muted),
            )
          else
            for (final (i, m) in report.medications.indexed)
              Padding(
                key: ValueKey('report-med-$i'),
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      [m.name, ?m.strength].join(' '),
                      style: type.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      ),
                    ),
                    if (m.detail.isNotEmpty)
                      Text(
                        m.detail,
                        style: type.small.copyWith(color: c.muted),
                      ),
                    if (m.startDate != null || m.endDate != null)
                      Text(
                        [
                          if (m.startDate != null) _day(context, m.startDate!),
                          if (m.endDate != null) _day(context, m.endDate!),
                        ].join(' → '),
                        style: type.small.copyWith(color: c.muted),
                      ),
                  ],
                ),
              ),
          if (report.followUpDate != null) ...[
            heading(context.tr('Follow-up')),
            Text(
              _day(context, report.followUpDate!),
              key: const ValueKey('report-follow-up'),
              style: type.body.copyWith(color: c.text),
            ),
          ],
          if (report.note != null) ...[
            heading(context.tr("Doctor's note")),
            Text(
              report.note!,
              key: const ValueKey('report-note-preview'),
              style: type.body.copyWith(color: c.text),
            ),
          ],
          if (report.doctorName != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                report.doctorName!,
                style: type.small.copyWith(color: c.muted),
              ),
            ),
        ],
      ),
    );
  }
}

/// The report document in a card, with the choice of what it covers and
/// in which language; the PDF, link and e-mail use the same choice.
class _DocumentPreview extends StatelessWidget {
  const _DocumentPreview({
    required this.document,
    required this.scope,
    required this.lang,
    required this.loading,
    required this.onScope,
    required this.onLang,
    this.note,
  });

  final ReportDocument document;
  final String? note;
  final ReportScope scope;
  final ReportLang lang;
  final bool loading;
  final ValueChanged<ReportScope> onScope;
  final ValueChanged<ReportLang> onLang;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    Widget choice<T>(String label, T value, T current, ValueChanged<T> on) =>
        ChoiceChip(
          key: ValueKey('report-choice-${value.toString().split('.').last}'),
          label: Text(label),
          selected: value == current,
          onSelected: loading ? null : (_) => on(value),
          labelStyle: type.small.copyWith(
            color: value == current ? c.onPrimary : c.text,
          ),
          selectedColor: c.primary,
          backgroundColor: c.surface,
          side: BorderSide(color: c.border),
          showCheckmark: false,
        );
    return NLCard(
      key: const ValueKey('report-preview'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Report preview'),
            style: type.label.copyWith(
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              choice(
                context.tr('Whole file'),
                ReportScope.file,
                scope,
                onScope,
              ),
              choice(
                context.tr('This episode'),
                ReportScope.episode,
                scope,
                onScope,
              ),
              const SizedBox(width: 8),
              choice('English', ReportLang.en, lang, onLang),
              choice('العربية', ReportLang.ar, lang, onLang),
            ],
          ),
          const SizedBox(height: 4),
          if (loading) const LinearProgressIndicator(minHeight: 2),
          ReportDocumentView(document: document, note: note),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.controller,
    required this.focusNode,
    required this.status,
    required this.onSave,
    this.error,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final NoteSave status;
  final VoidCallback onSave;

  /// The server's words for a refused note.
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final line = switch (status) {
      NoteSave.idle => null,
      NoteSave.saving => context.tr('Saving…'),
      NoteSave.saved => context.tr('Saved'),
      NoteSave.failed => error ?? context.tr("Couldn't save. Try again."),
    };
    return NLCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Note for report'),
            style: type.label.copyWith(
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('report-note'),
            controller: controller,
            focusNode: focusNode,
            minLines: 3,
            maxLines: 8,
            maxLength: 2000,
            style: type.body.copyWith(color: c.text),
            decoration: InputDecoration(
              hintText: context.tr('Shown in the report under your name.'),
              hintStyle: type.body.copyWith(color: c.muted),
              filled: true,
              fillColor: c.field,
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                borderSide: BorderSide(color: c.fieldBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                borderSide: BorderSide(color: c.fieldBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                borderSide: BorderSide(color: c.text, width: 1.5),
              ),
            ),
          ),
          if (line != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                line,
                key: ValueKey('report-note-${status.name}'),
                style: type.small.copyWith(
                  color: status == NoteSave.failed ? c.danger : c.muted,
                ),
              ),
            ),
          const SizedBox(height: 10),
          NLSecondaryButton(
            key: const ValueKey('report-note-save'),
            label: context.tr('Save'),
            onPressed: status == NoteSave.saving ? null : onSave,
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.shareKey,
    required this.busy,
    required this.onShare,
    required this.onCopy,
    required this.onEmail,
    required this.onPdf,
  });

  final GlobalKey shareKey;
  final bool busy;
  final VoidCallback onShare;
  final VoidCallback onCopy;
  final VoidCallback onEmail;
  final VoidCallback onPdf;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KeyedSubtree(
        key: shareKey,
        child: NLPrimaryButton(
          key: const ValueKey('report-share'),
          label: context.tr('Share link'),
          onPressed: busy ? null : onShare,
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: NLSecondaryButton(
              key: const ValueKey('report-copy'),
              label: context.tr('Copy link'),
              onPressed: busy ? null : onCopy,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: NLSecondaryButton(
              key: const ValueKey('report-pdf'),
              label: context.tr('Download PDF'),
              onPressed: busy ? null : onPdf,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      NLSecondaryButton(
        key: const ValueKey('report-email'),
        label: context.tr('Email to patient'),
        onPressed: busy ? null : onEmail,
      ),
      const SizedBox(height: 8),
      Text(
        context.tr('Links expire. Every share is logged.'),
        style: context.nlType.small.copyWith(color: context.nl.muted),
      ),
    ],
  );
}

class _EmailSheet extends StatefulWidget {
  const _EmailSheet({required this.send});

  final Future<DateTime?> Function(String to) send;

  @override
  State<_EmailSheet> createState() => _EmailSheetState();
}

class _EmailSheetState extends State<_EmailSheet> {
  final _to = TextEditingController();
  bool _sending = false;
  String? _error;

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _to.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final to = _to.text.trim();
    if (!_email.hasMatch(to)) {
      setState(() => _error = context.tr('Enter a valid email address.'));
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final expires = await widget.send(to);
      if (mounted) {
        Navigator.of(
          context,
        ).pop(expires ?? DateTime.now().add(const Duration(days: 7)));
      }
    } catch (e) {
      // 429 too many, 502 mail refused, 403 owner only: the server's reason.
      final message = reportErrorMessage(e);
      if (mounted) {
        setState(() {
          _sending = false;
          _error = message ?? context.tr("Couldn't send. Try again.");
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return SingleChildScrollView(
      key: const ValueKey('report-email-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Email to patient'),
            style: type.heading2.copyWith(fontSize: 18, color: c.text),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('We send a link to the report. It expires.'),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 12),
          NLTextField(
            key: const ValueKey('report-email-to'),
            label: context.tr('Email'),
            required: true,
            controller: _to,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.send,
            ltr: true,
            onFieldSubmitted: (_) => _send(),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _error!,
                key: const ValueKey('report-email-error'),
                style: type.small.copyWith(color: c.danger),
              ),
            ),
          const SizedBox(height: 16),
          ListenableBuilder(
            listenable: _to,
            builder: (context, _) => NLPrimaryButton(
              key: const ValueKey('report-email-send'),
              label: context.tr('Send'),
              loading: _sending,
              missing: [if (_to.text.trim().isEmpty) context.tr('Email')],
              onPressed: _send,
            ),
          ),
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => Column(
    key: const ValueKey('report-skeleton'),
    children: [
      for (final h in [220.0, 120.0])
        Container(
          height: h,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: context.nl.segmentTrack,
            borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
          ),
        ),
    ],
  );
}

class _Problem extends StatelessWidget {
  const _Problem({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    key: const ValueKey('report-problem'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NLNotice(
        text: context.tr("Couldn't load. Try again."),
        kind: NLNoticeKind.warning,
        icon: Icons.warning_amber_rounded,
      ),
      const SizedBox(height: 12),
      NLSecondaryButton(
        key: const ValueKey('report-retry'),
        label: context.tr('Retry'),
        onPressed: onRetry,
      ),
    ],
  );
}
