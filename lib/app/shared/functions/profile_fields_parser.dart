import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';

List<RegistrationFieldModel>? profileFieldsFromJson(Object? json) {
  if (json is! List) return null;
  final out = <RegistrationFieldModel>[];
  for (final row in json) {
    if (row is Map<String, dynamic>) {
      out.add(RegistrationFieldModel.fromJson(row));
    } else if (row is Map) {
      out.add(RegistrationFieldModel.fromJson(Map<String, dynamic>.from(row)));
    }
  }
  return out;
}
