import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/community_moderation/data/community_report_api.dart';
import 'package:egy_akin/features/community_moderation/presentation/community_moderation.dart';
import 'package:egy_akin/features/v4_centers/presentation/widgets/choice_row.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';

import '../../../exports.dart';

/// Opens the report form for [target]: a bottom sheet on phones, a window on
/// desktop. True when the doctor then asked to block the author too.
Future<bool> showReportSheet(
  BuildContext context,
  ModerationTarget target,
) async =>
    await showCentersSheet<bool>(
      context,
      builder: (_) => ReportSheet(target: target),
    ) ??
    false;

class ReportSheet extends StatefulWidget {
  const ReportSheet({super.key, required this.target});

  final ModerationTarget target;

  @override
  State<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<ReportSheet> {
  final _note = TextEditingController();
  List<ReportReason>? _reasons;
  ReportReason? _chosen;
  bool _sending = false;
  bool _noteMissing = false;
  String? _error;

  /// The server's thank-you message, once the report is in.
  String? _sentMessage;

  CommunityReportApi get _api => sl<CommunityReportApi>();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final reasons = await _api.reasons();
      if (!mounted) return;
      setState(() {
        _reasons = reasons;
        _error = reasons.isEmpty
            ? context.tr('Something went wrong. Try again.')
            : null;
      });
    } catch (e) {
      if (!mounted) return;
      final offline =
          e is PatientApiException && e.failure == PatientApiFailure.offline;
      setState(
        () => _error = context.tr(
          offline
              ? AppStrings.noInternetConnection
              : 'Something went wrong. Try again.',
        ),
      );
    }
  }

  void _retry() {
    setState(() {
      _error = null;
      _reasons = null;
    });
    _load();
  }

  String _errorText(Object error) {
    if (error is PatientApiException) {
      switch (error.failure) {
        case PatientApiFailure.offline:
          return context.tr(AppStrings.noInternetConnection);
        case PatientApiFailure.throttled:
          return context.tr(AppStrings.reportTooMany);
        case PatientApiFailure.notFound || PatientApiFailure.invalid:
          final message = error.message?.trim() ?? '';
          if (message.isNotEmpty) return message;
        default:
          break;
      }
    }
    return context.tr('Something went wrong. Try again.');
  }

  Future<void> _send() async {
    final reason = _chosen;
    if (_sending) return;
    if (reason == null) {
      setState(() => _error = context.tr(AppStrings.reportReasonMissing));
      return;
    }
    if (reason.noteRequired && _note.text.trim().isEmpty) {
      setState(() => _noteMissing = true);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final message = await _api.report(
        type: widget.target.type,
        id: widget.target.id,
        reason: reason.key,
        note: _note.text,
      );
      if (!mounted) return;
      final text = message?.trim() ?? '';
      setState(() {
        _sending = false;
        _sentMessage = text.isEmpty ? context.tr(AppStrings.reportSent) : text;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = _errorText(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _sentMessage != null ? _sent(context) : _form(context),
      ),
    );
  }

  List<Widget> _sent(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return [
      Icon(Icons.check_circle_rounded, size: 40, color: c.success),
      const SizedBox(height: 12),
      Text(
        _sentMessage!,
        textAlign: TextAlign.center,
        style: type.label.copyWith(color: c.text),
      ),
      const SizedBox(height: 20),
      NLPrimaryButton(
        key: const ValueKey('report-done'),
        label: context.tr(AppStrings.done),
        arrow: false,
        height: 50,
        onPressed: () => Navigator.of(context).pop(false),
      ),
      if (widget.target.canBlock) ...[
        const SizedBox(height: 10),
        NLSecondaryButton(
          key: const ValueKey('report-block'),
          label: context.tr(AppStrings.blockThisDoctor),
          height: 50,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ];
  }

  List<Widget> _form(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final reasons = _reasons;
    final ready = reasons != null && reasons.isNotEmpty;
    return [
      Semantics(
        header: true,
        child: Text(
          reportLabel(context, widget.target.type),
          style: type.heading2.copyWith(color: c.text),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        context.tr(
          widget.target.type == ReportItemType.chatMessage
              ? AppStrings.reportMessageHint
              : AppStrings.reportSheetHint,
        ),
        style: type.small.copyWith(color: c.muted),
      ),
      const SizedBox(height: 12),
      if (ready) ...[
        for (final reason in reasons)
          ChoiceRow(
            key: ValueKey('report-reason-${reason.key}'),
            title: reason.label,
            selected: _chosen?.key == reason.key,
            onTap: _sending
                ? null
                : () => setState(() {
                    _chosen = reason;
                    _noteMissing = false;
                    _error = null;
                  }),
          ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('report-note'),
          controller: _note,
          enabled: !_sending,
          minLines: 2,
          maxLines: 4,
          maxLength: CommunityReportApi.noteMaxLength,
          style: type.small.copyWith(color: c.text),
          onChanged: (_) {
            if (_noteMissing) setState(() => _noteMissing = false);
          },
          decoration: InputDecoration(
            labelText: context.tr(
              _chosen?.noteRequired == true
                  ? AppStrings.reportNoteRequired
                  : AppStrings.reportNoteOptional,
            ),
            labelStyle: type.small.copyWith(color: c.muted),
            errorText: _noteMissing
                ? context.tr(AppStrings.reportNoteMissing)
                : null,
            filled: true,
            fillColor: c.field,
            alignLabelWithHint: true,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
              borderSide: BorderSide(color: c.fieldBorder),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            ),
          ),
        ),
      ] else if (_error == null)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(child: CircularProgressIndicator()),
        ),
      if (_error != null) ...[
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(_error!, style: type.small.copyWith(color: c.danger)),
        ),
      ],
      const SizedBox(height: 16),
      if (ready)
        NLPrimaryButton(
          key: const ValueKey('report-send'),
          label: context.tr(AppStrings.sendReport),
          arrow: false,
          height: 50,
          loading: _sending,
          onPressed: _send,
        )
      else if (_error != null)
        NLSecondaryButton(
          key: const ValueKey('report-retry'),
          label: context.tr(AppStrings.tryAgain),
          height: 50,
          onPressed: _retry,
        ),
    ];
  }
}
