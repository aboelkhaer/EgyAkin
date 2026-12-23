import 'dart:ui' show ImageFilter;

import 'package:egy_akin/app/shared/functions/parent_dependent_options.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';

import '../../../../exports.dart';

class BuildSelectValueQuestion extends StatelessWidget {
  final List<QuestionModel> questionList;
  final int index;
  final Function(dynamic)? onChanged;
  final Function(dynamic)? onChangedForOtherField;
  final String? Function(dynamic)? validator;
  final dynamic selected;
  final bool isAddPatient;
  final Map<String, dynamic>? formData;
  final bool showAiFilledBanner;
  final VoidCallback? onClearAiFilledMark;

  /// Horizontal inset so the overlay aligns under a leading icon (add-patient).
  /// Use `0` when the select field has no leading icon (section details).
  final double? overlayLeadingInset;

  /// When true with overlay mode, show the "Others" text field inline.
  final bool embedOthersField;

  /// Draws a bordered input shell like [CustomTextFormField].
  final bool showFieldBorder;

  const BuildSelectValueQuestion({
    super.key,
    required this.questionList,
    required this.validator,
    required this.selected,
    required this.index,
    required this.onChanged,
    required this.onChangedForOtherField,
    this.isAddPatient = false,
    this.formData,
    this.showAiFilledBanner = false,
    this.onClearAiFilledMark,
    this.overlayLeadingInset,
    this.embedOthersField = false,
    this.showFieldBorder = false,
  });

  String _displayHint() {
    final lang = LocalizationService.instance.currentLanguageCode;
    final labels = questionList[index].optionLabels;
    String localize(Object value) => optionLabelFor(
          value: value,
          optionLabels: labels,
          languageCode: lang,
        );

    final id = questionList[index].id.toString();
    if (formData != null && formData!.containsKey(id)) {
      final raw = formData![id];
      if (raw is Map) {
        final answers = raw[AppStrings.answers];
        if (answers != null &&
            answers.toString().trim().isNotEmpty &&
            answers.toString() != AppStrings.empty) {
          return localize(answers);
        }
      }
    }
    if (selected != null &&
        selected.toString().trim().isNotEmpty &&
        selected.toString() != AppStrings.empty) {
      return localize(selected);
    }
    return AppStrings.choose;
  }

  bool get _isOthersSelected {
    final hint = _displayHint();
    return hint == AppStrings.others || hint == 'Others';
  }

  List<dynamic> _optionsForQuestion() {
    final q = questionList[index];
    final parentId = q.dependsOnQuestionId;
    String? parentValue;
    dynamic savedAnswer = selected ?? q.answer;
    if (parentId != null) {
      parentValue = parentAnswerFromForm(formData, parentId);
      if (parentValue == null) {
        // Fall back to the parent question's saved answer on edit forms.
        for (final parent in questionList) {
          if (parent.id == parentId) {
            parentValue = parentAnswerFromForm(
              {parentId.toString(): parent.answer},
              parentId,
            );
            break;
          }
        }
      }
    }
    return optionsForParent(
      byParent: q.valuesByParent,
      dependsOnQuestionId: parentId,
      parentValue: parentValue,
      fallbackValues: q.values,
      savedAnswer: savedAnswer,
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = _optionsForQuestion();
    if (isAddPatient) {
      final otherInitial = () {
        final id = questionList[index].id.toString();
        final raw = formData?[id];
        if (raw is Map) {
          final other = raw[AppStrings.otherField];
          if (other is String) return other;
        }
        final answer = questionList[index].answer;
        if (answer is Map) {
          final other = answer[AppStrings.otherField];
          if (other is String) return other;
        }
        return AppStrings.empty;
      }();

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showAiFilledBanner) const AiFilledFieldBanner(),
          // Desktop: 2 or 3 options show as segmented buttons.
          if (context.isDesktopLayout &&
              AppChoiceRules.useSegmented(options.length))
            _SegmentedSelectField(
              values: options,
              selected: selected,
              hasValue: _displayHint() != AppStrings.choose,
              validator: validator,
              optionLabels: questionList[index].optionLabels,
              onChanged: (v) {
                onClearAiFilledMark?.call();
                onChanged?.call(v);
              },
            )
          else
          _OverlaySelectField(
            values: options,
            selected: selected,
            displayHint: _displayHint(),
            validator: validator,
            overlayLeadingInset: overlayLeadingInset ?? 31.w,
            showFieldBorder: showFieldBorder,
            optionLabels: questionList[index].optionLabels,
            onChanged: (v) {
              onClearAiFilledMark?.call();
              onChanged?.call(v);
            },
          ),
          if (embedOthersField && _isOthersSelected) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  context.tr(AppStrings.yourOtherAnswer),
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 5),
            CustomTextFormField(
              title: context.tr(AppStrings.answerHere),
              initialValue: otherInitial,
              textInputType: TextInputType.text,
              textInputAction: TextInputAction.next,
              validator: validator,
              onChanged: (v) {
                onClearAiFilledMark?.call();
                onChangedForOtherField?.call(v);
              },
            ),
          ],
        ],
      );
    }

    final screenH = MediaQuery.sizeOf(context).height;
    final menuMaxHeight = (screenH * 0.38).clamp(200.0, 380.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showAiFilledBanner) const AiFilledFieldBanner(),
        Container(
          decoration: BoxDecoration(
            color: AppColors.brand(context).withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButtonFormField<dynamic>(
            menuMaxHeight: menuMaxHeight,
            hint: Text(
              questionList[index].answer['answers'] == '' ||
                      questionList[index].answer['answers'] == null
                  ? context.tr(AppStrings.choose)
                  : questionList[index].answer['answers'],
            ),
            validator: validator,
            value: selected,
            items: options.map((value) {
              final lang =
                  LocalizationService.instance.currentLanguageCode;
              return DropdownMenuItem<dynamic>(
                value: value,
                child: Text(
                  optionLabelFor(
                    value: value,
                    optionLabels: questionList[index].optionLabels,
                    languageCode: lang,
                  ),
                ),
              );
            }).toList(),
            onChanged: (v) {
              onClearAiFilledMark?.call();
              onChanged?.call(v);
            },
            isExpanded: true,
            decoration: const InputDecoration(
              border: OutlineInputBorder(borderSide: BorderSide.none),
            ),
          ),
        ),
        questionList[index].answer['answers'] == 'Others'
            ? Column(
                children: [
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        context.tr(AppStrings.yourOtherAnswer),
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  CustomTextFormField(
                    title: context.tr(AppStrings.answerHere),
                    initialValue: questionList[index].answer['other_field'],
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    validator: validator,
                    onChanged: (v) {
                      onClearAiFilledMark?.call();
                      onChangedForOtherField?.call(v);
                    },
                  )
                ],
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}

class _OverlaySelectField extends StatefulWidget {
  final List<dynamic> values;
  final dynamic selected;
  final String displayHint;
  final String? Function(dynamic)? validator;
  final ValueChanged<dynamic> onChanged;
  final double overlayLeadingInset;
  final bool showFieldBorder;
  final Map<String, Map<String, String>>? optionLabels;

  const _OverlaySelectField({
    required this.values,
    required this.selected,
    required this.displayHint,
    required this.validator,
    required this.onChanged,
    required this.overlayLeadingInset,
    this.showFieldBorder = false,
    this.optionLabels,
  });

  @override
  State<_OverlaySelectField> createState() => _OverlaySelectFieldState();
}

class _OverlaySelectFieldState extends State<_OverlaySelectField> {
  final LayerLink _link = LayerLink();
  final ScrollController _overlayScrollController = ScrollController();
  final GlobalKey<FormFieldState<dynamic>> _fieldKey =
      GlobalKey<FormFieldState<dynamic>>();
  OverlayEntry? _entry;
  bool _open = false;

  static const _chooseKey = '__choose__';

  @override
  void didUpdateWidget(covariant _OverlaySelectField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected ||
        oldWidget.displayHint != widget.displayHint) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _fieldKey.currentState?.didChange(widget.selected);
        _entry?.markNeedsBuild();
      });
    }
  }

  @override
  void dispose() {
    _removeOverlay();
    _overlayScrollController.dispose();
    super.dispose();
  }

  void _removeOverlay() {
    _entry?.remove();
    _entry = null;
    if (_overlayScrollController.hasClients) {
      _overlayScrollController.jumpTo(0);
    }
    if (_open && mounted) {
      setState(() => _open = false);
    } else {
      _open = false;
    }
  }

  void _toggle(bool isDark, Color primary, Color muted, Color title) {
    if (_open) {
      _removeOverlay();
      return;
    }

    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final size = box.size;
    final leading = widget.overlayLeadingInset;
    final menuWidth = size.width + leading;

    final items = <dynamic>[_chooseKey, ...widget.values];

    _entry = OverlayEntry(
      builder: (context) {
        final trackColor = isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.06);
        final thumbColor = primary.withValues(alpha: 0.85);

        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _removeOverlay,
                child: const SizedBox.expand(),
              ),
            ),
            CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              offset: Offset(-leading, size.height + 4),
              child: Material(
                color: Colors.transparent,
                elevation: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: Container(
                      width: menuWidth,
                      constraints: BoxConstraints(maxHeight: 260.h),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xCC2A2527)
                            : Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.10)
                              : const Color(0xFFE4DCCD),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                Colors.black.withValues(alpha: isDark ? 0.4 : 0.12),
                            blurRadius: 22,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          scrollbarTheme: ScrollbarThemeData(
                            thumbVisibility: const WidgetStatePropertyAll(true),
                            trackVisibility: const WidgetStatePropertyAll(true),
                            thickness: WidgetStatePropertyAll(4.w),
                            radius: Radius.circular(8.r),
                            thumbColor: WidgetStatePropertyAll(thumbColor),
                            trackColor: WidgetStatePropertyAll(trackColor),
                            trackBorderColor: const WidgetStatePropertyAll(
                                Colors.transparent),
                            crossAxisMargin: 4.w,
                            mainAxisMargin: 8.h,
                          ),
                        ),
                        child: Scrollbar(
                          controller: _overlayScrollController,
                          thumbVisibility: true,
                          trackVisibility: true,
                          interactive: true,
                          thickness: 4.w,
                          radius: Radius.circular(8.r),
                          child: ListView.builder(
                            controller: _overlayScrollController,
                            padding: EdgeInsetsDirectional.fromSTEB(0, 6.h, 8.w, 6.h),
                            shrinkWrap: true,
                            itemCount: items.length,
                            itemBuilder: (context, i) {
                              final value = items[i];
                              final isChoose = value == _chooseKey;
                              final lang = LocalizationService
                                  .instance.currentLanguageCode;
                              final label = isChoose
                                  ? context.tr(AppStrings.choose)
                                  : optionLabelFor(
                                      value: value,
                                      optionLabels: widget.optionLabels,
                                      languageCode: lang,
                                    );
                              final nothingSelected = widget.selected == null ||
                                  widget.selected.toString().isEmpty ||
                                  widget.displayHint == AppStrings.choose;
                              final isSelected = isChoose
                                  ? nothingSelected
                                  : (widget.selected == value ||
                                      widget.displayHint == value.toString() ||
                                      widget.displayHint == label);

                              return InkWell(
                                onTap: () {
                                  if (isChoose) {
                                    widget.onChanged('');
                                    _fieldKey.currentState?.didChange('');
                                  } else {
                                    widget.onChanged(value);
                                    _fieldKey.currentState?.didChange(value);
                                  }
                                  _removeOverlay();
                                },
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 11.h,
                                  ),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 18.w,
                                        child: isSelected
                                            ? Icon(
                                                Icons.check_rounded,
                                                size: 14.sp,
                                                color:
                                                    isChoose ? muted : primary,
                                              )
                                            : null,
                                      ),
                                      SizedBox(width: 8.w),
                                      Expanded(
                                        child: Text(
                                          label,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: isChoose ? muted : title,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_entry!);
    setState(() => _open = true);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
        final muted = isDark ? AppColors.darkDescription : const Color(0xFF6A6470);
        final title = isDark ? AppColors.darkTitle : const Color(0xFF16131A);
        // Desktop: 44px field, 15px text, token colours.
        final desktop = context.isDesktopLayout;
        final t = context.tokens;
        final hasValue = widget.selected != null &&
            widget.selected.toString().isNotEmpty &&
            widget.displayHint != AppStrings.choose;

        return CompositedTransformTarget(
          link: _link,
          child: FormField<dynamic>(
            key: _fieldKey,
            validator: widget.validator,
            initialValue: widget.selected,
            builder: (state) {
              final field = GestureDetector(
                onTap: () => _toggle(isDark, primary, muted, title),
                behavior: HitTestBehavior.opaque,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        widget.displayHint == AppStrings.choose
                            ? context.tr(AppStrings.choose)
                            : widget.displayHint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: desktop
                            ? AppText.body.copyWith(
                                height: 1.2,
                                color: hasValue ? t.ink : t.muted,
                              )
                            : TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                color: hasValue ? title : muted,
                              ),
                      ),
                    ),
                    Icon(
                      _open
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: desktop ? 20 : 18.sp,
                      color: desktop ? t.muted : muted,
                    ),
                  ],
                ),
              );

              final sizedField = SizedBox(
                height: kSectionQuestionFieldHeight,
                width: double.infinity,
                child: field,
              );

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.showFieldBorder && desktop)
                    Container(
                      height: AppSize.control,
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: AlignmentDirectional.centerStart,
                      decoration: BoxDecoration(
                        color: t.surface,
                        borderRadius: BorderRadius.circular(AppRadius.control),
                        border: Border.all(
                          color: state.hasError
                              ? t.danger
                              : _open
                                  ? t.primary
                                  : t.inputBorder,
                        ),
                      ),
                      child: field,
                    )
                  else if (widget.showFieldBorder)
                    Container(
                      height: kSectionQuestionFieldHeight,
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      alignment: AlignmentDirectional.centerStart,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCardBG : AppColors.subBG,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: state.hasError
                              ? const Color(0xFFD23A4E)
                              : _open
                                  ? primary
                                  : (isDark
                                      ? AppColors.darkBorder
                                      : Colors.grey.shade300),
                          width: 1,
                        ),
                      ),
                      child: field,
                    )
                  else
                    sizedField,
                  if (state.hasError)
                    Padding(
                      padding: desktop
                          ? const EdgeInsets.only(top: 6)
                          : EdgeInsets.only(top: 2.h, bottom: 2.h),
                      child: Text(
                        state.errorText ?? '',
                        style: desktop
                            ? AppText.caption.copyWith(color: t.danger)
                            : TextStyle(
                                fontSize: 10.sp,
                                height: 1.2,
                                color: context.tokens.danger,
                              ),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

/// Desktop select with 2 or 3 options: segmented buttons. Tapping the chosen
/// option again clears it, like picking "Choose" in the dropdown.
class _SegmentedSelectField extends StatelessWidget {
  const _SegmentedSelectField({
    required this.values,
    required this.selected,
    required this.hasValue,
    required this.validator,
    required this.onChanged,
    this.optionLabels,
  });

  final List<dynamic> values;
  final dynamic selected;
  final bool hasValue;
  final String? Function(dynamic)? validator;
  final ValueChanged<dynamic> onChanged;
  final Map<String, Map<String, String>>? optionLabels;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final lang = LocalizationService.instance.currentLanguageCode;
    final labels = [
      for (final value in values)
        optionLabelFor(
          value: value,
          optionLabels: optionLabels,
          languageCode: lang,
        ),
    ];
    final index = hasValue ? values.indexOf(selected) : -1;
    return FormField<dynamic>(
      validator: validator,
      initialValue: selected,
      builder: (state) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSegmentedChoice(
            options: labels,
            selected: index >= 0 ? labels[index] : null,
            allowDeselect: true,
            hasError: state.hasError,
            onChanged: (label) {
              final value = label == null ? '' : values[labels.indexOf(label)];
              state.didChange(value);
              onChanged(value);
            },
          ),
          if (state.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                state.errorText ?? '',
                style: AppText.caption.copyWith(color: t.danger),
              ),
            ),
        ],
      ),
    );
  }
}
