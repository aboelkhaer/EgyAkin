import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../domain/form_models.dart';
import '../data_tab_cubit.dart';
import '../draft_keeper.dart';

/// "2 unsaved in Assessment" on top of the file, with a way there and a
/// Save. Not for the section on screen: that one says it itself.
class UnsavedBar extends StatefulWidget {
  const UnsavedBar({
    super.key,
    required this.cubit,
    required this.onOpen,
    this.putBack,
  });

  final DataTabCubit cubit;
  final void Function(String episodeId, String sectionId, String questionId)
  onOpen;

  /// The notice about answers of an earlier visit names their sections
  /// itself, so this one waits until it is gone.
  final ValueListenable<PutBack?>? putBack;

  @override
  State<UnsavedBar> createState() => _UnsavedBarState();
}

class _UnsavedBarState extends State<UnsavedBar> {
  bool _saving = false;

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final saved = context.tr('Saved');
    final left = context.tr(
      'Some answers were not saved. Check the marked fields.',
    );
    setState(() => _saving = true);
    final all = await widget.cubit.saveAll();
    if (mounted) setState(() => _saving = false);
    messenger?.showSnackBar(SnackBar(content: Text(all ? saved : left)));
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<DataTabCubit, DataTabState>(
    bloc: widget.cubit,
    builder: (context, _) => ListenableBuilder(
      listenable: Listenable.merge([widget.cubit.onScreen, widget.putBack]),
      builder: (context, _) {
        final cubit = widget.cubit;
        final waiting = [
          for (final p in unsavedPlaces(cubit))
            if (p.key != cubit.onScreen.value) p,
        ];
        if (waiting.isEmpty || widget.putBack?.value != null) return const SizedBox.shrink();
        final c = context.nl;
        return Container(
          key: const ValueKey('unsaved-bar'),
          padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 8, 8),
          decoration: BoxDecoration(
            color: c.warningFill,
            borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit_outlined, size: 18, color: c.warning),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      unsavedText(context, waiting),
                      style: context.nlType.small.copyWith(
                        color: c.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Wrap(
                children: [
                  TextButton.icon(
                    key: const ValueKey('unsaved-open'),
                    onPressed: () => widget.onOpen(
                      waiting.first.episodeId,
                      waiting.first.section.id,
                      waiting.first.questionId,
                    ),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: Text(context.tr('Open')),
                  ),
                  TextButton.icon(
                    key: const ValueKey('unsaved-save'),
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: Text(context.tr(_saving ? 'Saving' : 'Save')),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}

typedef UnsavedPlace = ({
  String key,
  String episodeId,
  FormSection section,

  /// The first of them.
  String questionId,
  int count,
});

/// The sections of [cubit] with answers a save would send, and how many.
List<UnsavedPlace> unsavedPlaces(DataTabCubit cubit) => [
  if (!cubit.isClosed)
    for (final s in cubit.unsavedSections())
      if (cubit.sectionOf(s.episodeId, s.sectionId) case final section?)
        (
          key: DataTabState.sectionKey(s.episodeId, s.sectionId),
          episodeId: s.episodeId,
          section: section,
          questionId:
              '${cubit.pendingItems(s.episodeId, s.sectionId).first['question_id']}',
          count: cubit.pendingItems(s.episodeId, s.sectionId).length,
        ),
];

/// "2 unsaved in Assessment", or "2 unsaved in Assessment, 1 in Outcome".
String unsavedText(BuildContext context, List<UnsavedPlace> places) {
  final lang = context.currentLocale?.languageCode ?? 'en';
  return [
    for (final p in places)
      context
          .tr('{n} not saved in {section}')
          .replaceAll('{n}', '${p.count}')
          .replaceAll('{section}', p.section.nameFor(lang)),
  ].join(' · ');
}
