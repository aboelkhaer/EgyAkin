import 'package:egy_akin/app/network/page_reads.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/consultation/data/datasources/patient_consultations_api.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/asked_doctors.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/widgets/overview_cards.dart';

import '../../../../exports.dart';

/// "Consultations" in the patient's file: each question, whom it asked, who
/// answered and when. The asked doctor answers from here. Hidden until the
/// server answers and when the case has none.
class PatientConsultationsCard extends StatefulWidget {
  const PatientConsultationsCard({
    super.key,
    required this.api,
    required this.patientId,
    required this.onOpen,
    this.onAsk,
  });

  final PatientConsultationsApi api;
  final String patientId;

  /// Opens a consultation; the card reads its answers again when it closes.
  final Future<void> Function(PatientConsultation consultation) onOpen;

  /// "Ask a doctor", for the case's doctor.
  final VoidCallback? onAsk;

  /// How many show before "Show all".
  static const shown = 2;

  @override
  State<PatientConsultationsCard> createState() =>
      _PatientConsultationsCardState();
}

class _PatientConsultationsCardState extends State<PatientConsultationsCard>
    with StopsPageReads<PatientConsultationsCard> {
  List<PatientConsultation> _items = const [];
  bool _all = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await reading(
        () => widget.api.ofPatient(widget.patientId),
      );
      if (mounted) setState(() => _items = items);
    } catch (_) {
      // The file works without the card.
    }
  }

  Future<void> _open(PatientConsultation c) async {
    await widget.onOpen(c);
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    final c = context.nl;
    final visible = _all
        ? _items
        : _items.take(PatientConsultationsCard.shown).toList();
    return OverviewCard(
      key: const ValueKey('overview-consultations'),
      icon: Icons.medical_information_outlined,
      title: context
          .tr('Consultations ({n})')
          .replaceAll('{n}', '${_items.length}'),
      actionLabel: context.tr('Ask a doctor'),
      actionIcon: Icons.person_search_outlined,
      onAction: widget.onAsk,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, item) in visible.indexed) ...[
            if (i > 0) Divider(height: 24, color: c.hairline),
            _Item(item: item, onOpen: () => unawaited(_open(item))),
          ],
          if (_items.length > PatientConsultationsCard.shown)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('consultations-show-all'),
                onPressed: () => setState(() => _all = !_all),
                style: TextButton.styleFrom(
                  foregroundColor: c.accent,
                  minimumSize: const Size(44, 44),
                  padding: EdgeInsets.zero,
                ),
                icon: Icon(
                  _all ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                  size: 18,
                ),
                label: Text(context.tr(_all ? 'Show less' : 'Show all')),
              ),
            ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.item, required this.onOpen});

  final PatientConsultation item;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final muted = type.small.copyWith(color: c.muted);
    final asked = askedDoctorsLine(context, item.asked);
    final by = [
      if (item.askedByName != null)
        '${context.tr('Asked by')} ${context.tr('Dr.')} ${context.nameInLine(item.askedByName!)}',
      if (item.createdAt != null)
        context.nlDates('d MMM').format(item.createdAt!),
      if (!item.isOpen) consultationStateText(context, isOpen: false),
    ].join(' · ');
    return Column(
      key: ValueKey('patient-consultation-${item.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NLOwnText(
                item.question,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: type.label.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (by.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(by, style: muted),
              ],
              if (asked.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(asked, style: muted),
              ],
              for (final a in item.answers) ...[
                const SizedBox(height: 8),
                _Answer(answer: a),
              ],
            ],
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (item.canReply)
              NLSecondaryButton(
                key: ValueKey('patient-consultation-reply-${item.id}'),
                icon: Icons.reply_rounded,
                label: context.tr('Reply'),
                onPressed: onOpen,
              )
            else
              TextButton.icon(
                onPressed: onOpen,
                style: TextButton.styleFrom(
                  foregroundColor: c.accent,
                  minimumSize: const Size(44, 40),
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(Icons.forum_outlined, size: 18),
                label: Text(context.tr('Open the consultation')),
              ),
            NewAnswersPill(count: item.newAnswers),
          ],
        ),
      ],
    );
  }
}

class _Answer extends StatelessWidget {
  const _Answer({required this.answer});

  final ConsultationAnswer answer;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      padding: const EdgeInsetsDirectional.only(start: 10),
      decoration: BoxDecoration(
        border: BorderDirectional(start: BorderSide(color: c.accent, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            [
              '${context.tr('Dr.')} ${answer.doctor}',
              if (answer.at != null)
                context.nlDates('d MMM, HH:mm').format(answer.at!),
            ].join(' · '),
            style: type.small.copyWith(
              color: c.text,
              fontWeight: FontWeight.w600,
            ),
          ),
          NLOwnText(
            answer.text,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: type.small.copyWith(color: c.text),
          ),
        ],
      ),
    );
  }
}
