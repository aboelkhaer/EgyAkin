import '../../../../exports.dart';

enum ConsultationStatusFilter { all, open, closed }

/// The search and the Open / Closed filter over the loaded consultations,
/// the same on a phone and on desktop. The search looks at the patient, the
/// doctor who asked, the doctors asked and the question.
List<GetCurrentDoctorConsultationModelResponse> filterConsultations(
  List<GetCurrentDoctorConsultationModelResponse> source, {
  required ConsultationStatusFilter status,
  required String query,
}) {
  final q = query.trim().toLowerCase();
  return source.where((c) {
    final open = c.isOpen ?? false;
    if (status == ConsultationStatusFilter.open && !open) return false;
    if (status == ConsultationStatusFilter.closed && open) return false;
    if (q.isEmpty) return true;
    return [
      c.patientName,
      [c.doctorFirstName, c.doctorLastName].nonNulls.join(' '),
      c.consultMessage,
      for (final d in c.asked ?? const []) d.name,
    ].any((v) => (v ?? '').toLowerCase().contains(q));
  }).toList();
}
