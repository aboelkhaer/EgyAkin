import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/theme/new_look/widgets/nl_own_text.dart';
import 'package:egy_akin/features/consultation/data/models/asked_doctor.dart';

import '../../../../exports.dart';

/// "Open" and "Closed" of a consultation. Its own words, because "Open" is a
/// verb on other screens and Arabic needs another word for it there.
String consultationStateText(BuildContext context, {required bool isOpen}) =>
    context.tr(isOpen ? 'consultation_open' : 'consultation_closed');

/// "Dr. Salma Fouad".
String askedDoctorName(BuildContext context, AskedDoctor doctor) =>
    '${context.tr('Dr.')} ${context.nameInLine(doctor.name)}';

/// "Asked: Dr. Salma, Dr. Omar · 1 of 2 answered", without the doctors who
/// were taken off. Empty when nobody is asked by name (e-mail invites only).
String askedDoctorsLine(BuildContext context, List<AskedDoctor> asked) {
  const shown = 3;
  final now = asked.where((d) => !d.isRemoved).toList();
  if (now.isEmpty) return '';
  final names = [
    for (final d in now.take(shown)) askedDoctorName(context, d),
    if (now.length > shown) '+${now.length - shown}',
  ].join(context.isRTL ? '، ' : ', ');
  final answered = now.where((d) => d.answered).length;
  final state = now.length == 1
      ? context.tr(answered == 1 ? 'Answered' : 'Waiting for the answer')
      : context
            .tr('asked_answered_count')
            .replaceAll('{n}', '$answered')
            .replaceAll('{total}', '${now.length}');
  return '${context.tr('Asked: {names}').replaceAll('{names}', names)} · $state';
}

/// "New answers: 2" on a row of the sent list; nothing when there is none.
class NewAnswersPill extends StatelessWidget {
  const NewAnswersPill({super.key, required this.count});

  final int? count;

  @override
  Widget build(BuildContext context) => (count ?? 0) < 1
      ? const SizedBox.shrink()
      : AppStatusPill(
          key: const ValueKey('new-answers'),
          label: context.tr('New answers: {n}').replaceAll('{n}', '$count'),
          tone: AppStatusTone.info,
        );
}

/// Every asked doctor once, with "Answered" or "Waiting" beside the name.
class AskedDoctorsList extends StatelessWidget {
  const AskedDoctorsList({super.key, required this.asked, this.onTap});

  final List<AskedDoctor> asked;

  /// Opens the profile of a doctor.
  final ValueChanged<AskedDoctor>? onTap;

  (String, AppStatusTone) _state(BuildContext context, AskedDoctor d) {
    if (d.answered) {
      final at = d.answeredAt;
      return (
        [
          context.tr('Answered'),
          if (at != null) context.nlDates('d MMM').format(at),
        ].join(' · '),
        AppStatusTone.success,
      );
    }
    if (d.isRemoved) {
      return (context.tr('No longer in the consultation'), AppStatusTone.neutral);
    }
    return (context.tr('Waiting'), AppStatusTone.warning);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      key: const ValueKey('asked-doctors'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final d in asked)
          InkWell(
            key: ValueKey('asked-doctor-${d.id}'),
            onTap: onTap == null ? null : () => onTap!(d),
            borderRadius: BorderRadius.circular(AppRadius.control),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  AppInitialsAvatar(name: d.name, image: d.image, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      askedDoctorName(context, d),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.table.copyWith(
                        color: t.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Builder(
                    builder: (context) {
                      final (label, tone) = _state(context, d);
                      return AppStatusPill(label: label, tone: tone);
                    },
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
