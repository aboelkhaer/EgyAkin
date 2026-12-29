import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';

/// The icon inside a profile field, by its server key.
IconData editProfileIconOf(String key) => switch (key) {
  'name' ||
  'first_name' ||
  'last_name' ||
  'fname' ||
  'lname' => Icons.person_outline_rounded,
  'email' => Icons.mail_outline_rounded,
  'phone' || 'mobile' => Icons.phone_outlined,
  'age' => Icons.cake_outlined,
  'birth_date' => Icons.calendar_today_outlined,
  'job' => Icons.work_outline_rounded,
  'workingplace' || 'workplace' => Icons.local_hospital_outlined,
  'registration_number' => Icons.badge_outlined,
  'specialty' => Icons.medical_services_outlined,
  'highestdegree' => Icons.school_outlined,
  'country' => Icons.public_rounded,
  'city' || 'governorate' => Icons.location_on_outlined,
  'gender' => Icons.wc_rounded,
  _ => Icons.edit_note_rounded,
};

/// The muted icon at the start of a profile field.
class EditProfileFieldIcon extends StatelessWidget {
  const EditProfileFieldIcon(this.fieldKey, {super.key});

  final String fieldKey;

  @override
  Widget build(BuildContext context) =>
      Icon(editProfileIconOf(fieldKey), size: 19, color: context.nl.muted);
}

/// A card of related fields under one title.
class EditProfileSection extends StatelessWidget {
  const EditProfileSection({
    super.key,
    required this.icon,
    required this.title,
    required this.fields,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final List<Widget> fields;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return NLCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              NLIconTile(icon, size: 34),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: type.label.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                    ),
                    if (subtitle case final subtitle?)
                      Text(
                        subtitle,
                        style: type.small.copyWith(
                          fontSize: 12.5,
                          color: c.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          Divider(height: 28, color: c.hairline),
          for (final (i, field) in fields.indexed) ...[
            if (i > 0) const SizedBox(height: 14),
            field,
          ],
        ],
      ),
    );
  }
}

/// A label over its field.
class EditProfileField extends StatelessWidget {
  const EditProfileField({
    super.key,
    required this.label,
    required this.child,
    this.required = false,
  });

  final String label;
  final bool required;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NLFieldLabel(
        label,
        required: required,
        style: context.nlType.label.copyWith(
          fontSize: 13.5,
          color: context.nl.text,
        ),
      ),
      const SizedBox(height: 6),
      child,
    ],
  );
}

/// Two short fields side by side, one under the other on a narrow phone.
class EditProfilePair extends StatelessWidget {
  const EditProfilePair({super.key, required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth < 300) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [first, const SizedBox(height: 14), second],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const SizedBox(width: 12),
          Expanded(child: second),
        ],
      );
    },
  );
}

/// A choice from a list, in the box of the other fields.
class EditProfileSelect extends StatelessWidget {
  const EditProfileSelect({
    super.key,
    required this.fieldKey,
    required this.value,
    required this.options,
    required this.onChanged,
    required this.validator,
    this.labelOf,
  });

  final String fieldKey;
  final String? value;
  final List<String> options;
  final ValueChanged<String?> onChanged;
  final FormFieldValidator<String> validator;
  final String Function(String option)? labelOf;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final style = NewLookFields.textStyle(context);
    return DropdownButtonFormField<String>(
      initialValue: (value ?? '').isEmpty ? null : value,
      isExpanded: true,
      style: style,
      dropdownColor: c.surface,
      borderRadius: BorderRadius.circular(12),
      menuMaxHeight: 320,
      icon: Icon(Icons.keyboard_arrow_down_rounded, color: c.muted),
      hint: Text(
        context.tr(AppStrings.choose),
        style: style.copyWith(color: c.muted),
      ),
      decoration:
          NewLookFields.decoration(
            context,
            prefix: EditProfileFieldIcon(fieldKey),
          ).copyWith(
            contentPadding: const EdgeInsetsDirectional.fromSTEB(
              14,
              12,
              10,
              12,
            ),
          ),
      items: [
        for (final option in options)
          DropdownMenuItem(
            value: option,
            child: Text(
              labelOf?.call(option) ?? option,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: onChanged,
      validator: validator,
    );
  }
}

/// Community only, or a doctor who follows patients.
class EditProfileRole extends StatelessWidget {
  const EditProfileRole({
    super.key,
    required this.isMedicalStatistics,
    required this.memberLabel,
    required this.researchLabel,
    required this.onChanged,
  });

  final bool isMedicalStatistics;
  final String memberLabel;
  final String researchLabel;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.segmentTrack,
        borderRadius: BorderRadius.circular(14),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _option(
                context,
                Icons.forum_outlined,
                memberLabel,
                !isMedicalStatistics,
                () => onChanged(false),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _option(
                context,
                Icons.medical_services_outlined,
                researchLabel,
                isMedicalStatistics,
                () => onChanged(true),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _option(
    BuildContext context,
    IconData icon,
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    final c = context.nl;
    final ink = selected ? c.onPrimary : c.muted;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: NewLookMetrics.tap,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            gradient: selected ? c.primaryGradient : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: ink),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.nlType.label.copyWith(
                    fontSize: 13,
                    height: 1.25,
                    color: ink,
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
