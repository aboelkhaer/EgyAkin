import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../data/case_team_api.dart';
import 'case_requests_page.dart';
import 'case_team_texts.dart';

/// A case the doctor may not open: who has it, and a button that asks to be
/// let in, or for the case itself when it has no doctor. The file stays closed
/// until the answer.
class AskForCase extends StatefulWidget {
  const AskForCase({
    super.key,
    required this.patientId,
    required this.hasDoctor,
    this.doctorName,
    this.asked = false,
    this.api,
    this.onAsked,
  });

  final String patientId;
  final bool hasDoctor;
  final String? doctorName;

  /// The doctor asked before and still waits.
  final bool asked;
  final CaseTeamApi? api;
  final VoidCallback? onAsked;

  @override
  State<AskForCase> createState() => _AskForCaseState();
}

class _AskForCaseState extends State<AskForCase> {
  late bool _asked = widget.asked;

  @override
  void didUpdateWidget(AskForCase old) {
    super.didUpdateWidget(old);
    if (old.patientId != widget.patientId || old.asked != widget.asked) {
      _asked = widget.asked;
    }
  }

  Future<void> _ask() async {
    final said = await showCentersSheet<String>(
      context,
      titleBesideClose: true,
      builder: (_) => _AskSheet(
        api: widget.api ?? sl<CaseTeamApi>(),
        patientId: widget.patientId,
        hasDoctor: widget.hasDoctor,
      ),
    );
    if (said == null || !mounted) return;
    setState(() => _asked = true);
    widget.onAsked?.call();
    if (said.isNotEmpty) customSnackBar(context: context, message: said);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.api == null && !sl.isRegistered<CaseTeamApi>()) {
      return const SizedBox.shrink();
    }
    final c = context.nl;
    final type = context.nlType;
    if (_asked) {
      return Column(
        key: const ValueKey('case-asked'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.hourglass_top_rounded, size: 18, color: c.info),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr(
                    'You asked. You get a notification with the answer.',
                  ),
                  style: type.small.copyWith(color: c.text),
                ),
              ),
            ],
          ),
          NLLink(
            key: const ValueKey('case-asked-open'),
            label: context.tr('Case requests'),
            icon: Icons.group_add_outlined,
            onTap: () => openCaseRequests(context),
          ),
        ],
      );
    }
    final doctor = widget.doctorName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          !widget.hasDoctor
              ? context.tr('This case has no doctor now.')
              : doctor == null
              ? context.tr(
                  'This case is with another doctor. Only they can let you in.',
                )
              : caseTeamText(
                  context,
                  'This case is with {name}. Only they can let you in.',
                  doctor,
                ),
          style: type.small.copyWith(color: c.text),
        ),
        const SizedBox(height: 8),
        IntrinsicWidth(
          child: NLSecondaryButton(
            key: const ValueKey('case-ask'),
            label: context.tr(
              widget.hasDoctor
                  ? 'Ask the case’s doctor'
                  : 'Ask to follow this case',
            ),
            icon: Icons.person_add_alt_rounded,
            height: NewLookMetrics.denseButtonHeight,
            fontSize: 14,
            onPressed: _ask,
          ),
        ),
      ],
    );
  }
}

class _AskSheet extends StatefulWidget {
  const _AskSheet({
    required this.api,
    required this.patientId,
    required this.hasDoctor,
  });

  final CaseTeamApi api;
  final String patientId;
  final bool hasDoctor;

  @override
  State<_AskSheet> createState() => _AskSheetState();
}

class _AskSheetState extends State<_AskSheet> {
  final _note = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final said = await widget.api.ask(widget.patientId, message: _note.text);
      if (mounted) Navigator.of(context).pop(said);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = caseTeamError(context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              end: NLSheetSpace.close(context),
            ),
            child: Text(
              context.tr(
                widget.hasDoctor
                    ? 'Ask the case’s doctor'
                    : 'Ask to follow this case',
              ),
              style: type.heading2.copyWith(fontSize: 18, color: c.text),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr(
              widget.hasDoctor
                  ? 'They see your name and this note, and decide. The file opens for you when they accept.'
                  : 'The EGYAKIN team sees your name and this note, and decides. The case becomes yours when they accept.',
            ),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 14),
          NLTextField(
            key: const ValueKey('case-ask-note'),
            label: context.tr('Why do you need this case? (optional)'),
            hint: context.tr('For example: the patient is in my ward now'),
            controller: _note,
            enabled: !_sending,
            inputFormatters: [LengthLimitingTextInputFormatter(500)],
            textInputAction: TextInputAction.done,
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 12),
            NLNotice(
              key: const ValueKey('case-ask-error'),
              text: error,
              kind: NLNoticeKind.danger,
              icon: Icons.error_outline_rounded,
            ),
          ],
          const SizedBox(height: 16),
          NLPrimaryButton(
            key: const ValueKey('case-ask-send'),
            label: context.tr('Send the request'),
            icon: Icons.send_rounded,
            loading: _sending,
            onPressed: _sending ? null : _send,
          ),
        ],
      ),
    );
  }
}
