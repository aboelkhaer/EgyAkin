import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/shared/widgets/multiple_question_other_field.dart';

import '../../../exports.dart';

class BuildMultipleValueQuestion extends StatelessWidget {
  final List<QuestionModel> questionList;
  final int index;
  final List<Widget> children;
  final String? Function(String?)? validator;
  final String initialValue;
  final Function(String)? onChanged;
  final List<dynamic> listContainOther;
  final bool isOldAnswer;
  final String? oldAnswer;
  final bool showAiFilledBanner;
  final VoidCallback? onClearAiFilledMark;

  /// Desktop chips: the options, which are selected, and what a tap does.
  /// When set, windows ≥ 900px show [AppChipsChoice] instead of [children].
  final List<dynamic>? options;
  final Iterable<dynamic>? selectedOptions;
  final ValueChanged<dynamic>? onToggleOption;

  const BuildMultipleValueQuestion({
    super.key,
    required this.questionList,
    required this.index,
    required this.onChanged,
    required this.initialValue,
    required this.validator,
    required this.children,
    required this.listContainOther,
    this.isOldAnswer = false,
    this.oldAnswer,
    this.showAiFilledBanner = false,
    this.onClearAiFilledMark,
    this.options,
    this.selectedOptions,
    this.onToggleOption,
  });

  @override
  Widget build(BuildContext context) {
    final showOtherField =
        !isOldAnswer && listContainOther.contains(AppStrings.others);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showAiFilledBanner) const AiFilledFieldBanner(),
        if (context.isDesktopLayout &&
            options != null &&
            onToggleOption != null)
          AppChipsChoice(
            options: [for (final option in options!) option.toString()],
            selected: {
              for (final option in selectedOptions ?? const [])
                option.toString(),
            },
            onToggle: (label, _) => onToggleOption!(
              options!.firstWhere((option) => option.toString() == label),
            ),
          )
        else
          Wrap(
            spacing: 8.w,
            runSpacing: 6.h,
            alignment: WrapAlignment.start,
            children: children,
          ),
        if (showOtherField) ...[
          SizedBox(height: 10.h),
          MultipleQuestionOtherField(
            key: ValueKey('multiple_other_${questionList[index].id}'),
            initialValue: initialValue,
            validator: validator,
            onClearAiFilledMark: onClearAiFilledMark,
            onChanged: onChanged,
          ),
        ],
        if (isOldAnswer)
          Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: Row(
              children: [
                Text('${context.tr(AppStrings.oldAnswer)}:'),
                SizedBox(width: 5.w),
                Flexible(
                  child: Text(
                    context.tr(oldAnswer ?? ''),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
