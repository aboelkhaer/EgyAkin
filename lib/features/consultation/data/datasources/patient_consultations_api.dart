import 'package:dio/dio.dart';

import '../../../../app/constants/api_end_point.dart';
import '../../../../app/services/dio_factory.dart';
import '../../../v4_patient_api/patient_api_exception.dart';
import '../models/asked_doctor.dart';

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

DateTime? _date(dynamic v) =>
    v == null ? null : DateTime.tryParse('$v')?.toLocal();

/// What one doctor answered.
class ConsultationAnswer {
  const ConsultationAnswer({required this.doctor, required this.text, this.at});

  final String doctor;
  final String text;
  final DateTime? at;

  static ConsultationAnswer? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final doctor = _str(raw['doctor']);
    final text = _str(raw['text']);
    if (doctor == null || text == null) return null;
    return ConsultationAnswer(doctor: doctor, text: text, at: _date(raw['at']));
  }
}

/// A question about the patient, as the patient's file shows it.
class PatientConsultation {
  const PatientConsultation({
    required this.id,
    required this.question,
    this.askedById,
    this.askedByName,
    this.isOpen = true,
    this.createdAt,
    this.asked = const [],
    this.answers = const [],
    this.newAnswers = 0,
    this.canReply = false,
  });

  final String id;
  final String question;
  final String? askedById;
  final String? askedByName;
  final bool isOpen;
  final DateTime? createdAt;
  final List<AskedDoctor> asked;
  final List<ConsultationAnswer> answers;
  final int newAnswers;

  /// The signed-in doctor is asked and the consultation is open.
  final bool canReply;

  static PatientConsultation? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    if (id == null) return null;
    final by = raw['asked_by'];
    final answers = raw['answers'];
    return PatientConsultation(
      id: id,
      question: _str(raw['question']) ?? '',
      askedById: by is Map ? _str(by['id']) : null,
      askedByName: by is Map ? _str(by['name']) : null,
      isOpen: raw['is_open'] != false,
      createdAt: _date(raw['created_at']),
      asked: AskedDoctor.listFromJson(raw['asked']) ?? const [],
      answers: answers is List
          ? answers
                .map(ConsultationAnswer.fromJson)
                .whereType<ConsultationAnswer>()
                .toList()
          : const [],
      newAnswers: raw['new_answers'] is num
          ? (raw['new_answers'] as num).round()
          : 0,
      canReply: raw['can_reply'] == true,
    );
  }

  static List<PatientConsultation> listFromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    return data is List
        ? data
              .map(fromJson)
              .whereType<PatientConsultation>()
              .toList(growable: false)
        : const [];
  }
}

/// The consultations of one patient, for the patient's file.
abstract class PatientConsultationsApi {
  Future<List<PatientConsultation>> ofPatient(String patientId);
}

class DioPatientConsultationsApi implements PatientConsultationsApi {
  DioPatientConsultationsApi(this._dioFactory);

  final DioFactory _dioFactory;

  @override
  Future<List<PatientConsultation>> ofPatient(String patientId) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.get<dynamic>(
        '${ApiEndPoint.baseUrl}/api/v4/patients/$patientId/consultations',
      );
      return PatientConsultation.listFromResponse(response.data);
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }
}
