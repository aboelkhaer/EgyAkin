import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../../v4_patient_api/patient_api_exception.dart';

/// A tappable row with a radio button or a check box, a title and a detail line.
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

  /// A check box (any number of them, or done) instead of a radio button.
  final bool check;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return NLOptionRow(
      selected: selected,
      onTap: onTap,
      multiple: check,
      // Done already: nothing to tick.
      mark: check && selected && onTap == null
          ? Icon(Icons.check_circle_rounded, color: context.nlSelected.line)
          : null,
      trailing: trailing,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: type.label.copyWith(color: c.text)),
          if (detail != null)
            Text(detail!, style: type.small.copyWith(color: c.muted)),
        ],
      ),
    );
  }
}

/// A rounded sheet body with a title, used by the v4 sheets: a bottom
/// sheet on phones, a window on desktop.
Future<T?> showCentersSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool titleBesideClose = false,
}) => showNLSheet<T>(
  context,
  titleBesideClose: titleBesideClose,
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
    PatientApiFailure.throttled =>
      context.tr('Too many tries. Wait a minute, then try again.'),
    // What the server found wrong, in the doctor's language.
    PatientApiFailure.invalid || PatientApiFailure.duplicate
        when (error as PatientApiException).message != null =>
      error.message!,
    _ => context.tr('Something went wrong. Try again.'),
  };
}
