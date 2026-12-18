import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../../v4_patient_api/patient_api_exception.dart';

/// A tappable row with a radio or check mark, a title and a detail line.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.detail,
    this.trailing,
    this.check = false,
  });

  final String title;
  final String? detail;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? trailing;

  /// A check mark (done) instead of a radio button (choice).
  final bool check;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final icon = check
        ? (selected
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded)
        : (selected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_unchecked_rounded);
    return Semantics(
      selected: selected,
      button: onTap != null,
      child: InkWell(
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: NewLookMetrics.minTap),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Row(
              children: [
                Icon(icon, color: selected ? c.info : c.muted),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: type.label.copyWith(color: c.text)),
                      if (detail != null)
                        Text(
                          detail!,
                          style: type.small.copyWith(color: c.muted),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A rounded sheet body with a title, used by the P2-F8 sheets.
Future<T?> showCentersSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: context.nl.surface,
  builder: (sheetContext) => Padding(
    padding: EdgeInsets.only(
      bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
    ),
    child: SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.85,
        ),
        child: builder(sheetContext),
      ),
    ),
  ),
);

/// Turns an API error into a short message.
String centersErrorText(BuildContext context, Object error) {
  final failure = error is PatientApiException ? error.failure : null;
  return switch (failure) {
    PatientApiFailure.offline => context.tr('Saving needs internet'),
    PatientApiFailure.forbidden => context.tr('You cannot do this'),
    _ => context.tr('Something went wrong. Try again.'),
  };
}
