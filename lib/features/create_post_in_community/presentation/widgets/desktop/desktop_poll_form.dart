import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/presentation/poll_rules.dart';

/// Create or edit a poll, as a dialog over the post composer.
class DesktopPollForm extends StatelessWidget {
  const DesktopPollForm({
    super.key,
    required this.formKey,
    required this.isEditing,
    required this.question,
    required this.options,
    required this.allowAddOptions,
    required this.allowMultipleChoices,
    required this.onAddOption,
    required this.onRemoveOption,
    required this.onAllowAddOptions,
    required this.onAllowMultipleChoices,
    required this.showNames,
    required this.onShowNames,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final bool isEditing;
  final TextEditingController question;
  final List<TextEditingController> options;
  final bool allowAddOptions;
  final bool allowMultipleChoices;
  final VoidCallback onAddOption;
  final ValueChanged<int> onRemoveOption;
  final ValueChanged<bool> onAllowAddOptions;
  final ValueChanged<bool> onAllowMultipleChoices;
  final bool showNames;
  final ValueChanged<bool> onShowNames;
  final VoidCallback onSubmit;

  /// The options still without text; the question is optional.
  List<String> _missing(BuildContext context) => [
    for (final (i, option) in options.indexed)
      if (option.text.trim().isEmpty)
        '${context.tr(AppStrings.option)} ${i + 1}',
  ];

  static const double width = 560;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Form(
      key: formKey,
      child: AppDialog(
        title: context.tr(AppStrings.createPoll),
        actions: [
          AppButton.secondary(
            label: context.tr(AppStrings.cancel),
            icon: Icons.close_rounded,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          ListenableBuilder(
            listenable: Listenable.merge(options),
            builder: (context, _) => AppButton(
              key: const ValueKey('poll-submit'),
              label: context.tr(
                isEditing ? AppStrings.save : AppStrings.createPoll,
              ),
              icon: isEditing ? Icons.check_rounded : Icons.poll_outlined,
              onPressed: _missing(context).isEmpty ? onSubmit : null,
            ),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppFieldLabel(
              label: context.tr(AppStrings.askAQuestion),
              child: CustomTextFormField(
                key: const ValueKey('poll-question'),
                title: context.tr(AppStrings.askAQuestion),
                textFormFieldController: question,
                textInputType: TextInputType.text,
                maxLength: 200,
                validator: (_) => null,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr(AppStrings.options),
                    style: AppText.secondary.copyWith(
                      color: t.inkSoft,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                AppStatusPill(
                  label: '${options.length} / ${PollRules.maxOptions}',
                  tone: AppStatusTone.primary,
                ),
              ],
            ),
            for (var i = 0; i < options.length; i++)
              Padding(
                key: ObjectKey(options[i]),
                padding: const EdgeInsets.only(top: AppSpace.sm),
                child: _optionRow(context, i),
              ),
            if (options.length < PollRules.maxOptions)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpace.md),
                  child: AppButton.tinted(
                    key: const ValueKey('poll-add-option'),
                    label: context.tr(AppStrings.addAnotherOption),
                    icon: Icons.add_rounded,
                    size: AppButtonSize.small,
                    onPressed: onAddOption,
                  ),
                ),
              ),
            Divider(height: 2 * AppSpace.lg, color: t.divider),
            _switchRow(
              context,
              AppStrings.allowAddOptions,
              allowAddOptions,
              onAllowAddOptions,
            ),
            _switchRow(
              context,
              AppStrings.allowMultipleChoices,
              allowMultipleChoices,
              onAllowMultipleChoices,
            ),
            _switchRow(
              context,
              PollRules.showNames,
              showNames,
              onShowNames,
              hint: PollRules.showNamesHint(showNames),
            ),
            ListenableBuilder(
              listenable: Listenable.merge(options),
              builder: (context, _) => NLMissingLine(
                _missing(context),
                padding: const EdgeInsets.only(top: AppSpace.md),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _optionRow(BuildContext context, int i) {
    final t = context.tokens;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          margin: const EdgeInsets.only(top: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: t.primarySoft,
            shape: BoxShape.circle,
          ),
          child: Text(
            '${i + 1}',
            style: AppText.caption.copyWith(
              color: t.primaryText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: AppSpace.sm),
        Expanded(
          child: CustomTextFormField(
            key: ValueKey('poll-option-$i'),
            title: '${context.tr(AppStrings.option)} ${i + 1} *',
            textFormFieldController: options[i],
            textInputType: TextInputType.text,
            maxLength: PollRules.maxOptionLength,
            validator: (value) => (value ?? '').trim().isEmpty
                ? context.tr(AppStrings.pleaseEnterAnOption)
                : PollRules.has(options.take(i).map((o) => o.text), value!)
                ? context.tr(PollRules.alreadyThere)
                : null,
          ),
        ),
        if (options.length > 2)
          IconButton(
            tooltip: context.tr(AppStrings.remove),
            onPressed: () => onRemoveOption(i),
            icon: Icon(Icons.close_rounded, size: 18, color: t.muted),
          ),
      ],
    );
  }

  Widget _switchRow(
    BuildContext context,
    String label,
    bool value,
    ValueChanged<bool> onChanged, {
    String? hint,
  }) {
    final t = context.tokens;
    return MergeSemantics(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(label),
                  style: AppText.table.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (hint != null)
                  Text(
                    context.tr(hint),
                    style: AppText.secondary.copyWith(color: t.muted),
                  ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeTrackColor: t.primary,
            activeThumbColor: t.onPrimary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
