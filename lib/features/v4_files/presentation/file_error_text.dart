import '../../../exports.dart';
import '../../v4_patient_api/patient_api_exception.dart';

/// Why files or a recording did not go through, in words the doctor can act
/// on: the server's own reason when it gave one.
String fileErrorText(
  BuildContext context,
  Object error, {
  String fallback = 'Something went wrong. Try again.',
}) {
  if (error is! PatientApiException) return context.tr(fallback);
  if (error.code == PatientApiException.tooLarge) {
    return context.tr(
      'This is too large to send at once. Send less at a time.',
    );
  }
  return switch (error.failure) {
    PatientApiFailure.offline => context.tr(
      'No internet connection. Check your connection and try again.',
    ),
    PatientApiFailure.signedOut => context.tr(fallback),
    PatientApiFailure.failed => context.tr(fallback),
    PatientApiFailure.forbidden =>
      error.message ?? context.tr('You cannot do this'),
    _ => error.message ?? context.tr(fallback),
  };
}
