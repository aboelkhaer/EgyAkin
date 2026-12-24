import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:share_plus/share_plus.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/report_links_api.dart';
import '../domain/patient_report.dart';
import '../domain/report_document.dart';
import 'report_cubit.dart';
import 'report_links_card.dart';
import 'report_links_cubit.dart';
import 'report_summary_view.dart';

/// The server's own reason (owner only, too many e-mails, mail refused),
/// or null for a generic failure.
String? reportErrorMessage(Object e) {
  final m = e is PatientApiException ? e.message?.trim() : null;
  return m == null || m.isEmpty || m == 'Server Error' ? null : m;
}

/// Shares a report link through the system share sheet.
typedef ShareReportText = Future<void> Function(String text, Rect? origin);

/// The Report tab of the patient file (spec 4.9), for the case owner and
/// administrators (who see it masked, G18). Needs a [ReportCubit] above it.
/// A small preview, then the language, the note and Save, then the PDF, the
/// link and the email.
class ReportTab extends StatefulWidget {
  const ReportTab({
    super.key,
    this.canEdit = true,
    this.wide = false,
    this.linksApi,
    this.shareText,
    this.openUrl,
    this.copyText,
  });

  /// The note can be written.
  final bool canEdit;
  final bool wide;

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
  bool _saving = false;
  DateTime? _sentExpiry;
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

  Future<void> _saveNote() => _keep(context.read<ReportCubit>().saveNote);

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await _keep(context.read<ReportCubit>().save);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _keep(Future<String?> Function(String text) send) async {
    final sent = _note.text;
    final saved = await send(sent);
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
        final cubit = context.read<ReportCubit>();
        final report = s.report;
        if (s.forbidden || (report != null && !report.canShare)) {
          return NLNotice(
            key: const ValueKey('report-owner-only'),
            text: context.tr(
              'Only the case owner and administrators can see or export this report.',
            ),
            kind: NLNoticeKind.info,
            icon: Icons.lock_outline_rounded,
          );
        }
        if (report == null) {
          return s.failed ? _Problem(onRetry: cubit.load) : const _Skeleton();
        }
        if (!_noteFilled) {
          _noteFilled = true;
          _note.text = report.note ?? '';
        }
        final preview = _Preview(
          report: report,
          loading: s.loading,
          failed: s.failed,
          onRetry: cubit.load,
        );
        final side = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CreateCard(
              lang: s.lang,
              onLang: cubit.choose,
              note: widget.canEdit ? _note : null,
              noteFocus: _noteFocus,
              onNoteEdited: cubit.noteEdited,
              status: s.note,
              error: s.noteError,
              ready: s.ready,
              saving: _saving,
              onSave: () => unawaited(_save()),
            ),
            if (s.ready) ...[
              const SizedBox(height: 12),
              _ReadyCard(
                lang: s.lang,
                shareKey: _shareKey,
                busy: _busy,
                onShare: _share,
                onCopy: _copy,
                onEmail: _email,
                onPdf: _pdf,
              ),
            ],
            if (_sentExpiry != null) ...[
              const SizedBox(height: 12),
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
            ],
            if (_linksCubit() case final links?)
              BlocProvider.value(value: links, child: const ReportLinksCard()),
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

String _langName(ReportLang lang) => switch (lang) {
  ReportLang.en => 'English',
  ReportLang.ar => 'العربية',
};

/// A card's title with its icon.
class _CardTitle extends StatelessWidget {
  const _CardTitle(this.icon, this.text, {this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 20, color: color ?? context.nl.accent),
      const SizedBox(width: 8),
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            text,
            style: context.nlType.label.copyWith(
              fontWeight: FontWeight.w700,
              color: context.nl.text,
            ),
          ),
        ),
      ),
    ],
  );
}

/// Whose report it is and its summary; the rest is in the PDF.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.report,
    required this.loading,
    required this.failed,
    required this.onRetry,
  });

  final PatientReport report;
  final bool loading;

  /// The last read failed: what shows is the one before it.
  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final document = report.document;
    return NLCard(
      key: const ValueKey('report-preview'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(Icons.description_outlined, context.tr('Report preview')),
          const SizedBox(height: 8),
          SizedBox(
            height: 2,
            child: loading ? const LinearProgressIndicator() : null,
          ),
          const SizedBox(height: 8),
          if (failed) ...[
            _Problem(onRetry: onRetry),
            const SizedBox(height: 12),
          ],
          if (document != null)
            ReportSummaryView(document: document)
          else
            _ShortSummary(report),
          const SizedBox(height: 12),
          Text(
            context.tr(
              'This is only the start. The full report is in the PDF.',
            ),
            style: context.nlType.small.copyWith(color: context.nl.muted),
          ),
        ],
      ),
    );
  }
}

/// The summary from a server that sends no report document.
class _ShortSummary extends StatelessWidget {
  const _ShortSummary(this.report);

  final PatientReport report;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final dates = [
      if (report.admittedAt != null) _day(context, report.admittedAt!),
      if (report.dischargedAt != null) _day(context, report.dischargedAt!),
    ].join(' – ');
    final lines = [
      [?report.episodeName, if (dates.isNotEmpty) dates].join(' · '),
      ?report.doctorName,
      if (report.masked) context.tr('Identity hidden'),
    ].where((line) => line.isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (report.diagnosis != null)
          Text(
            report.diagnosis!,
            key: const ValueKey('report-diagnosis'),
            style: type.body.copyWith(
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(line, style: type.small.copyWith(color: c.muted)),
          ),
      ],
    );
  }
}

/// The report's language and note, and Save.
class _CreateCard extends StatelessWidget {
  const _CreateCard({
    required this.lang,
    required this.onLang,
    required this.note,
    required this.noteFocus,
    required this.onNoteEdited,
    required this.status,
    required this.ready,
    required this.saving,
    required this.onSave,
    this.error,
  });

  final ReportLang lang;
  final ValueChanged<ReportLang> onLang;

  /// Null when the note can't be written.
  final TextEditingController? note;
  final FocusNode noteFocus;
  final VoidCallback onNoteEdited;
  final NoteSave status;
  final bool ready;

  /// Save was pressed. Not the note's own save when its field is left: a tap
  /// on Save is what leaves it, and must still find the button on.
  final bool saving;
  final VoidCallback onSave;

  /// The server's words for a refused note.
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    // Under the button, so that nothing moves it while it is being pressed.
    final line = switch (status) {
      NoteSave.failed => error ?? context.tr("Couldn't save. Try again."),
      NoteSave.saving => context.tr('Saving…'),
      NoteSave.saved => context.tr('Note saved'),
      NoteSave.idle => null,
    };
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        text,
        style: type.small.copyWith(fontWeight: FontWeight.w600, color: c.text),
      ),
    );
    return NLCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(Icons.edit_note_rounded, context.tr('Create the report')),
          label(context.tr('Report language')),
          NLSegmented(
            key: const ValueKey('report-lang'),
            options: [for (final l in ReportLang.values) _langName(l)],
            selected: lang.index,
            onSelect: (i) => onLang(ReportLang.values[i]),
          ),
          if (note != null) ...[
            label(context.tr('Note for report')),
            TextField(
              key: const ValueKey('report-note'),
              controller: note,
              focusNode: noteFocus,
              onChanged: (_) => onNoteEdited(),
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
          ],
          // Saved as it stands: the card under this one has the next steps.
          if (!ready) ...[
            const SizedBox(height: 16),
            NLPrimaryButton(
              key: const ValueKey('report-save'),
              label: context.tr('Save report'),
              icon: Icons.save_outlined,
              arrow: false,
              loading: saving,
              onPressed: onSave,
            ),
            const SizedBox(height: 8),
            if (line != null)
              Text(
                line,
                key: ValueKey('report-note-${status.name}'),
                style: type.small.copyWith(
                  color: status == NoteSave.failed ? c.danger : c.muted,
                ),
              ),
            Text(
              context.tr('Then download it as a PDF or share a link.'),
              style: type.small.copyWith(color: c.muted),
            ),
          ],
        ],
      ),
    );
  }
}

/// What to do with the saved report: the PDF, a link, an email.
class _ReadyCard extends StatelessWidget {
  const _ReadyCard({
    required this.lang,
    required this.shareKey,
    required this.busy,
    required this.onShare,
    required this.onCopy,
    required this.onEmail,
    required this.onPdf,
  });

  final ReportLang lang;
  final GlobalKey shareKey;
  final bool busy;
  final VoidCallback onShare;
  final VoidCallback onCopy;
  final VoidCallback onEmail;
  final VoidCallback onPdf;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    Widget second(
      String key,
      IconData icon,
      String label,
      VoidCallback onPressed,
    ) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: NLSecondaryButton(
        key: ValueKey(key),
        leading: Icon(icon, size: 20, color: c.accent),
        label: context.tr(label),
        onPressed: busy ? null : onPressed,
      ),
    );
    return NLCard(
      key: const ValueKey('report-ready'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(
            Icons.check_circle_outline_rounded,
            '${context.tr('Report ready')} · ${_langName(lang)}',
            color: c.success,
          ),
          const SizedBox(height: 12),
          NLPrimaryButton(
            key: const ValueKey('report-pdf'),
            label: context.tr('Download PDF'),
            icon: Icons.download_rounded,
            arrow: false,
            loading: busy,
            onPressed: onPdf,
          ),
          KeyedSubtree(
            key: shareKey,
            child: second(
              'report-share',
              Icons.share_outlined,
              'Share link',
              onShare,
            ),
          ),
          second('report-copy', Icons.link_rounded, 'Copy link', onCopy),
          second(
            'report-email',
            Icons.mail_outline_rounded,
            'Email to patient',
            onEmail,
          ),
          const SizedBox(height: 8),
          Text(
            context.tr('Links expire. Every share is logged.'),
            style: context.nlType.small.copyWith(color: c.muted),
          ),
        ],
      ),
    );
  }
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
              icon: Icons.send_rounded,
              arrow: false,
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
        leading: Icon(
          Icons.refresh_rounded,
          size: 20,
          color: context.nl.accent,
        ),
        label: context.tr('Retry'),
        onPressed: onRetry,
      ),
    ],
  );
}
