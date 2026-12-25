import '../../../app/services/deep_link_handler.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import 'consultation_invite_api.dart';

/// What came of a consultation invitation opened with a signed-in account:
/// the consultation to open, or the server's words on why it can't.
typedef ConsultationInviteResult = ({int? consultationId, String? message});

abstract final class ConsultationInviteLink {
  /// Joins the consultation of the kept link and forgets the link, so it is
  /// used once. Null when there is none, or when the server can't be reached:
  /// the link is then kept for the next start.
  static Future<ConsultationInviteResult?> accept(
    ConsultationInviteApi api,
  ) async {
    final token = await DeepLinkHandler().getPendingInviteToken();
    if (token == null || token.isEmpty) return null;
    try {
      final id = await api.accept(token);
      await DeepLinkHandler().clearPendingInviteToken();
      return (consultationId: id, message: null);
    } on PatientApiException catch (e) {
      switch (e.failure) {
        case PatientApiFailure.notFound ||
            PatientApiFailure.forbidden ||
            PatientApiFailure.duplicate:
          await DeepLinkHandler().clearPendingInviteToken();
          return (consultationId: null, message: e.message);
        default:
          return null;
      }
    }
  }
}
