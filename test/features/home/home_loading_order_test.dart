import 'dart:convert';
import 'dart:io' show Directory;

import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records the calls in order and answers when the test says so.
class _Repository implements HomeRepository {
  final calls = <String>[];
  final me = Completer<Either<Failure, UserMeResponse>>();
  final home = Completer<Either<Failure, HomeModelResponse>>();

  @override
  Future<Either<Failure, UserMeResponse>> getUserMe() {
    calls.add('me');
    return me.future;
  }

  @override
  Future<Either<Failure, HomeModelResponse>> getHome() {
    calls.add('home');
    return home.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Unused implements SignOutUsecase {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

final _failed = Failure(ResponseCode.internalServerError, 'down');

Future<HomeCubit> _cubit(_Repository repository, String userType) async {
  SharedPreferences.setMockInitialValues({
    'permissions': '"[\\"access-home\\"]"',
  });
  await sl.reset();
  addTearDown(sl.reset);
  final preferences = AppPreferences(await SharedPreferences.getInstance());
  sl.registerSingleton<AppPreferences>(preferences);
  await preferences.setData(
    AppLocalStrings.doctorData,
    jsonEncode(DoctorModel(id: 1, userType: userType).toJson()),
  );
  final cubit = HomeCubit(
    GetHomeUsecase(repository),
    UploadSyndicateCardUsecase(repository),
    _Unused(),
    GetRolePermissionsUsecase(repository),
    GetUserMeUsecase(repository),
  );
  cubit.currentDoctorModel = DoctorModel(id: 1, userType: userType);
  return cubit;
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 50));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The doctor's picture is looked for among the phone's files.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => Directory.systemTemp.path,
      );

  test('a doctor: account and dashboard are asked side by side', () async {
    final repository = _Repository();
    final cubit = await _cubit(repository, 'medical_statistics');
    final done = cubit.getHome();
    await _settle();
    expect(repository.calls, unorderedEquals(['me', 'home']));

    // The dashboard came first: it waits for the account.
    repository.home.complete(
      const Right(HomeModelResponse(value: true, scoreValue: '12')),
    );
    await _settle();
    expect(cubit.doctorScore, isNot('12'));
    repository.me.complete(
      const Right(
        UserMeResponse(
          value: true,
          scoreValue: '10',
          userType: 'medical_statistics',
        ),
      ),
    );
    await done;
    expect(cubit.doctorScore, '12');
    expect(repository.calls, hasLength(2));
  });

  test('a normal user never asks for the dashboard', () async {
    final repository = _Repository();
    final cubit = await _cubit(repository, 'normal');
    repository.me.complete(
      const Right(UserMeResponse(value: true, userType: 'normal')),
    );
    await cubit.getHome();
    expect(repository.calls, ['me']);
  });

  test(
    'the server says it is a normal user now: the dashboard is dropped',
    () async {
      final repository = _Repository();
      final cubit = await _cubit(repository, 'medical_statistics');
      repository.me.complete(
        const Right(UserMeResponse(value: true, userType: 'normal')),
      );
      await cubit.getHome();
      expect(cubit.hideClinicalTabs, isTrue);
      // A late failure is nobody's concern.
      repository.home.completeError(StateError('late'));
      await _settle();
    },
  );

  test('account fails, dashboard answers: the screen still opens', () async {
    final repository = _Repository();
    final cubit = await _cubit(repository, 'medical_statistics');
    repository.me.complete(Left(_failed));
    repository.home.complete(
      const Right(HomeModelResponse(value: true, scoreValue: '12')),
    );
    await cubit.getHome();
    expect(cubit.doctorScore, '12');
  });

  test('coming back within a minute does not ask for the account', () async {
    final repository = _Repository();
    final cubit = await _cubit(repository, 'medical_statistics');
    final first = cubit.refreshAccountOnReturn();
    await _settle();
    // While one is on its way there is no second.
    await cubit.refreshAccountOnReturn();
    repository.me.complete(
      const Right(
        UserMeResponse(value: true, userType: 'medical_statistics'),
      ),
    );
    await first;
    await cubit.refreshAccountOnReturn();
    expect(repository.calls, ['me']);
    // A change the doctor just made is read at once.
    await cubit.refreshAccountState();
    expect(repository.calls, ['me', 'me']);
  });

  test('Home that never loaded says so, and never shows zeros', () async {
    final repository = _Repository();
    final cubit = await _cubit(repository, 'medical_statistics');
    final done = cubit.getHome();
    repository.me.complete(const Right(UserMeResponse(value: true)));
    repository.home.complete(
      Left(Failure(429, 'Too many tries. Wait a minute, then try again.')),
    );
    await done;
    expect(cubit.homeProblem, contains('Wait a minute'));
    expect(cubit.accountUnknown, isFalse);
  });

  test('an account that could not be read is not called unverified', () async {
    final repository = _Repository();
    final cubit = await _cubit(repository, 'medical_statistics');
    final done = cubit.getHome();
    repository.me.complete(Left(_failed));
    repository.home.complete(
      const Right(HomeModelResponse(value: true, doctorPatientCount: '12')),
    );
    await done;
    expect(cubit.homeProblem, isNull);
    expect(cubit.accountUnknown, isTrue);
    expect(cubit.homeDataModel.doctorPatientCount, '12');
  });
}
