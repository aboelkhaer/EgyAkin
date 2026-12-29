import 'package:egy_akin/features/v4_form/presentation/widgets/latin_digits_formatter.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../v4_centers/data/centers_api.dart';
import '../../../v4_centers/presentation/center_picker.dart';
import '../../../v4_centers/presentation/widgets/choice_row.dart';
import '../../../v4_patient_api/patient_api_models.dart' as v4;
import '../../data/doctor_profile_api.dart';
import '../../data/doctor_profile_models.dart';
import '../widgets/profile_parts.dart';
import 'profile_sheet_frame.dart';

const _firstYear = 1940;

/// A text that must be there.
String? filledProblem(BuildContext context, String? value) =>
    (value ?? '').trim().isEmpty ? context.tr('Write this first') : null;

/// A year is optional, but must make sense when given.
String? yearProblem(
  BuildContext context,
  String? value, {
  required int last,
  int? notBefore,
}) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return null;
  final year = int.tryParse(text);
  if (year == null || year < _firstYear || year > last) {
    return context
        .tr('Write a year from {first} to {last}')
        .replaceAll('{first}', '$_firstYear')
        .replaceAll('{last}', '$last');
  }
  if (notBefore != null && year < notBefore) {
    return context.tr('It ends before it starts');
  }
  return null;
}

/// An optional year, digits only.
class ProfileYearField extends StatelessWidget {
  const ProfileYearField({
    super.key,
    required this.label,
    required this.controller,
    required this.validator,
    this.soft = false,
  });

  final bool soft;
  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) => NLTextField(
    label: label,
    controller: controller,
    validator: validator,
    ltr: true,
    hint: context.tr('Year'),
    soft: soft,
    suffixIcon: Icon(
      Icons.calendar_today_outlined,
      size: 17,
      color: context.nl.muted,
    ),
    keyboardType: TextInputType.number,
    inputFormatters: [
      const LatinDigitsFormatter(),
      LengthLimitingTextInputFormatter(4),
    ],
  );
}

/// Adds or edits one job.
class PositionSheet extends StatefulWidget {
  const PositionSheet({
    super.key,
    required this.api,
    this.centers,
    this.position,
    this.now,
  });

  final DoctorProfileApi api;

  /// Offers the list of hospitals and centers; null hides it.
  final CentersApi? centers;

  /// Null adds a new one.
  final ProfilePosition? position;
  final DateTime? now;

  @override
  State<PositionSheet> createState() => _PositionSheetState();
}

class _PositionSheetState extends State<PositionSheet> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.position?.title);
  late final _place = TextEditingController();
  late final _from = TextEditingController(
    text: widget.position?.fromYear?.toString(),
  );
  late final _to = TextEditingController(
    text: widget.position?.toYear?.toString(),
  );
  late bool _current = widget.position?.current ?? true;
  String? _centerId;
  bool _placeShown = false;
  late List<Object?> _before;

  int get _thisYear => (widget.now ?? DateTime.now()).year;

  List<Object?> get _now => [
    _title.text.trim(),
    _place.text.trim(),
    _centerId,
    _from.text,
    _current ? '' : _to.text,
    _current,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_placeShown) return;
    // The center's name needs the language, which initState cannot read.
    _placeShown = true;
    _centerId = widget.position?.center?.id;
    _place.text = widget.position?.placeFor(profileLanguage(context)) ?? '';
    _before = _now;
  }

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  Future<void> _pickCenter() async {
    final center = await showCentersSheet<v4.Center>(
      context,
      builder: (_) => NewLookTheme(
        child: CenterPicker(
          api: widget.centers!,
          currentId: _centerId,
          title: context.tr('Workplace'),
        ),
      ),
    );
    if (center == null || !mounted) return;
    setState(() {
      _centerId = center.id;
      _place.text = center.nameFor(profileLanguage(context));
    });
  }

  Future<DoctorProfile>? _save() {
    if (!_form.currentState!.validate()) return null;
    return widget.api.savePosition(
      PositionDraft(
        title: _title.text,
        // A listed center brings its own name.
        organisation: _centerId == null ? _place.text : null,
        centerId: _centerId,
        fromYear: int.tryParse(_from.text),
        toYear: int.tryParse(_to.text),
        current: _current,
      ),
      id: widget.position?.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final position = widget.position;
    return ProfileSheetFrame(
      icon: Icons.work_outline_rounded,
      title: context.tr(position == null ? 'Add a job' : 'Edit job'),
      isDirty: () => !sameValues(_before, _now),
      onSave: _save,
      fields: Listenable.merge([_title, _place]),
      missing: () => [
        if (_title.text.trim().isEmpty) context.tr('Job title'),
        if (_place.text.trim().isEmpty) context.tr('Workplace'),
      ],
      onDelete: position == null
          ? null
          : () => widget.api.deletePosition(position.id),
      deleteQuestion: context.tr('Delete this job?'),
      child: Form(
        key: _form,
        // A red line goes as soon as the value is right.
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NLTextField(
              key: const ValueKey('position-title'),
              label: context.tr('Job title'),
              required: true,
              soft: true,
              icon: Icons.badge_outlined,
              hint: context.tr('For example: Consultant nephrologist'),
              controller: _title,
              inputFormatters: [LengthLimitingTextInputFormatter(150)],
              validator: (v) => filledProblem(context, v),
            ),
            const SizedBox(height: 16),
            NLTextField(
              key: const ValueKey('position-place'),
              label: context.tr('Workplace'),
              required: true,
              soft: true,
              icon: Icons.local_hospital_outlined,
              hint: context.tr('Hospital, university or clinic'),
              controller: _place,
              inputFormatters: [LengthLimitingTextInputFormatter(200)],
              suffixIcon: _centerId == null
                  ? null
                  : Icon(
                      Icons.check_circle_rounded,
                      size: 19,
                      color: c.success,
                    ),
              trailing: widget.centers == null
                  ? null
                  : _ListButton(
                      key: const ValueKey('position-center'),
                      onTap: _pickCenter,
                    ),
              // Typing another name leaves the listed center.
              onChanged: (_) {
                if (_centerId != null) setState(() => _centerId = null);
              },
              validator: (v) => filledProblem(context, v),
            ),
            const SizedBox(height: 18),
            Container(
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.hairline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      12,
                      8,
                      8,
                      8,
                    ),
                    child: Row(
                      children: [
                        const NLIconTile(Icons.schedule_rounded, size: 32),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            context.tr('I work here now'),
                            style: context.nlType.label.copyWith(
                              fontSize: 14.5,
                              color: c.text,
                            ),
                          ),
                        ),
                        Semantics(
                          label: context.tr('I work here now'),
                          child: Switch.adaptive(
                            key: const ValueKey('position-current'),
                            value: _current,
                            onChanged: (v) => setState(() => _current = v),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: c.hairline),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ProfileYearField(
                            key: const ValueKey('position-from'),
                            label: context.tr('From year'),
                            soft: true,
                            controller: _from,
                            validator: (v) =>
                                yearProblem(context, v, last: _thisYear),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(6, 42, 6, 0),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: c.muted,
                          ),
                        ),
                        Expanded(
                          child: _current
                              ? const _Present()
                              : ProfileYearField(
                                  key: const ValueKey('position-to'),
                                  label: context.tr('To year'),
                                  soft: true,
                                  controller: _to,
                                  validator: (v) => yearProblem(
                                    context,
                                    v,
                                    last: _thisYear,
                                    notBefore: int.tryParse(_from.text),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the list of hospitals beside the workplace label.
class _ListButton extends StatelessWidget {
  const _ListButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      child: Material(
        color: c.accent.withValues(alpha: c.isDark ? .16 : .08),
        borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search_rounded, size: 15, color: c.accent),
                const SizedBox(width: 5),
                Text(
                  context.tr('Choose from the list'),
                  style: context.nlType.label.copyWith(
                    fontSize: 12.5,
                    color: c.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The end of a job that is still going on.
class _Present extends StatelessWidget {
  const _Present();

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NLFieldLabel(context.tr('To year')),
        const SizedBox(height: 6),
        Container(
          constraints: const BoxConstraints(
            minHeight: NewLookMetrics.fieldHeight,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: c.successFill,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.success.withValues(alpha: .3)),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: c.success,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr('Until now'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.nlType.label.copyWith(color: c.success),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Adds or edits one degree.
class EducationSheet extends StatefulWidget {
  const EducationSheet({
    super.key,
    required this.api,
    this.education,
    this.now,
  });

  final DoctorProfileApi api;

  /// Null adds a new one.
  final ProfileEducation? education;
  final DateTime? now;

  @override
  State<EducationSheet> createState() => _EducationSheetState();
}

class _EducationSheetState extends State<EducationSheet> {
  final _form = GlobalKey<FormState>();
  late final _degree = TextEditingController(text: widget.education?.degree);
  late final _place = TextEditingController(
    text: widget.education?.institution,
  );
  late final _year = TextEditingController(
    text: widget.education?.year?.toString(),
  );
  late final List<Object?> _before;

  List<Object?> get _now => [
    _degree.text.trim(),
    _place.text.trim(),
    _year.text,
  ];

  @override
  void initState() {
    super.initState();
    _before = _now;
  }

  @override
  void dispose() {
    _degree.dispose();
    _place.dispose();
    _year.dispose();
    super.dispose();
  }

  Future<DoctorProfile>? _save() {
    if (!_form.currentState!.validate()) return null;
    return widget.api.saveEducation(
      EducationDraft(
        degree: _degree.text,
        institution: _place.text,
        year: int.tryParse(_year.text),
      ),
      id: widget.education?.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final education = widget.education;
    // A degree still being studied for ends in the next few years.
    final last = (widget.now ?? DateTime.now()).year + 8;
    return ProfileSheetFrame(
      icon: Icons.school_outlined,
      title: context.tr(education == null ? 'Add education' : 'Edit education'),
      isDirty: () => !sameValues(_before, _now),
      onSave: _save,
      fields: Listenable.merge([_degree, _place]),
      missing: () => [
        if (_degree.text.trim().isEmpty) context.tr('Degree'),
        if (_place.text.trim().isEmpty)
          context.tr('University or institution'),
      ],
      onDelete: education == null
          ? null
          : () => widget.api.deleteEducation(education.id),
      deleteQuestion: context.tr('Delete this degree?'),
      child: Form(
        key: _form,
        // A red line goes as soon as the value is right.
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NLTextField(
              key: const ValueKey('education-degree'),
              soft: true,
              icon: Icons.school_outlined,
              label: context.tr('Degree'),
              required: true,
              hint: context.tr('For example: MD Nephrology'),
              controller: _degree,
              inputFormatters: [LengthLimitingTextInputFormatter(150)],
              validator: (v) => filledProblem(context, v),
            ),
            const SizedBox(height: 16),
            NLTextField(
              key: const ValueKey('education-place'),
              soft: true,
              icon: Icons.account_balance_outlined,
              label: context.tr('University or institution'),
              required: true,
              controller: _place,
              inputFormatters: [LengthLimitingTextInputFormatter(200)],
              validator: (v) => filledProblem(context, v),
            ),
            const SizedBox(height: 16),
            ProfileYearField(
              key: const ValueKey('education-year'),
              soft: true,
              label: context.tr('Graduation year'),
              controller: _year,
              validator: (v) => yearProblem(context, v, last: last),
            ),
          ],
        ),
      ),
    );
  }
}

/// Whether a form still holds the values it opened with.
bool sameValues(List<Object?> a, List<Object?> b) {
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
