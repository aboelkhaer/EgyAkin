import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../data/my_research_api.dart';

/// "Case #45" for a case the server gives no name or number for.
String researchCaseTitle(BuildContext context, String? title, AnswerPlace at) =>
    title ?? context.tr('Case #{id}').replaceAll('{id}', at.patientId);

/// The cases behind one line of Data quality: open them one after the other.
/// A case opened here is ticked, so the doctor sees how far they are.
class QualityCasesPage extends StatefulWidget {
  const QualityCasesPage({
    super.key,
    required this.issue,
    required this.onOpenPlace,
  });

  final QualityIssue issue;

  /// Opens the patient file at the answer; done when the doctor is back.
  final FutureOr<void> Function(AnswerPlace) onOpenPlace;

  @override
  State<QualityCasesPage> createState() => _QualityCasesPageState();
}

class _QualityCasesPageState extends State<QualityCasesPage> {
  final _opened = <String>{};

  ResearchCase? get _next => widget.issue.cases
      .where((x) => !_opened.contains(x.place.patientId))
      .firstOrNull;

  Future<void> _open(ResearchCase item) async {
    await widget.onOpenPlace(item.place);
    if (mounted) setState(() => _opened.add(item.place.patientId));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final issue = widget.issue;
    final next = _next;
    final more = issue.count - issue.cases.length;
    return NLPageScaffold(
      title: issue.labelFor(context.currentLocale?.languageCode ?? 'en'),
      maxWidth: 760,
      child: Column(
        key: const ValueKey('quality-cases'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLPrimaryButton(
            key: const ValueKey('quality-next-case'),
            label: context.tr(
              next == null
                  ? 'All cases opened'
                  : _opened.isEmpty
                  ? 'Open the first case'
                  : 'Next case',
            ),
            icon: next == null
                ? Icons.check_rounded
                : Icons.arrow_forward_rounded,
            arrow: false,
            onPressed: next == null ? null : () => _open(next),
          ),
          const SizedBox(height: 16),
          for (final item in issue.cases)
            InkWell(
              key: ValueKey('quality-case-${item.place.patientId}'),
              onTap: () => _open(item),
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: NewLookMetrics.minTap + 8,
                ),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.hairline)),
                ),
                child: Row(
                  children: [
                    if (_opened.contains(item.place.patientId))
                      Icon(
                        Icons.check_circle_rounded,
                        size: 20,
                        color: c.success,
                        semanticLabel: context.tr('Opened'),
                      )
                    else
                      Icon(
                        Icons.folder_open_outlined,
                        size: 20,
                        color: c.muted,
                      ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: NLOwnText(
                        researchCaseTitle(context, item.title, item.place),
                        style: type.body.copyWith(color: c.text),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, size: 20, color: c.muted),
                  ],
                ),
              ),
            ),
          if (more > 0)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                context.trCount(
                  'And {n} more. They show here as these are done.',
                  more,
                ),
                style: type.small.copyWith(color: c.muted),
              ),
            ),
        ],
      ),
    );
  }
}
