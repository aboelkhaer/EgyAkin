import 'dart:developer';
import 'dart:ui';

import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/all_doctors_patients/data/models/get_filters_options_model_response.dart';
import 'package:egy_akin/features/all_doctors_patients/domain/patient_filter_text.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/latin_digits_formatter.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/v4_question_field.dart'
    show LongOptionPicker;

class BuildFilterWidget extends StatefulWidget {
  final List<GetFiltersOptionsDataModelResponse>? filters;
  final dynamic cubit;
  final bool isCurrentDoctor;

  /// Takes every filter off the list at once; null asks the cubit for the
  /// list without filters.
  final VoidCallback? onReset;

  const BuildFilterWidget({
    super.key,
    required this.filters,
    required this.cubit,
    required this.isCurrentDoctor,
    this.onReset,
  });

  @override
  State<BuildFilterWidget> createState() => _BuildFilterWidgetState();
}

class _BuildFilterWidgetState extends State<BuildFilterWidget>
    with SingleTickerProviderStateMixin {
  /// More choices than this open a list with a search.
  static const _pillsUpTo = 12;

  late final AnimationController _introController;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  late final Animation<double> _listFade;

  /// The filters as they were: closing without Apply brings them back.
  Map<String, String> _before = const {};
  bool _done = false;

  /// The number boxes, by filter and end.
  final Map<String, TextEditingController> _numberBoxes = {};

  Map<String, String> get _formData {
    final data = widget.cubit?.formData;
    return data is Map<String, String> ? data : {};
  }

  void _set(String key, String value) => setState(() {
    if (value.trim().isEmpty) {
      _formData.remove(key);
    } else {
      _formData[key] = value;
    }
  });

  void _apply() {
    _done = true;
    Navigator.of(context).pop();
    try {
      widget.cubit.applyPatientFilters(
        widget.isCurrentDoctor ? 'true' : 'false',
      );
    } catch (e) {
      log('applyPatientFilters not available: $e');
    }
  }

  /// With filters on the list, the list follows at once; else only what was
  /// chosen here goes.
  void _reset() {
    final filtered = patientFiltersInUse(_before).isNotEmpty;
    try {
      widget.cubit.resetFormData();
    } catch (e) {
      log('resetFormData not available: $e');
    }
    if (!filtered) {
      setState(() {});
      return;
    }
    if (widget.onReset == null) {
      _apply();
      return;
    }
    _done = true;
    Navigator.of(context).pop();
    widget.onReset!();
  }

  @override
  void initState() {
    super.initState();
    _before = {..._formData};
    if (widget.cubit != null && widget.filters != null) {
      try {
        widget.cubit.setFiltersForRequest(widget.filters);
        widget.cubit.textFormFieldControllersInit(widget.filters!);
      } catch (e) {
        log('textFormFieldControllersInit not available: $e');
      }
    }

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _headerFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
      ),
    );
    _listFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.25, 1.0, curve: Curves.easeOut),
    );
    _introController.forward();
  }

  @override
  void dispose() {
    for (final box in _numberBoxes.values) {
      box.dispose();
    }
    _introController.dispose();
    super.dispose();
  }

  IconData _iconForType(String? type) {
    switch (type) {
      case 'string':
        return Icons.short_text_rounded;
      case 'select':
        return Icons.arrow_drop_down_circle_outlined;
      case 'checkbox':
        return Icons.radio_button_checked_rounded;
      case 'multiple':
        return Icons.checklist_rounded;
      case 'date_range':
        return Icons.date_range_rounded;
      case 'number_range':
        return Icons.pin_rounded;
      default:
        return Icons.tune_rounded;
    }
  }

  Future<DateTime?> _pickDate(BuildContext context, bool isDark) {
    return showNLDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? const ColorScheme.dark(
                    primary: AppColors.primary,
                    onPrimary: Colors.white,
                    surface: Color(0xFF211B1E),
                    onSurface: Colors.white,
                  )
                : ColorScheme.light(
                    primary: AppColors.brand(context),
                    onPrimary: Colors.white,
                    surface: Colors.white,
                    onSurface: const Color(0xFF16131A),
                  ),
          ),
          child: child!,
        );
      },
    );
  }

  String _formatPicked(DateTime picked) {
    return '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = HomeDashboardColors.primary(isDark);
        final scaffold = HomeDashboardColors.scaffold(isDark);
        final filters =
            widget.filters ?? const <GetFiltersOptionsDataModelResponse>[];
        final activeCount = patientFiltersInUse(_formData).length;
        // Keyboard open: pad by inset (that space sits under the keyboard).
        // Keyboard closed: keep a safe-area gap under the actions.
        final keyboard = MediaQuery.viewInsetsOf(context).bottom;
        final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
        final footerGap =
            keyboard > 0 ? keyboard + 20 : (safeBottom > 0 ? safeBottom : 12.h);

        return PopScope(
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop || _done) return;
            _done = true;
            _formData
              ..clear()
              ..addAll(_before);
          },
          child: ColoredBox(
            color: scaffold,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  top: -28.h,
                  right: -24.w,
                  child: IgnorePointer(
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                      child: Container(
                        width: 110.r,
                        height: 110.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: primary.withValues(alpha: isDark ? 0.14 : 0.08),
                        ),
                      ),
                    ),
                  ),
                ),
                Column(
                  children: [
                    FadeTransition(
                      opacity: _headerFade,
                      child: SlideTransition(
                        position: _headerSlide,
                        child: _FilterHeader(
                          isDark: isDark,
                          primary: primary,
                          activeCount: activeCount,
                          onClose: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                    ),
                    Expanded(
                      child: FadeTransition(
                        opacity: _listFade,
                        child: filters.isEmpty
                            ? Center(
                                child: Text(
                                  context.tr(AppStrings.noData),
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: HomeDashboardColors.subtitle(isDark),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                physics: const BouncingScrollPhysics(),
                                keyboardDismissBehavior:
                                    ScrollViewKeyboardDismissBehavior.onDrag,
                                padding: EdgeInsets.fromLTRB(
                                  12.w,
                                  4.h,
                                  12.w,
                                  12.h,
                                ),
                                itemCount: filters.length,
                                itemBuilder: (context, index) {
                                  final filter = filters[index];
                                  final accent = primary;
                                  final group = filter.groupName?.trim() ?? '';
                                  final startsGroup = group.isNotEmpty &&
                                      (index == 0 ||
                                          filters[index - 1].groupName?.trim() !=
                                              group);
                                  return TweenAnimationBuilder<double>(
                                    tween: Tween(begin: 0, end: 1),
                                    duration: Duration(
                                      milliseconds: 280 + (index * 40),
                                    ),
                                    curve: Curves.easeOutCubic,
                                    builder: (context, t, child) {
                                      return Opacity(
                                        opacity: t.clamp(0.0, 1.0),
                                        child: Transform.translate(
                                          offset: Offset(0, (1 - t) * 10),
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: Padding(
                                      padding: EdgeInsets.only(bottom: 8.h),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          if (startsGroup)
                                            _GroupTitle(
                                              title: group,
                                              isDark: isDark,
                                            ),
                                          _FilterSectionCard(
                                            isDark: isDark,
                                            accent: accent,
                                            icon: _iconForType(filter.type),
                                            title:
                                                filter.condition?.toString() ??
                                                '',
                                            child: _buildFilterControl(
                                              filter: filter,
                                              isDark: isDark,
                                              accent: accent,
                                              primary: primary,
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
                    _FilterFooter(
                      isDark: isDark,
                      primary: primary,
                      bottomInset: footerGap,
                      onReset: _reset,
                      onApply: _apply,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static List<String> _choices(GetFiltersOptionsDataModelResponse filter) => [
    for (final value in filter.values ?? const <dynamic>[]) '$value',
    if (filter.values == null)
      for (final option in filter.options ?? const <Map<String, dynamic>>[])
        '${option['value']}',
  ];

  Widget _buildFilterControl({
    required GetFiltersOptionsDataModelResponse filter,
    required bool isDark,
    required Color accent,
    required Color primary,
  }) {
    final id = '${filter.id}';
    switch (filter.type) {
      case 'string':
        return CustomTextFormField(
          title: filter.condition.toString(),
          textFormFieldController: widget.cubit.controllers[id],
          textInputType: filter.keyboardType == 'number'
              ? TextInputType.phone
              : filter.keyboardType == 'email'
                  ? TextInputType.emailAddress
                  : filter.keyboardType == 'date'
                      ? TextInputType.datetime
                      : TextInputType.text,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            LengthLimitingTextInputFormatter(255),
          ],
          validator: (_) => null,
          onChanged: (value) => _set(id, value.toString()),
        );

      case 'select':
        final choices = _choices(filter);
        final chosen = _formData[id];
        if (choices.length > LongOptionPicker.threshold) {
          return _longPicker(filter, choices, {?chosen}, multiple: false);
        }
        // The look of the text boxes beside it: white on the desktop.
        final desktop = context.isDesktopLayout;
        final look = isDark ? NewLookColors.dark : NewLookColors.light;
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          decoration: BoxDecoration(
            color:
                desktop ? look.field : HomeDashboardColors.surfaceBg(isDark),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: desktop
                  ? look.fieldBorder
                  : HomeDashboardColors.border(isDark).withValues(alpha: 0.8),
            ),
          ),
          child: DropdownButtonFormField<String>(
            // A new field after Reset, so the choice leaves the screen too.
            key: ValueKey('filter-$id-$chosen'),
            isDense: true,
            validator: (_) => null,
            value: choices.contains(chosen) ? chosen : '',
            items: [
              for (final value in ['', ...choices])
                DropdownMenuItem<String>(
                  value: value,
                  child: Text(
                    value.isEmpty
                        ? context.tr('Any')
                        : filterChoiceLabel(filter, value),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: value.isEmpty
                          ? HomeDashboardColors.subtitle(isDark)
                          : HomeDashboardColors.title(isDark),
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
            onChanged: (value) => _set(id, value ?? ''),
            isExpanded: true,
            menuMaxHeight: 320,
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: primary,
              size: 18.sp,
            ),
            // The box around it draws the border.
            decoration: const InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 12,
              ),
            ),
          ),
        );

      case 'checkbox':
        return Wrap(
          spacing: 6.w,
          runSpacing: 6.h,
          children: [
            for (final value in _choices(filter))
              _ChoicePill(
                key: ValueKey('filter-$id-$value'),
                label: filterChoiceLabel(filter, value),
                selected: _formData[id] == value,
                accent: accent,
                isDark: isDark,
                // A second tap takes the choice off.
                onTap: () => _set(id, _formData[id] == value ? '' : value),
              ),
          ],
        );

      case 'multiple':
        final choices = _choices(filter);
        final picked = filterChoices(_formData[id]);
        if (choices.length > _pillsUpTo) {
          return _longPicker(filter, choices, {...picked}, multiple: true);
        }
        return Wrap(
          spacing: 6.w,
          runSpacing: 6.h,
          children: [
            for (final value in choices)
              _ChoicePill(
                key: ValueKey('filter-$id-$value'),
                label: filterChoiceLabel(filter, value),
                selected: picked.contains(value),
                accent: accent,
                isDark: isDark,
                multi: true,
                onTap: () => _set(
                  id,
                  picked.contains(value)
                      ? picked.where((v) => v != value).join(',')
                      : [...picked, value].join(','),
                ),
              ),
          ],
        );

      case 'date_range':
        final range = FilterRange.parse(_formData[id]) ?? const FilterRange();
        Widget day(
          String label,
          String? value,
          FilterRange Function(String day) withDay,
        ) {
          final shown = DateTime.tryParse(value ?? '');
          return Expanded(
            child: _DateTile(
              isDark: isDark,
              accent: accent,
              label: context.tr(label),
              value: shown == null
                  ? context.tr(AppStrings.selectDate)
                  : context.nlDates().format(shown),
              onTap: () async {
                final picked = await _pickDate(context, isDark);
                if (picked == null || !mounted) return;
                _set(id, withDay(_formatPicked(picked)).raw);
              },
            ),
          );
        }
        return Row(
          children: [
            day('From', range.from, (d) => FilterRange(from: d, to: range.to)),
            SizedBox(width: 8.w),
            day('To', range.to, (d) => FilterRange(from: range.from, to: d)),
          ],
        );

      case 'number_range':
        final range = FilterRange.parse(_formData[id]) ?? const FilterRange();
        Widget number(
          String end,
          String label,
          String? value,
          FilterRange Function(String? number) withNumber,
        ) {
          final box = _numberBoxes.putIfAbsent(
            '${id}_$end',
            () => TextEditingController(text: value ?? ''),
          );
          // Reset empties the filter from outside the box.
          if (value == null && box.text.isNotEmpty) box.clear();
          return Expanded(
            child: CustomTextFormField(
              key: ValueKey('filter-$id-$end'),
              title: context.tr(label),
              textFormFieldController: box,
              textInputType: TextInputType.number,
              textInputAction:
                  end == 'to' ? TextInputAction.done : TextInputAction.next,
              inputFormatters: [
                const LatinDigitsFormatter(),
                LengthLimitingTextInputFormatter(10),
              ],
              validator: (_) => null,
              onChanged: (typed) {
                final text = typed.toString().trim();
                _set(id, withNumber(text.isEmpty ? null : text).raw);
              },
            ),
          );
        }
        return Row(
          children: [
            number(
              'from',
              'From',
              range.from,
              (n) => FilterRange(from: n, to: range.to),
            ),
            SizedBox(width: 8.w),
            number(
              'to',
              'To',
              range.to,
              (n) => FilterRange(from: range.from, to: n),
            ),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _longPicker(
    GetFiltersOptionsDataModelResponse filter,
    List<String> choices,
    Set<String> picked, {
    required bool multiple,
  }) {
    final values = {
      for (final value in choices) filterChoiceLabel(filter, value): value,
    };
    return NewLookTheme(
      child: LongOptionPicker(
        key: ValueKey('filter-${filter.id}-picker'),
        pickerId: 'filter-${filter.id}',
        labels: [...values.keys],
        selected: {
          for (final value in picked) filterChoiceLabel(filter, value),
        },
        multiple: multiple,
        hint: context.tr('Any'),
        onPick: (label) {
          final value = values[label];
          if (value == null || multiple) return;
          _set('${filter.id}', picked.contains(value) ? '' : value);
        },
        onSetMany: (labels) => _set(
          '${filter.id}',
          [
            for (final e in values.entries)
              if (labels.contains(e.key)) e.value,
          ].join(','),
        ),
      ),
    );
  }
}

/// Names a part of the panel ("Registry and kidney function").
class _GroupTitle extends StatelessWidget {
  const _GroupTitle({required this.title, required this.isDark});

  final String title;
  final bool isDark;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.fromSTEB(2.w, 8.h, 2.w, 6.h),
    child: Text(
      title,
      style: TextStyle(
        fontSize: 11.5.sp,
        fontWeight: FontWeight.w700,
        color: HomeDashboardColors.subtitle(isDark),
      ),
    ),
  );
}

// ── Header ───────────────────────────────────────────────────────────────────

class _FilterHeader extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final int activeCount;
  final VoidCallback onClose;

  const _FilterHeader({
    required this.isDark,
    required this.primary,
    required this.activeCount,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 6.h, 10.w, 8.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF16131A), Color(0xFF211B1E)]
              : [
                  primary.withValues(alpha: 0.1),
                  HomeDashboardColors.scaffold(isDark)
                ],
        ),
      ),
      child: Column(
        children: [
          // The drag handle only makes sense on the phone bottom sheet.
          if (!context.isDesktopLayout) ...[
            Container(
              width: 32.w,
              height: 3.h,
              decoration: BoxDecoration(
                color: (isDark ? Colors.white : Colors.black)
                    .withValues(alpha: isDark ? 0.28 : 0.18),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            SizedBox(height: 8.h),
          ] else
            const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 30.r,
                height: 30.r,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9.r),
                  gradient: LinearGradient(
                    colors: AppColors.brandGradientColors(context),
                  ),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  color: Colors.white,
                  size: 15.sp,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(AppStrings.filter),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: isDark
                            ? Colors.white
                            : HomeDashboardColors.title(false),
                      ),
                    ),
                  ],
                ),
              ),
              if (activeCount > 0)
                Container(
                  margin: EdgeInsetsDirectional.only(end: 4.w),
                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: isDark ? 0.28 : 0.14),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '$activeCount',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : primary,
                    ),
                  ),
                ),
              Material(
                color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: Semantics(
                  button: true,
                  label: context.tr('Close'),
                  child: InkWell(
                  onTap: onClose,
                  child: SizedBox(
                    width: 28.r,
                    height: 28.r,
                    child: Icon(
                      Icons.close_rounded,
                      size: 15.sp,
                      color: isDark
                          ? Colors.white
                          : HomeDashboardColors.title(false),
                    ),
                  ),
                ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Section card ─────────────────────────────────────────────────────────────

class _FilterSectionCard extends StatelessWidget {
  final bool isDark;
  final Color accent;
  final IconData icon;
  final String title;
  final Widget child;

  const _FilterSectionCard({
    required this.isDark,
    required this.accent,
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(10.w, 9.h, 10.w, 10.h),
      decoration: HomeDashboardDecor.card(isDark).copyWith(
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: accent.withValues(alpha: isDark ? 0.24 : 0.14)),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.025),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24.r,
                height: 24.r,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(7.r),
                ),
                child: Icon(icon, size: 13.sp, color: accent),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: HomeDashboardColors.title(isDark),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          child,
        ],
      ),
    );
  }
}

// ── Choice pills ─────────────────────────────────────────────────────────────

class _ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final bool isDark;
  final bool multi;
  final VoidCallback onTap;

  const _ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.accent,
    required this.isDark,
    required this.onTap,
    this.multi = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.4,
          ),
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            gradient: selected
                ? LinearGradient(
                    colors: [accent, accent.withValues(alpha: 0.78)],
                  )
                : null,
            color: selected ? null : HomeDashboardColors.surfaceBg(isDark),
            border: Border.all(
              color: selected
                  ? accent.withValues(alpha: 0.1)
                  : HomeDashboardColors.border(isDark).withValues(alpha: 0.9),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (multi) ...[
                Icon(
                  selected
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  size: 13.sp,
                  color: selected
                      ? Colors.white
                      : HomeDashboardColors.subtitle(isDark),
                ),
                SizedBox(width: 4.w),
              ] else if (selected) ...[
                Icon(Icons.check_rounded, size: 12.sp, color: Colors.white),
                SizedBox(width: 3.w),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? Colors.white
                        : HomeDashboardColors.title(isDark),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Date tile ────────────────────────────────────────────────────────────────

class _DateTile extends StatelessWidget {
  final bool isDark;
  final Color accent;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateTile({
    required this.isDark,
    required this.accent,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.replaceAll(':', ''),
          style: TextStyle(
            fontSize: 9.5.sp,
            fontWeight: FontWeight.w700,
            color: HomeDashboardColors.subtitle(isDark),
          ),
        ),
        SizedBox(height: 4.h),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(9.r),
            child: Ink(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 9.h),
              decoration: BoxDecoration(
                color: HomeDashboardColors.surfaceBg(isDark),
                borderRadius: BorderRadius.circular(9.r),
                border: Border.all(
                  color: HomeDashboardColors.border(isDark).withValues(alpha: 0.9),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_month_rounded,
                      size: 13.sp, color: accent),
                  SizedBox(width: 5.w),
                  Expanded(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w700,
                        color: HomeDashboardColors.title(isDark),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Footer actions ───────────────────────────────────────────────────────────

class _FilterFooter extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final double bottomInset;
  final VoidCallback onReset;
  final VoidCallback onApply;

  const _FilterFooter({
    required this.isDark,
    required this.primary,
    required this.bottomInset,
    required this.onReset,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, bottomInset),
          decoration: BoxDecoration(
            color: (isDark ? const Color(0xFF211B1E) : Colors.white)
                .withValues(alpha: 0.94),
            border: Border(
              top: BorderSide(
                color: HomeDashboardColors.border(isDark).withValues(alpha: 0.8),
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onReset,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: HomeDashboardColors.title(isDark),
                    side: BorderSide(
                      color: HomeDashboardColors.border(isDark),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    minimumSize: Size(0, 36.h),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  child: NLIconLabel(icon: Icons.filter_alt_off_outlined, child: Text(
                    context.tr(AppStrings.reset),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  )),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 2,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.r),
                    gradient: LinearGradient(
                      colors: AppColors.brandGradientColors(context),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: primary.withValues(alpha: 0.22),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: onApply,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      minimumSize: Size(0, 36.h),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_rounded, size: 15.sp),
                        SizedBox(width: 4.w),
                        Text(
                          context.tr(AppStrings.apply),
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
