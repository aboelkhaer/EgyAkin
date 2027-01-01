import 'package:dartz/dartz.dart';
import 'package:egy_akin/app/services/patient_version_at_start.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Settings extends Fake implements GetAppSettingsUsecase {
  Either<Failure, GetAppSettingsModelResponse> answer = Left(Failure(0, 'off'));
  int asked = 0;

  @override
  Future<Either<Failure, GetAppSettingsModelResponse>> execute(NoParams _) async {
    asked++;
    return answer;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('no settings at start: the last screens, asked again once', () async {
    SharedPreferences.setMockInitialValues({});
    await sl.reset();
    addTearDown(sl.reset);
    final settings = _Settings();
    sl.registerSingleton<GetAppSettingsUsecase>(settings);

    await PatientVersionAtStart.answered(4);
    expect(PatientApiSwitch.useV4, isTrue);
    // Nothing to ask when the start could.
    expect(await PatientVersionAtStart.askAgain(), isFalse);
    expect(settings.asked, 0);

    PatientApiSwitch.apply(3);
    await PatientVersionAtStart.failed();
    expect(PatientApiSwitch.useV4, isTrue);

    expect(await PatientVersionAtStart.askAgain(), isFalse);
    settings.answer = const Right(GetAppSettingsModelResponse(patientApiVersion: 3));
    expect(await PatientVersionAtStart.askAgain(), isTrue);
    expect(PatientApiSwitch.useV4, isFalse);
    expect(await PatientVersionAtStart.askAgain(), isFalse);
    expect(settings.asked, 2);
  });
}
