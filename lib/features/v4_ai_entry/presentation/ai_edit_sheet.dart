import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart'
    show showCentersSheet;
import '../../v4_form/domain/form_models.dart';
import '../../v4_form/domain/form_status.dart';
import '../../v4_form/presentation/widgets/v4_question_field.dart';
import '../domain/ai_draft.dart';

/// What the doctor did in the correction sheet: a value of their own, or
/// back to the one that was read ([value] null).
typedef AiCorrection = ({Object? value, String? other});

/// Asks for the right value of [item] in the same box its form uses.
Future<AiCorrection?> askAiCorrection(
  BuildContext context,
  AiDraftItem item, {
  AiEdit? edited,
}) => showCentersSheet<AiCorrection>(
  context,
  titleBesideClose: true,
  builder: (_) => AiEditSheet(item: item, edited: edited),
);

class AiEditSheet extends StatefulWidget {
  const AiEditSheet({super.key, required this.item, this.edited});

  final AiDraftItem item;
  final AiEdit? edited;

  @override
  State<AiEditSheet> createState() => _AiEditSheetState();
}

class _AiEditSheetState extends State<AiEditSheet> {
  late FormAnswer? _answer = _first();

  AiDraftItem get _item => widget.item;

  /// Opens on the correction made before, else on what was read. A value in
  /// another unit is not put in the box: it would look like the right one.
  FormAnswer? _first() {
    final edited = widget.edited;
    if (edited != null) {
      return FormAnswer(value: edited.value, other: edited.other);
    }
    final q = _item.input;
    final wrongUnit = _item.flags.any(
      const {AiFlag.unitCheck, AiFlag.percentValue}.contains,
    );
    if (wrongUnit || FormValues.isEmpty(_item.value)) return null;
    final many = q?.type == FormQuestionType.multiple;
    final display = _item.display;
    return FormAnswer(
      value: many
          ? FormValues.texts(_item.value)
          : _item.value is List
          ? FormValues.texts(_item.value).join(', ')
          : '${_item.value}',
      other: q != null && display != null && display != _plainValue
          ? display
          : null,
    );
  }

  String get _plainValue => FormValues.texts(_item.value).join(', ');

  bool get _ready =>
      _answer != null &&
      _answer!.hasValue &&
      !_item.isImpossible(_answer!.value);

  void _save() {
    final value = _answer?.value;
    if (!_ready || value == null) return;
    Navigator.of(context).pop((value: value, other: _answer!.other));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final question =
        _item.input ??
        FormQuestion(
          id: _item.id,
          question: _item.label,
          type: FormQuestionType.string,
          keyboardType: _item.isNumber ? 'number' : null,
        );
    return SingleChildScrollView(
      key: const ValueKey('ai-edit-sheet'),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              end: NLSheetSpace.close(context),
            ),
            child: Text(
              context.tr('Correct the value'),
              style: type.heading2.copyWith(fontSize: 20, color: c.text),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context
                .tr('Read as: {value}')
                .replaceAll('{value}', _item.valueTextFor(lang)),
            key: const ValueKey('ai-edit-was'),
            style: type.small.copyWith(color: c.muted),
          ),
          V4QuestionField(
            key: const ValueKey('ai-edit-field'),
            question: question,
            answer: _answer,
            status: QuestionStatus.answered,
            onChanged: (a) => setState(() => _answer = a),
          ),
          const SizedBox(height: 12),
          NLPrimaryButton(
            key: const ValueKey('ai-edit-save'),
            icon: Icons.check_rounded,
            arrow: false,
            label: context.tr('Use this value'),
            onPressed: _ready ? _save : null,
          ),
          if (widget.edited != null) ...[
            const SizedBox(height: 8),
            NLSecondaryButton(
              key: const ValueKey('ai-edit-restore'),
              icon: Icons.undo_rounded,
              label: context.tr('Back to what was read'),
              onPressed: () =>
                  Navigator.of(context).pop((value: null, other: null)),
            ),
          ],
        ],
      ),
    );
  }
}
