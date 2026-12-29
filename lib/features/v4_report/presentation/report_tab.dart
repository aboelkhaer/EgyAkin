import 'package:egy_akin/app/services/share_text.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/report_api.dart' show ReportLinkChannel;
import '../data/report_file.dart';
import '../data/report_links_api.dart';
import '../domain/patient_report.dart';
import '../domain/report_document.dart';
import 'report_cubit.dart';
import 'report_links_card.dart';
import 'report_links_cubit.dart';
import 'report_look.dart';
import 'report_summary_view.dart';

/// The server's own reason (owner only, too many e-mails, mail refused),
/// or null for a generic failure.
String? reportErrorMessage(Object e) {
  final m = e is PatientApiException ? e.message?.trim() : null;
  return m == null || m.isEmpty || m == 'Server Error' ? null : m;
}

/// Shares a report link through the system share sheet.
typedef ShareReportText = Future<void> Function(String text, Rect? origin);

/// Gives the doctor the PDF as a file of their own.
typedef SaveReportFile =
    Future<void> Function(
      Uint8List bytes, {
      required String name,
      Rect? origin,
    });

/// The Report tab of the patient file (spec 4.9), for the case owner and
/// administrators (who see it masked, G18). Needs a [ReportCubit] above it.
/// A small preview, then who it is for, the language, the note and Save, then
/// the PDF, the link and the email.
class ReportTab extends StatefulWidget {
  const ReportTab({
    super.key,
    this.canEdit = true,
    this.wide = false,
    this.linksApi,
    this.shareText,
    this.saveFile,
    this.copyText,
  });

  /// The note can be written.
  final bool canEdit;
  final bool wide;

  /// The links made before, to see and stop them; null leaves them out.
  final ReportLinksApi? linksApi;

  /// Defaults to the system share sheet.
  final ShareReportText? shareText;

  /// Defaults to a download in the browser, the PDF viewer on a phone.
  final SaveReportFile? saveFile;

  /// Defaults to the clipboard.
  final ValueChanged<String>? copyText;

  @override
  State<ReportTab> createState() => _ReportTabState();
}

class _ReportTabState extends State<ReportTab> {
  final _note = TextEditingController();
  final _sentTo = TextEditingController();
  final _noteFocus = FocusNode();
  final _shareKey = GlobalKey();
  final _pdfKey = GlobalKey();
  bool _noteFilled = false;
  bool _busy = false;
  bool _saving = false;
  bool _hideName = false;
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
    _sentTo.dispose();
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

  Rect? _origin(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _problem(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _withLink(
    ReportLinkChannel channel,
    Future<void> Function(ReportShare share) use,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final share = await context.read<ReportCubit>().link(
        channel,
        sentTo: _sentTo.text,
        hideName: _hidesName,
      );
      // The next link is for somebody else.
      if (mounted) _sentTo.clear();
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

  /// The patient knows their own name: only a doctor's copy can leave it out.
  bool get _hidesName =>
      _hideName &&
      context.read<ReportCubit>().state.audience == ReportAudience.doctor;

  Future<void> _share() => _withLink(ReportLinkChannel.link, (s) async {
    final text = s.text ?? s.url;
    final share =
        widget.shareText ??
        (t, origin) => shareTextOrCopy(context, t, origin: origin);
    await share(text, _origin(_shareKey));
  });

  Future<void> _copy() => _withLink(ReportLinkChannel.copy, (s) async {
    final copy =
        widget.copyText ??
        (t) => unawaited(Clipboard.setData(ClipboardData(text: t)));
    copy(s.url);
    if (mounted) _problem(context.tr('Link copied'));
  });

  /// The file itself: no link anyone could open is made for it.
  Future<void> _pdf() async {
    if (_busy) return;
    setState(() => _busy = true);
    final cubit = context.read<ReportCubit>();
    try {
      final bytes = await cubit.pdf();
      if (!mounted) return;
      await (widget.saveFile ?? saveReportFile)(
        bytes,
        name: 'report_${cubit.patientId}.pdf',
        origin: _origin(_pdfKey),
      );
    } catch (e) {
      final message = reportErrorMessage(e);
      if (mounted) {
        _problem(
          message ?? context.tr("Couldn't download the report. Try again."),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _email() async {
    final cubit = context.read<ReportCubit>();
    final expires = await showCentersSheet<DateTime?>(
      context,
      builder: (_) => _EmailSheet(
        audience: cubit.state.audience,
        nameHidden: _hidesName,
        send: (to) =>
            cubit.email(to, sentTo: _sentTo.text, hideName: _hidesName),
      ),
    );
    if (expires == null || !mounted) return;
    _sentTo.clear();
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
          note: _note,
          onRetry: cubit.load,
        );
        final side = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CreateCard(
              audience: s.audience,
              onAudience: cubit.chooseAudience,
              consultations: s.consultations,
              onConsultations: cubit.chooseConsultations,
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
                audience: s.audience,
                lang: s.lang,
                pdfKey: _pdfKey,
                shareKey: _shareKey,
                busy: _busy,
                sentTo: _sentTo,
                hideName: _hideName,
                onHideName: (v) => setState(() => _hideName = v),
                // A computer's browser has no share sheet: Copy is there.
                onShare: widget.shareText == null && sharesByCopying
                    ? null
                    : _share,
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

String _audienceName(BuildContext context, ReportAudience audience) =>
    context.tr(switch (audience) {
      ReportAudience.doctor => 'For a doctor',
      ReportAudience.patient => 'For the patient',
    });

/// A card's title with its icon.
class _CardTitle extends StatelessWidget {
  const _CardTitle(this.icon, this.text, {this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (color case final color?)
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 17, color: color),
        )
      else
        NLIconTile(icon, size: 32),
      const SizedBox(width: 10),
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
    required this.note,
    required this.onRetry,
  });

  final PatientReport report;

  /// The note as it is typed: it prints with the report.
  final TextEditingController note;
  final bool loading;

  /// The last read failed: what shows is the one before it.
  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final document = report.document;
    return HomeSurface(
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
          ValueListenableBuilder(
            valueListenable: note,
            builder: (context, value, _) =>
                ReportNoteView(text: value.text, lang: document?.lang),
          ),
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

/// Who the report is for, its language and note, and Save.
class _CreateCard extends StatelessWidget {
  const _CreateCard({
    required this.audience,
    required this.onAudience,
    required this.consultations,
    required this.onConsultations,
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

  final ReportAudience audience;
  final ValueChanged<ReportAudience> onAudience;
  final bool consultations;
  final ValueChanged<bool> onConsultations;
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
    OutlineInputBorder edge(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );
    return HomeSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportCreateHead(title: context.tr('Create the report')),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ReportStep(1, context.tr('Who is it for?')),
                ReportAudienceChoice(
                  key: const ValueKey('report-audience'),
                  options: [
                    for (final a in ReportAudience.values)
                      _audienceName(context, a),
                  ],
                  icons: const [
                    Icons.medical_services_outlined,
                    Icons.person_outline_rounded,
                  ],
                  selected: audience.index,
                  onSelect: (i) => onAudience(ReportAudience.values[i]),
                ),
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: reportInset(c),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: c.accent,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.tr(switch (audience) {
                            ReportAudience.doctor =>
                              'The whole file: answers, labs, medicines and calculations.',
                            ReportAudience.patient =>
                              'A short one: the latest labs, the medicines and the next visit.',
                          }),
                          key: const ValueKey('report-audience-hint'),
                          style: type.small.copyWith(
                            fontSize: 13,
                            color: c.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (audience == ReportAudience.doctor)
                  AnimatedContainer(
                    duration: NewLookMetrics.reduceMotion(context)
                        ? Duration.zero
                        : NewLookMetrics.tap,
                    margin: const EdgeInsets.only(top: 10),
                    padding: const EdgeInsetsDirectional.fromSTEB(2, 4, 12, 4),
                    decoration: BoxDecoration(
                      color: consultations
                          ? c.accent.withValues(alpha: c.isDark ? .12 : .06)
                          : c.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: consultations
                            ? c.accent.withValues(alpha: .5)
                            : c.border,
                      ),
                    ),
                    child: NLCheckbox(
                      key: const ValueKey('report-consultations'),
                      value: consultations,
                      onChanged: onConsultations,
                      label: GestureDetector(
                        onTap: () => onConsultations(!consultations),
                        child: Text(
                          context.tr('Add the consultations and their answers'),
                          style: type.small.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: c.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                ReportStep(2, context.tr('Report language')),
                NLSegmented(
                  key: const ValueKey('report-lang'),
                  filled: true,
                  options: [for (final l in ReportLang.values) _langName(l)],
                  selected: lang.index,
                  onSelect: (i) => onLang(ReportLang.values[i]),
                ),
                if (note != null) ...[
                  const SizedBox(height: 20),
                  ReportStep(3, context.tr('Note for report')),
                  TextField(
                    key: const ValueKey('report-note'),
                    controller: note,
                    focusNode: noteFocus,
                    onChanged: (_) => onNoteEdited(),
                    minLines: 3,
                    maxLines: 8,
                    maxLength: 2000,
                    style: type.body.copyWith(fontSize: 15, color: c.text),
                    decoration: InputDecoration(
                      hintText: context.tr(
                        'Shown in the report under your name.',
                      ),
                      hintStyle: type.body.copyWith(
                        fontSize: 14.5,
                        color: c.muted,
                      ),
                      filled: true,
                      fillColor: reportInset(c),
                      counterText: '',
                      contentPadding: const EdgeInsets.all(14),
                      border: edge(c.border),
                      enabledBorder: edge(c.border),
                      focusedBorder: edge(context.nlFocus, 1.5),
                    ),
                  ),
                ],
                // Saved as it stands: the card under this one has the next
                // steps.
                if (!ready) ...[
                  const SizedBox(height: 20),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: homeShadow(c, tint: c.primary),
                    ),
                    child: NLPrimaryButton(
                      key: const ValueKey('report-save'),
                      label: context.tr('Save report'),
                      icon: Icons.save_outlined,
                      arrow: false,
                      radius: 15,
                      fontSize: 16,
                      loading: saving,
                      onPressed: onSave,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (line != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        line,
                        key: ValueKey('report-note-${status.name}'),
                        textAlign: TextAlign.center,
                        style: type.small.copyWith(
                          fontWeight: FontWeight.w600,
                          color: switch (status) {
                            NoteSave.failed => c.danger,
                            NoteSave.saved => c.success,
                            _ => c.muted,
                          },
                        ),
                      ),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.picture_as_pdf_outlined,
                        size: 15,
                        color: c.muted,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          context.tr(
                            'Then download it as a PDF or share a link.',
                          ),
                          textAlign: TextAlign.center,
                          style: type.small.copyWith(
                            fontSize: 12.5,
                            color: c.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What to do with the saved report: the PDF, a link, an email.
class _ReadyCard extends StatelessWidget {
  const _ReadyCard({
    required this.audience,
    required this.lang,
    required this.pdfKey,
    required this.shareKey,
    required this.busy,
    required this.sentTo,
    required this.hideName,
    required this.onHideName,
    required this.onShare,
    required this.onCopy,
    required this.onEmail,
    required this.onPdf,
  });

  final ReportAudience audience;
  final ReportLang lang;
  final GlobalKey pdfKey;
  final GlobalKey shareKey;
  final bool busy;

  /// A name to know the link by, kept in the list of links.
  final TextEditingController sentTo;
  final bool hideName;
  final ValueChanged<bool> onHideName;
  final VoidCallback? onShare;
  final VoidCallback onCopy;
  final VoidCallback onEmail;
  final VoidCallback onPdf;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final small = type.small.copyWith(color: c.muted);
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
    return HomeSurface(
      key: const ValueKey('report-ready'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(
            Icons.check_circle_outline_rounded,
            [
              context.tr('Report ready'),
              _audienceName(context, audience),
              _langName(lang),
            ].join(' · '),
            color: c.success,
          ),
          const SizedBox(height: 12),
          KeyedSubtree(
            key: pdfKey,
            child: NLPrimaryButton(
              key: const ValueKey('report-pdf'),
              label: context.tr('Download PDF'),
              icon: Icons.download_rounded,
              arrow: false,
              radius: 15,
              loading: busy,
              onPressed: onPdf,
            ),
          ),
          const SizedBox(height: 6),
          Text(context.tr('A file for you. It makes no link.'), style: small),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: c.hairline),
          ),
          _CardTitle(Icons.link_rounded, context.tr('Send it as a link')),
          const SizedBox(height: 8),
          NLTextField(
            key: const ValueKey('report-sent-to'),
            label: context.tr('Sent to (optional)'),
            hint: context.tr('A name, to know this link later'),
            controller: sentTo,
            textInputAction: TextInputAction.done,
            inputFormatters: [LengthLimitingTextInputFormatter(80)],
          ),
          if (audience == ReportAudience.doctor)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr("Hide the patient's name"),
                        style: type.body.copyWith(color: c.text),
                      ),
                    ),
                    Switch.adaptive(
                      key: const ValueKey('report-hide-name'),
                      value: hideName,
                      onChanged: busy ? null : onHideName,
                    ),
                  ],
                ),
              ),
            ),
          if (onShare != null)
            KeyedSubtree(
              key: shareKey,
              child: second(
                'report-share',
                Icons.share_outlined,
                'Share link',
                onShare!,
              ),
            ),
          second('report-copy', Icons.copy_rounded, 'Copy link', onCopy),
          second(
            'report-email',
            Icons.mail_outline_rounded,
            _emailTitle(audience),
            onEmail,
          ),
          const SizedBox(height: 8),
          Text(
            context.tr(
              'Anyone with a link can open the report until it expires or you stop it.',
            ),
            style: small,
          ),
        ],
      ),
    );
  }
}

String _emailTitle(ReportAudience audience) => switch (audience) {
  ReportAudience.patient => 'Email to patient',
  ReportAudience.doctor => 'Email to a doctor',
};

class _EmailSheet extends StatefulWidget {
  const _EmailSheet({
    required this.audience,
    required this.nameHidden,
    required this.send,
  });

  /// Who the report is made for, and so who the e-mail speaks to.
  final ReportAudience audience;
  final bool nameHidden;

  final Future<DateTime?> Function(String to) send;

  @override
  State<_EmailSheet> createState() => _EmailSheetState();
}

class _EmailSheetState extends State<_EmailSheet> {
  final _to = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _to.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    final to = _to.text.trim();
    if (!AccountRules.isEmail(to)) {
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
            context.tr(_emailTitle(widget.audience)),
            style: type.heading2.copyWith(fontSize: 18, color: c.text),
          ),
          const SizedBox(height: 4),
          Text(
            [
              context.tr('We send a link to the report. It expires.'),
              if (widget.audience == ReportAudience.doctor)
                context.tr(
                  widget.nameHidden
                      ? "The patient's name is hidden in it."
                      : "The patient's name is in it.",
                ),
            ].join(' '),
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
  Widget build(BuildContext context) =>
      const NLSkeletonBlocks([220, 120], key: ValueKey('report-skeleton'));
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
