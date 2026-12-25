import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_ai/data/ai_api.dart' show AiRefusal;
import '../data/ai_activity.dart';
import '../data/ai_draft_api.dart';
import '../data/pending_ai_draft.dart';
import '../domain/ai_draft.dart';

/// On the patient file: every AI draft of this doctor that waits for a
/// review, whatever device it was made on, and what is still being read
/// after the doctor closed the window (spec 4.1). The server says which
/// wait; the last one made here stands in while it can't be asked.
class PendingAiDraftBanner extends StatefulWidget {
  const PendingAiDraftBanner({
    super.key,
    required this.store,
    required this.patientId,
    required this.onReview,
    this.api,
    this.activity,
  });

  final PendingAiDraftStore store;
  final String patientId;
  final Future<void> Function(String draftId) onReview;
  final AiDraftApi? api;
  final AiActivity? activity;

  @override
  State<PendingAiDraftBanner> createState() => _PendingAiDraftBannerState();
}

class _PendingAiDraftBannerState extends State<PendingAiDraftBanner> {
  List<AiWaiting> _waiting = const [];
  late bool _wasReading = widget.activity?.isReading ?? false;

  @override
  void initState() {
    super.initState();
    widget.activity?.addListener(_changed);
    unawaited(_read());
  }

  @override
  void dispose() {
    widget.activity?.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    final reading = widget.activity?.isReading ?? false;
    if (_wasReading && !reading) unawaited(_read());
    _wasReading = reading;
    setState(() {});
  }

  Future<void> _read() async {
    List<AiWaiting>? waiting;
    try {
      waiting = (await widget.api?.waiting(widget.patientId))?.waiting;
    } catch (_) {
      waiting = null;
    }
    if (waiting == null) {
      final id = await widget.store.read(widget.patientId);
      waiting = [if (id != null) AiWaiting(id: id)];
    }
    if (mounted) setState(() => _waiting = waiting!);
  }

  /// When it was sent and what is in it.
  String? _detail(BuildContext context, AiWaiting d) {
    String count(int n, String one, String many) =>
        n == 1 ? context.tr(one) : context.trCount(many, n);
    final parts = [
      if (d.createdAt case final at?)
        context.nlDates('d MMM yyyy, HH:mm').format(at),
      if (d.answers > 0) count(d.answers, '1 value', '{n} values'),
      if (d.medications > 0)
        count(d.medications, '1 medicine', '{n} medicines'),
      if (d.files > 0) count(d.files, '1 file', '{n} files'),
    ];
    // A number and its word stay on one line.
    return parts.isEmpty
        ? null
        : [for (final p in parts) p.replaceAll(' ', '\u00a0')].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;
    final reading = activity?.isReading ?? false;
    final failure = activity?.failure;
    if (_waiting.isEmpty && !reading && failure == null) {
      return const SizedBox.shrink();
    }
    final c = context.nl;
    final type = context.nlType;
    final rows = <Widget>[
      if (reading)
        Row(
          key: const ValueKey('ai-still-reading'),
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.tr('The AI is reading what you sent…'),
                style: type.body.copyWith(color: c.text),
              ),
            ),
          ],
        ),
      if (failure != null)
        Row(
          key: const ValueKey('ai-reading-failed'),
          children: [
            Icon(Icons.warning_amber_rounded, color: c.warning, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                failure is AiRefusal && failure.message.trim().isNotEmpty
                    ? failure.message
                    : context.tr(
                        'What you sent could not be read. Nothing was changed. Send it again.',
                      ),
                style: type.body.copyWith(color: c.text),
              ),
            ),
            IconButton(
              key: const ValueKey('ai-reading-failed-close'),
              tooltip: context.tr('Close'),
              onPressed: activity!.seen,
              icon: Icon(Icons.close_rounded, size: 18, color: c.muted),
            ),
          ],
        ),
      for (final (n, d) in _waiting.indexed)
        Row(
          key: ValueKey('ai-pending-${d.id}'),
          children: [
            Icon(Icons.auto_awesome_outlined, color: c.info, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('An AI draft is waiting for your review.'),
                    style: type.body.copyWith(color: c.text),
                  ),
                  if (_detail(context, d) case final detail?)
                    Text(detail, style: type.small.copyWith(color: c.muted)),
                ],
              ),
            ),
            TextButton.icon(
              key: n == 0
                  ? const ValueKey('ai-pending-review')
                  : ValueKey('ai-pending-review-${d.id}'),
              onPressed: () async {
                await widget.onReview(d.id);
                await _read();
              },
              icon: const Icon(Icons.fact_check_outlined, size: 18),
              label: Text(
                context.tr('Review'),
                style: type.body.copyWith(
                  color: c.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
    ];
    return Container(
      key: const ValueKey('ai-pending-banner'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.infoFill,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (n, row) in rows.indexed) ...[
            if (n > 0) const SizedBox(height: 8),
            row,
          ],
        ],
      ),
    );
  }
}
