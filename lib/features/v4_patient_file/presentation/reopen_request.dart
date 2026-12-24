import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart'
    show showCentersSheet;
import '../../v4_patient_api/patient_api_exception.dart';

/// Asks why a submitted registry should be opened again and sends it. True
/// once the administrator has the request.
Future<bool> showReopenRequestSheet(
  BuildContext context, {
  required String registry,
  required Future<void> Function(String reason) send,
}) async =>
    await showCentersSheet<bool>(
      context,
      builder: (_) => ReopenRequestSheet(registry: registry, send: send),
    ) ??
    false;

class ReopenRequestSheet extends StatefulWidget {
  const ReopenRequestSheet({
    super.key,
    required this.registry,
    required this.send,
  });

  final String registry;
  final Future<void> Function(String reason) send;

  /// The server's limit.
  static const maxLength = 1000;

  @override
  State<ReopenRequestSheet> createState() => _ReopenRequestSheetState();
}

class _ReopenRequestSheetState extends State<ReopenRequestSheet> {
  final _reason = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final reason = _reason.text.trim();
    if (_busy || reason.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.send(reason);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      final offline =
          e is PatientApiException && e.failure == PatientApiFailure.offline;
      setState(() {
        _busy = false;
        _error = offline
            ? context.tr('The request was not sent. It needs internet.')
            : (e is PatientApiException ? e.message : null) ??
                  context.tr('Something went wrong. Try again.');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final empty = _reason.text.trim().isEmpty;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      borderSide: BorderSide(color: color),
    );
    return SingleChildScrollView(
      key: const ValueKey('reopen-request-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context
                .tr('Ask to reopen {name}')
                .replaceAll('{name}', widget.registry),
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr(
              'The administrator reads your reason and decides. You get a notification with the answer.',
            ),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 16),
          NLFieldLabel(context.tr('Why does it need to be opened again?')),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('reopen-reason'),
            controller: _reason,
            enabled: !_busy,
            minLines: 3,
            maxLines: 6,
            maxLength: ReopenRequestSheet.maxLength,
            keyboardType: TextInputType.multiline,
            style: type.body.copyWith(color: c.text),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: context.tr(
                'For example: a wrong creatinine value. Leave out the patient\'s name.',
              ),
              hintMaxLines: 3,
              hintStyle: type.body.copyWith(color: c.muted),
              filled: true,
              fillColor: c.field,
              counterStyle: type.small.copyWith(fontSize: 12, color: c.muted),
              contentPadding: const EdgeInsets.all(14),
              enabledBorder: border(c.fieldBorder),
              disabledBorder: border(c.hairline),
              focusedBorder: border(c.accent),
            ),
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 8),
            NLNotice(
              key: const ValueKey('reopen-error'),
              text: error,
              kind: NLNoticeKind.danger,
              icon: Icons.error_outline_rounded,
            ),
          ],
          const SizedBox(height: 12),
          NLPrimaryButton(
            key: const ValueKey('reopen-send'),
            icon: Icons.send_outlined,
            label: context.tr('Send the request'),
            arrow: false,
            loading: _busy,
            onPressed: _busy || empty ? null : _send,
          ),
        ],
      ),
    );
  }
}

/// Under a registry the submit locked: "Ask to reopen", or that the request
/// waits for its answer. Nothing where neither applies.
class ReopenRequestLine extends StatelessWidget {
  const ReopenRequestLine({
    super.key,
    required this.episodeId,
    required this.canRequest,
    this.requestedAt,
    this.onAsk,
  });

  final String episodeId;
  final bool canRequest;
  final DateTime? requestedAt;
  final VoidCallback? onAsk;

  static bool hasContent({
    required bool canRequest,
    DateTime? requestedAt,
    VoidCallback? onAsk,
  }) => requestedAt != null || (canRequest && onAsk != null);

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final asked = requestedAt;
    if (asked != null) {
      return Padding(
        key: ValueKey('reopen-waiting-$episodeId'),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(Icons.hourglass_top_rounded, size: 18, color: c.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context
                    .tr(
                      'You asked to reopen it on {date}. Waiting for the administrator.',
                    )
                    .replaceAll('{date}', context.nlDates().format(asked)),
                style: context.nlType.small.copyWith(color: c.muted),
              ),
            ),
          ],
        ),
      );
    }
    if (!canRequest || onAsk == null) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: NLLink(
        key: ValueKey('reopen-ask-$episodeId'),
        icon: Icons.lock_open_rounded,
        label: context.tr('Ask to reopen'),
        onTap: onAsk!,
      ),
    );
  }
}
