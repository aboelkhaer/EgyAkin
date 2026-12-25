import 'package:egy_akin/app/services/phone_notifications.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_research/data/research_me_api.dart';
import 'package:egy_akin/features/v4_research/presentation/certificate_card.dart';
import 'package:egy_akin/features/v4_research/presentation/contributor_opt_in_card.dart';
import 'package:egy_akin/features/v4_research/presentation/notification_settings_page.dart';
import 'package:egy_akin/features/v4_research/presentation/training_page.dart';
import 'package:egy_akin/features/v4_research/presentation/video/training_video.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

const _offline = PatientApiException(PatientApiFailure.offline);

final _training = Training.fromResponse({
  'data': {
    'key': 'first_case',
    'title': 'Before your first case',
    'video_url': 'https://youtu.be/abc123',
    'required_before_first_case': true,
    'active': true,
    'completed': false,
    'questions': [
      {
        'id': 1,
        'question': 'Where do you add a lab result?',
        'options': ['Labs', 'Notes'],
      },
      {
        'id': 2,
        'question': 'Is the patient name sent to the AI?',
        'options': ['Yes', 'No'],
      },
    ],
  },
})!;

class _Api implements ResearchMeApi {
  NotificationPreferences prefs = NotificationPreferences.fromResponse({
    'data': [
      {'category': 'community', 'push': true, 'email': false},
    ],
  });
  bool failSave = false;
  final saved = <String>[];

  CertificateStatus status = const CertificateStatus(completeCases: 7);
  bool failCertificates = false;
  bool failOptIn = false;
  final optIns = <bool>[];
  int requests = 0;

  Training? training_ = _training;
  bool failTraining = false;
  int trainingLoads = 0;
  final answers = <Map<String, int>>[];

  @override
  Future<NotificationPreferences> notificationPreferences() async => prefs;

  @override
  Future<void> setNotificationPreference(
    String category,
    String channel,
    bool enabled,
  ) async {
    if (failSave) throw _offline;
    saved.add('$category.$channel=$enabled');
  }

  @override
  Future<CertificateStatus> certificates() async {
    if (failCertificates) throw _offline;
    return status;
  }

  @override
  Future<Certificate?> requestCertificate() async {
    requests++;
    return Certificate.fromJson({
      'code': 'K7Q2M9X4TB',
      'period_from': '2026-01-01',
      'period_to': '2026-12-31',
      'cases': 12,
      'pdf_url': 'https://test.egyakin.com/c.pdf',
      'check_url': 'https://egyakin.com/certificates/K7Q2M9X4TB',
    });
  }

  @override
  Future<void> setPublicContributor(bool value) async {
    if (failOptIn) throw _offline;
    optIns.add(value);
  }

  @override
  Future<Training?> training(String key) async {
    trainingLoads++;
    if (failTraining) throw _offline;
    return training_;
  }

  @override
  Future<TrainingResult> answerTraining(
    String key,
    Map<String, int> answers,
  ) async {
    this.answers.add(answers);
    final passed = answers['1'] == 0 && answers['2'] == 1;
    return TrainingResult.fromResponse({
      'data': {
        'passed': passed,
        'score': passed ? 100 : 50,
        if (!passed) 'correct': {'1': 0, '2': 1},
      },
    });
  }
}

class _Phone extends PhoneNotifications {
  _Phone({this.off = true});

  bool off;
  int asked = 0;

  @override
  Future<bool> areOff() async => off;

  @override
  Future<void> turnOn() async => asked++;
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  await pumpDesktop(tester, NewLookTheme(child: child));
  await tester.pumpAndSettle();
}

void main() {
  test('preferences, certificate status and training parse', () {
    final map = NotificationPreferences.fromResponse({
      'data': {
        'weekly_digest': {'push': false, 'email': true},
      },
    });
    expect(map.isOn('weekly_digest', 'push'), isFalse);
    expect(map.isOn('weekly_digest', 'email'), isTrue);
    expect(map.isOn('achievements', 'push'), isTrue);

    final s = CertificateStatus.fromResponse({
      'data': {
        'certificates': [
          {'code': 'ABC', 'revoked_at': '2026-11-02T10:00:00Z'},
        ],
        'progress': {
          'complete_cases': 11,
          'required_cases': 10,
          'min_completeness': 80,
          'eligible': true,
        },
        'public_contributor': true,
      },
    });
    expect(s.latest?.isRevoked, isTrue);
    expect(s.eligible, isTrue);
    expect(s.publicContributor, isTrue);

    expect(_training.required, isTrue);
    expect(_training.questions, hasLength(2));
    expect(
      Training.fromResponse({
        'data': {'key': 'first_case', 'required_before_first_case': false},
      })!.required,
      isFalse,
    );
    expect(
      Training.fromResponse({
        'data': {
          'key': 'first_case',
          'required_before_first_case': true,
          'completed': true,
        },
      })!.required,
      isFalse,
    );
  });

  test('server preferences (P5-L7): one row per category', () {
    final p = NotificationPreferences.fromResponse({
      'value': true,
      'data': [
        {'category': 'data_queries', 'push': false, 'email': true},
        {'category': 'weekly_digest', 'push': true, 'email': false},
      ],
    });
    expect(p.isOn('data_queries', 'push'), isFalse);
    expect(p.isOn('data_queries', 'email'), isTrue);
    expect(p.isOn('weekly_digest', 'email'), isFalse);
    expect(p.isOn('community', 'push'), isTrue);
  });

  test('YouTube links use the privacy embed', () {
    const embed =
        'https://www.youtube-nocookie.com/embed/abc123'
        '?rel=0&modestbranding=1&playsinline=1&fs=1';
    expect(TrainingVideo.embedUrl('https://youtu.be/abc123'), embed);
    expect(
      TrainingVideo.embedUrl('https://www.youtube.com/watch?v=abc123&t=3'),
      embed,
    );
    expect(TrainingVideo.embedUrl('https://youtube.com/shorts/abc123'), embed);
    expect(
      TrainingVideo.embedUrl('https://egyakin.com/v.mp4'),
      'https://egyakin.com/v.mp4',
    );
  });

  testWidgets('notifications: saves on toggle, a failed save reverts', (
    tester,
  ) async {
    final api = _Api();
    await _pump(tester, NotificationSettingsPage(api: api));
    expect(find.byKey(const ValueKey('notifications-table')), findsOneWidget);
    Switch sw(String id) =>
        tester.widget<Switch>(find.byKey(ValueKey('notifications-$id')));
    expect(sw('community-email').value, isFalse);
    expect(sw('weekly_digest-push').value, isTrue);

    await tester.tap(
      find.byKey(const ValueKey('notifications-weekly_digest-push')),
    );
    await tester.pumpAndSettle();
    expect(api.saved, ['weekly_digest.push=false']);
    expect(sw('weekly_digest-push').value, isFalse);
    expect(find.byKey(const ValueKey('notifications-saved')), findsOneWidget);

    api.failSave = true;
    await tester.tap(
      find.byKey(const ValueKey('notifications-community-email')),
    );
    await tester.pumpAndSettle();
    expect(sw('community-email').value, isFalse);
    expect(find.byKey(const ValueKey('notifications-failed')), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('notifications: says when the phone has them off', (
    tester,
  ) async {
    final phone = _Phone();
    await _pump(tester, NotificationSettingsPage(api: _Api(), phone: phone));
    const notice = ValueKey('notifications-off-on-phone');
    expect(find.byKey(notice), findsOneWidget);
    // The switches stay: the e-mail ones still count.
    expect(find.byKey(const ValueKey('notifications-table')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('notifications-turn-on')));
    await tester.pumpAndSettle();
    expect(phone.asked, 1);
    expect(find.byKey(notice), findsOneWidget);

    // Switched on in the phone's settings, then back to the app.
    phone.off = false;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.byKey(notice), findsNothing);
  });

  testWidgets('notifications: no notice while the phone allows them', (
    tester,
  ) async {
    await _pump(
      tester,
      NotificationSettingsPage(api: _Api(), phone: _Phone(off: false)),
    );
    expect(
      find.byKey(const ValueKey('notifications-turn-on')),
      findsNothing,
    );
  });

  testWidgets('certificate: progress, request, download, share', (
    tester,
  ) async {
    final api = _Api();
    final events = <String>[];
    final opened = <String>[];
    final shared = <String>[];
    await _pump(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: CertificateCard(
            api: api,
            track: (e, _) => events.add(e),
            openUrl: opened.add,
            shareText: (t) async => shared.add(t),
          ),
        ),
      ),
    );
    expect(find.text('7 of 10 complete cases at 80%'), findsOneWidget);
    expect(find.byKey(const ValueKey('certificate-request')), findsNothing);

    api.status = const CertificateStatus(completeCases: 12, eligible: true);
    await _pump(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: CertificateCard(
            key: const ValueKey(2),
            api: api,
            track: (e, _) => events.add(e),
            openUrl: opened.add,
            shareText: (t) async => shared.add(t),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('certificate-request')));
    await tester.pumpAndSettle();
    expect(api.requests, 1);
    expect(find.byKey(const ValueKey('certificate-period')), findsOneWidget);
    expect(
      find.text('https://egyakin.com/certificates/K7Q2M9X4TB'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('certificate-download')));
    expect(opened, ['https://test.egyakin.com/c.pdf']);
    expect(events, contains('certificate_downloaded'));
    await tester.tap(find.byKey(const ValueKey('certificate-share')));
    await tester.pumpAndSettle();
    expect(shared, ['https://egyakin.com/certificates/K7Q2M9X4TB']);
    // The public name is chosen on "Who sees my profile".
    expect(find.byKey(const ValueKey('contributor-opt-in')), findsNothing);
  }, variant: desktopWidths);

  testWidgets('my name on the contributors page: saved at once, back if it '
      'fails', (tester) async {
    final api = _Api();
    await pumpDesktop(tester, Scaffold(body: ContributorOptInCard(api: api)));
    await tester.pumpAndSettle();
    final optIn = find.byKey(const ValueKey('contributor-opt-in'));
    expect(tester.widget<Switch>(optIn).value, isFalse);
    await tester.tap(optIn);
    await tester.pumpAndSettle();
    expect(api.optIns, [true]);
    expect(tester.widget<Switch>(optIn).value, isTrue);
    api.failOptIn = true;
    await tester.tap(optIn);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(optIn).value, isTrue);
  }, variant: desktopWidths);

  testWidgets('certificate: a new one can be asked for in a later period', (
    tester,
  ) async {
    final api = _Api()
      ..status = CertificateStatus(
        completeCases: 14,
        eligible: true,
        certificates: [
          Certificate.fromJson({
            'code': 'OLD2025',
            'period_from': '2025-01-01',
            'period_to': '2025-12-31',
          })!,
        ],
      );
    await pumpDesktop(
      tester,
      Scaffold(
        body: SingleChildScrollView(child: CertificateCard(api: api)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('certificate-period')), findsOneWidget);
    final request = find.byKey(const ValueKey('certificate-request'));
    await tester.tap(request);
    await tester.pumpAndSettle();
    expect(api.requests, 1);
    expect(request, findsNothing);
    expect(find.textContaining('2026'), findsWidgets);
  }, variant: desktopWidths);

  testWidgets('certificate: revoked is muted; hidden when it cannot load', (
    tester,
  ) async {
    final api = _Api()
      ..status = CertificateStatus(
        certificates: [
          Certificate(code: 'X', revokedAt: DateTime(2026, 11, 2)),
        ],
      );
    await _pump(tester, Scaffold(body: CertificateCard(api: api)));
    expect(find.byKey(const ValueKey('certificate-revoked')), findsOneWidget);
    expect(find.byKey(const ValueKey('certificate-download')), findsNothing);

    api.failCertificates = true;
    await _pump(
      tester,
      Scaffold(
        body: CertificateCard(key: const ValueKey(2), api: api),
      ),
    );
    expect(find.byKey(const ValueKey('certificate-card')), findsNothing);
  }, variant: desktopWidths);

  testWidgets('training: video, questions, right answers, retry, once', (
    tester,
  ) async {
    final api = _Api();
    final store = MemoryTrainingDoneStore();
    final events = <String, Map<String, Object>>{};
    Widget gate() => TrainingGate(
      key: UniqueKey(),
      api: api,
      doctorId: '9',
      store: store,
      track: (e, p) => events[e] = p,
      videoBuilder: (_) => const SizedBox(height: 90, child: Text('video')),
      child: const Scaffold(body: Text('add patient')),
    );
    await _pump(tester, gate());
    expect(find.text('add patient'), findsNothing);
    expect(find.byKey(const ValueKey('training-video')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('training-start-questions')));
    await tester.pumpAndSettle();

    final next = find.byKey(const ValueKey('training-next'));
    expect(tester.widget<NLPrimaryButton>(next).onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('training-option-1')));
    await tester.pump();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('training-question-1')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('training-option-1')));
    await tester.pump();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('training-not-passed')), findsOneWidget);
    expect(find.byKey(const ValueKey('training-right-1')), findsOneWidget);
    expect(find.text('Labs'), findsOneWidget);
    expect(events, isEmpty);

    await tester.tap(find.byKey(const ValueKey('training-retry')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('training-option-0')));
    await tester.pump();
    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('training-option-1')));
    await tester.pump();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(api.answers.last, {'1': 0, '2': 1});
    expect(events['training_completed'], {'score': 100});
    await tester.tap(find.byKey(const ValueKey('training-continue')));
    await tester.pumpAndSettle();
    expect(find.text('add patient'), findsOneWidget);

    // Shown once: the next case goes straight to Add patient.
    final loads = api.trainingLoads;
    await _pump(tester, gate());
    expect(find.text('add patient'), findsOneWidget);
    expect(api.trainingLoads, loads);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('training off, done or unreachable lets the doctor through', (
    tester,
  ) async {
    for (final api in [
      _Api()..training_ = null,
      _Api()..failTraining = true,
      _Api()
        ..training_ = Training.fromResponse({
          'data': {'key': 'first_case', 'completed': true},
        }),
    ]) {
      await _pump(
        tester,
        TrainingGate(
          key: UniqueKey(),
          api: api,
          doctorId: '9',
          store: MemoryTrainingDoneStore(),
          child: const Scaffold(body: Text('add patient')),
        ),
      );
      expect(find.text('add patient'), findsOneWidget);
    }
  }, variant: desktopWidths);

  testWidgets('403 on create: stale "done" cleared, training opened', (
    tester,
  ) async {
    final api = _Api();
    final store = MemoryTrainingDoneStore();
    await store.markDone('9', kFirstCaseTraining);
    await _pump(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            key: const ValueKey('save'),
            onPressed: () => openRequiredTraining(
              context,
              api: api,
              doctorId: '9',
              store: store,
              videoBuilder: (_) => const SizedBox(height: 90),
            ),
            child: const Text('save'),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('save')));
    await tester.pumpAndSettle();
    expect(store.isDone('9', kFirstCaseTraining), isFalse);
    expect(find.byKey(const ValueKey('training-video')), findsOneWidget);
  }, variant: desktopWidths);
}
