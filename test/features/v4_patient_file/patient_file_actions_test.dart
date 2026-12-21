import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/patient_sections/data/models/make_mark_patient_model_response.dart';
import 'package:egy_akin/features/patient_sections/data/models/make_unmark_patient_model_response.dart';
import 'package:egy_akin/features/patient_sections/domain/usecases/make_mark_patient_usecase.dart';
import 'package:egy_akin/features/patient_sections/domain/usecases/make_unmark_patient_usecase.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:egy_akin/features/v4_patient_file/data/patient_file_repository.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_summary.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/patient_file_actions.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/v4_patient_file_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

Map<String, dynamic> _overview({
  bool owner = true,
  bool marked = false,
  bool open = true,
}) {
  final body =
      jsonDecode(
            File(
              'test/fixtures/api/v4/contract/patient-overview-owner.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  final data = body['data'] as Map<String, dynamic>;
  data['is_owner'] = owner;
  data['is_marked'] = marked;
  data['permissions'] = {'edit': true, 'delete': owner};
  data['features'] = const <String, dynamic>{};
  if (!open) {
    for (final e in data['episodes'] as List) {
      (e as Map)['status'] = 'submitted';
    }
  }
  return body;
}

class _Repo implements PatientFileRepository {
  _Repo(this.body);
  final Map<String, dynamic> body;

  @override
  Future<PatientOverview> overview(String patientId) async =>
      PatientOverview.fromResponse(body);
  @override
  Future<List<JourneyItem>> journey(String patientId) async => const [];
  @override
  Future<PatientSummary> summary(String patientId) async =>
      throw Exception('no summary');
  @override
  Future<List<PatientFileItem>> files(String patientId) async => const [];
}

class _Api implements PatientApiV4 {
  final deleted = <String>[];

  @override
  Future<void> deletePatient(String patientId) async => deleted.add(patientId);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Mark implements MakeMarkPatientUsecase {
  final calls = <String>[];
  Failure? failure;

  @override
  Future<Either<Failure, MakeMarkPatientModelResponse>> execute(
    String patientId,
  ) async {
    calls.add(patientId);
    final f = failure;
    return f != null ? Left(f) : const Right(MakeMarkPatientModelResponse());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Unmark implements MakeUnMarkPatientUsecase {
  final calls = <String>[];

  @override
  Future<Either<Failure, MakeUnMarkPatientModelResponse>> execute(
    String patientId,
  ) async {
    calls.add(patientId);
    return const Right(MakeUnMarkPatientModelResponse());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

PatientFileViewer _viewer({String role = 'User', int points = 0}) =>
    PatientFileViewer(
      doctor: const DoctorModel(id: 101),
      home: HomeModelResponse(role: role),
      role: role,
      points: points,
    );

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  setUp(
    () => PermissionHelper.setGrantedForTest({
      AppPermissions.markPatient,
      AppPermissions.unmarkPatient,
      AppPermissions.deletePatient,
    }),
  );
  tearDown(() => PermissionHelper.setGrantedForTest(const {}));

  Future<void> pump(
    WidgetTester tester,
    Map<String, dynamic> body, {
    PatientFileViewer? viewer,
    PatientMarker? marker,
    _Api? api,
  }) async {
    await pumpDesktop(
      tester,
      V4PatientFilePage(
        patientId: '45',
        repository: _Repo(body),
        api: api ?? _Api(),
        openSections: () {},
        viewer: viewer,
        marker: marker,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the owner sees every action and an empty discussion', (
    tester,
  ) async {
    await pump(tester, _overview(), viewer: _viewer());
    expect(tester.takeException(), isNull);
    for (final k in [
      'patient-action-ask-doctor',
      'patient-action-ask-ai',
      'patient-action-case-chat',
      'patient-action-mark',
      'patient-action-more',
      'overview-discussion',
    ]) {
      expect(_key(k), findsOneWidget, reason: k);
    }
    expect(find.text('No comments yet. Start the discussion.'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('a care-team doctor has case chat and mark, not consult or '
      'delete; an admin may consult', (tester) async {
    await pump(tester, _overview(owner: false), viewer: _viewer());
    expect(_key('patient-action-case-chat'), findsOneWidget);
    expect(_key('patient-action-mark'), findsOneWidget);
    expect(_key('patient-action-ask-doctor'), findsNothing);
    expect(_key('patient-action-ask-ai'), findsNothing);
    expect(_key('patient-action-more'), findsNothing);

    final o = PatientOverview.fromResponse(_overview(owner: false));
    expect(_viewer(role: 'Admin').canConsult(o), isTrue);
  }, variant: desktopWidths);

  test('a submitted case is deleted only with 200 points', () {
    final o = PatientOverview.fromResponse(_overview(open: false));
    expect(_viewer(points: 199).canDelete(o), isFalse);
    expect(_viewer(points: 200).canDelete(o), isTrue);
    final open = PatientOverview.fromResponse(_overview());
    expect(_viewer().canDelete(open), isTrue);
  });

  testWidgets('mark toggles, and goes back when the server refuses', (
    tester,
  ) async {
    final mark = _Mark();
    final unmark = _Unmark();
    await pump(
      tester,
      _overview(marked: true),
      viewer: _viewer(),
      marker: PatientMarker(mark: mark, unmark: unmark),
    );
    expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
    await tester.tap(_key('patient-action-mark'));
    await tester.pumpAndSettle();
    expect(unmark.calls, ['45']);
    expect(find.byIcon(Icons.bookmark_border_rounded), findsOneWidget);

    mark.failure = Failure(0, 'Not allowed');
    await tester.tap(_key('patient-action-mark'));
    await tester.pumpAndSettle();
    expect(mark.calls, ['45']);
    expect(find.byIcon(Icons.bookmark_border_rounded), findsOneWidget);
    expect(find.text('Not allowed'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('delete asks first', (tester) async {
    final api = _Api();
    await pump(tester, _overview(), viewer: _viewer(), api: api);
    await tester.tap(_key('patient-action-more'));
    await tester.pumpAndSettle();
    await tester.tap(_key('patient-action-delete'));
    await tester.pumpAndSettle();
    expect(api.deleted, isEmpty);
    await tester.tap(find.text(AppStrings.delete).last);
    await tester.pumpAndSettle();
    expect(api.deleted, ['45']);
  }, variant: desktopWidths);
}
