import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../../exports.dart';

/// "I follow patients" or "Community only", each a card with its icon and
/// one line on what it opens. Nothing is chosen for the person.
class NLAccountTypeChoice extends StatelessWidget {
  const NLAccountTypeChoice({
    super.key,
    required this.doctorLabel,
    required this.memberLabel,
    required this.isDoctor,
    required this.onSelect,
  });

  final String doctorLabel;
  final String memberLabel;

  /// Null until one is picked.
  final bool? isDoctor;
  final ValueChanged<bool> onSelect;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      _card(
        context,
        key: const ValueKey('nl-account-type-doctor'),
        icon: Icons.medical_information_outlined,
        title: doctorLabel,
        line: context.tr(
          'Patient files, registries and consultations. You will need your syndicate card.',
        ),
        selected: isDoctor == true,
        onTap: () => onSelect(true),
      ),
      const SizedBox(height: 10),
      _card(
        context,
        key: const ValueKey('nl-account-type-member'),
        icon: Icons.forum_outlined,
        title: memberLabel,
        line: context.tr(
          'Read and take part in the community, the challenge and the calculators.',
        ),
        selected: isDoctor == false,
        onTap: () => onSelect(false),
      ),
    ],
  );

  Widget _card(
    BuildContext context, {
    required Key key,
    required IconData icon,
    required String title,
    required String line,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final c = context.nl;
    final type = context.nlType;
    final radius = BorderRadius.circular(NewLookMetrics.cardRadius);
    return Material(
      color: selected ? c.segmentTrack : c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? c.accent : c.hairline,
          width: selected ? 1.6 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: NLOptionRow(
          key: key,
          selected: selected,
          onTap: onTap,
          trailing: NLRadioMark(selected: selected),
          mark: Icon(icon, size: 26, color: selected ? c.accent : c.muted),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: type.label.copyWith(color: c.text)),
              const SizedBox(height: 2),
              Text(line, style: type.small.copyWith(color: c.muted)),
            ],
          ),
        ),
      ),
    );
  }
}
