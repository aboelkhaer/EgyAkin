import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../exports.dart';
import '../domain/medication_models.dart';

/// The head of the medicine editor.
class MedicineEditorHead extends StatelessWidget {
  const MedicineEditorHead({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: c.primaryGradient,
              borderRadius: BorderRadius.circular(15),
              boxShadow: homeShadow(c, tint: c.primary),
            ),
            child: Icon(Icons.medication_rounded, size: 24, color: c.onPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: type.heading2.copyWith(
                      fontSize: 20,
                      height: 1.25,
                      color: c.text,
                    ),
                  ),
                ),
                Text(
                  context.tr('Choose the drug and how it is taken'),
                  style: type.small.copyWith(fontSize: 13, color: c.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A group of the editor's fields on a card.
class MedicineGroup extends StatelessWidget {
  const MedicineGroup({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.hairline.withValues(alpha: .9)),
        boxShadow: homeShadow(c),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                NLIconTile(icon, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: context.nlType.label.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                ),
              ],
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

IconData medicineSettingIcon(MedicationSetting s) => switch (s) {
  MedicationSetting.current => Icons.home_outlined,
  MedicationSetting.inHospital => Icons.local_hospital_outlined,
  MedicationSetting.icu => Icons.monitor_heart_outlined,
  MedicationSetting.discharge => Icons.logout_rounded,
};

/// One of the settings, as a tile in a grid.
class MedicineSettingTile extends StatelessWidget {
  const MedicineSettingTile({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final radius = BorderRadius.circular(13);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: NewLookMetrics.reduceMotion(context)
              ? Duration.zero
              : NewLookMetrics.tap,
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? c.primary
                : c.isDark
                ? c.text.withValues(alpha: .06)
                : c.background,
            borderRadius: radius,
            border: Border.all(color: selected ? c.primary : c.border),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: selected ? c.onPrimary : c.accent),
              const SizedBox(width: 8),
              Expanded(
                child: NLOwnText(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.nlType.small.copyWith(
                    fontSize: 13,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    color: selected ? c.onPrimary : c.text,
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

/// A day of a medicine: one that has passed or today, and with [from] not
/// before it.
Future<DateTime?> showMedicineDatePicker(
  BuildContext context, {
  required DateTime initial,
  DateTime? from,
}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime within(DateTime day, DateTime first) => day.isBefore(first)
      ? first
      : day.isAfter(today)
      ? today
      : day;
  final oldest = DateTime(now.year - 30);
  final first = from == null
      ? initial.isBefore(oldest)
            ? initial
            : oldest
      : within(from, DateTime(1900));
  return showNLDatePicker(
    context: context,
    initialDate: within(initial, first),
    firstDate: first,
    lastDate: today,
  );
}

/// A date to pick, drawn like the other fields.
class MedicineDateBox extends StatelessWidget {
  const MedicineDateBox({
    super.key,
    required this.label,
    required this.onTap,
    this.value,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final radius = BorderRadius.circular(12);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: c.background,
            borderRadius: radius,
            border: Border.all(color: c.border),
          ),
          child: Row(
            children: [
              Icon(Icons.event_rounded, size: 18, color: c.accent),
              const SizedBox(width: 8),
              Expanded(
                child: value == null
                    ? Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.small.copyWith(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: c.muted,
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.small.copyWith(
                              fontSize: 11,
                              height: 1.2,
                              color: c.muted,
                            ),
                          ),
                          Text(
                            value!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.small.copyWith(
                              fontSize: 13.5,
                              height: 1.3,
                              fontWeight: FontWeight.w600,
                              color: c.text,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
