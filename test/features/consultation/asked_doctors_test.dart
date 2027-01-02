import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/consultation/data/datasources/patient_consultations_api.dart';
import 'package:egy_akin/features/consultation/data/models/asked_doctor.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/asked_doctors.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/consultation_filter.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/patient_consultations_card.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

/// As `GET v4/patients/{id}/consultations` answers.
const _body = {
  'value': true,
  'data': [
    {
      'id': 9,
      'question': 'Is it time to start dialysis?',
      'is_open': true,
      'created_at': '2026-12-20T09:00:00Z',
      'asked_by': {'id': 3, 'name': 'Karim Nabil'},
      'asked': [
        {
          'id': 4,
          'name': 'Salma Fouad',
          'status': 'answered',
          'answered_at': '2026-12-21T10:00:00Z',
          'is_removed': false,
        },
        {'id': 5, 'name': 'Omar Khaled', 'status': 'waiting'},
      ],
      'answers': [
        {
          'doctor': 'Salma Fouad',
          'text': 'Yes, today.',
          'at': '2026-12-21T10:00:00Z',
        },
      ],
      'new_answers': 1,
      'can_reply': false,
    },
    {
      'id': 8,
      'question': 'Which antibiotic?',
      'is_open': false,
      'asked': [],
      'answers': [],
      'can_reply': true,
    },
    {'id': 7, 'question': 'An older question', 'is_open': false},
    {'question': 'no id: skipped'},
  ],
};

class _Api implements PatientConsultationsApi {
  _Api({this.empty = false, this.fail = false});

  final bool empty;
  final bool fail;
  int reads = 0;

  @override
  Future<List<PatientConsultation>> ofPatient(String patientId) async {
    reads++;
    if (fail) throw Exception('offline');
    return empty ? const [] : PatientConsultation.listFromResponse(_body);
  }
}

void main() {
  testWidgets('an asked doctor shows with their photo', (tester) async {
    const photo = 'https://test.example/storage/profile_images/salma.jpg';
    final asked = AskedDoctor.listFromJson([
      {'id': 4, 'name': 'Salma Fouad', 'image': photo},
      {'id': 5, 'name': 'Omar Khaled'},
    ])!;
    expect(AskedDoctor.fromJson(asked.first.toJson())!.image, photo);
    await pumpDesktop(
      tester,
      NewLookTheme(child: Scaffold(body: AskedDoctorsList(asked: asked))),
    );
    await tester.pumpAndSettle();
    final shown = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(shown.imageUrl, photo);
    expect(find.text('OK'), findsOneWidget);
  }, variant: desktopWidths);

  GetCurrentDoctorConsultationModelResponse consultation(
    String patient, {
    bool open = true,
    List<AskedDoctor> asked = const [],
  }) => GetCurrentDoctorConsultationModelResponse(
    id: patient,
    patientName: patient,
    doctorFirstName: 'Karim',
    doctorLastName: 'Nabil',
    consultMessage: 'About potassium',
    isOpen: open,
    asked: asked,
  );

  test('search looks at the asked doctors too, and the filter at the state', () {
    final list = [
      consultation(
        'Mona Adel',
        asked: const [AskedDoctor(id: '4', name: 'Salma Fouad')],
      ),
      consultation('Ahmed Samir', open: false),
    ];
    List<String?> found(String query, [ConsultationStatusFilter? status]) => [
      for (final c in filterConsultations(
        list,
        status: status ?? ConsultationStatusFilter.all,
        query: query,
      ))
        c.patientName,
    ];
    expect(found(''), ['Mona Adel', 'Ahmed Samir']);
    expect(found('salma'), ['Mona Adel']);
    expect(found('karim nabil'), hasLength(2));
    expect(found('', ConsultationStatusFilter.closed), ['Ahmed Samir']);
    expect(found('mona', ConsultationStatusFilter.closed), isEmpty);
  });

  testWidgets('the line names who was asked and how many answered', (
    tester,
  ) async {
    late BuildContext context;
    await pumpDesktop(
      tester,
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox.shrink();
        },
      ),
    );
    AskedDoctor doctor(String name, {bool answered = false, bool out = false}) =>
        AskedDoctor(id: name, name: name, answered: answered, isRemoved: out);
    expect(askedDoctorsLine(context, const []), '');
    expect(
      askedDoctorsLine(context, [doctor('Salma')]),
      'Asked: Dr. Salma · Waiting for the answer',
    );
    // One taken off is not waited for.
    expect(
      askedDoctorsLine(context, [
        doctor('Salma', answered: true),
        doctor('Omar', out: true),
      ]),
      'Asked: Dr. Salma · Answered',
    );
    expect(
      askedDoctorsLine(context, [
        for (final n in ['A', 'B', 'C', 'D']) doctor(n),
      ]),
      startsWith('Asked: Dr. A, Dr. B, Dr. C, +1 · '),
    );
  }, variant: desktopWidths);

  testWidgets('the file lists its consultations and reads them again after '
      'one was open', (tester) async {
    final api = _Api();
    final opened = <String>[];
    await pumpDesktop(
      tester,
      NewLookTheme(
        isDark: false,
        child: Scaffold(
          body: SingleChildScrollView(
            child: PatientConsultationsCard(
              api: api,
              patientId: '1',
              onOpen: (c) async => opened.add(c.id),
              onAsk: () => opened.add('ask'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Consultations (3)'), findsOneWidget);
    expect(find.text('Is it time to start dialysis?'), findsOneWidget);
    expect(find.text('Yes, today.'), findsOneWidget);
    expect(find.byKey(const ValueKey('new-answers')), findsOneWidget);
    expect(find.text('An older question'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('consultations-show-all')));
    await tester.pumpAndSettle();
    expect(find.text('An older question'), findsOneWidget);

    // Asked and open to the doctor: the answer is one press away.
    expect(
      find.byKey(const ValueKey('patient-consultation-reply-9')),
      findsNothing,
    );
    final reply = find.byKey(const ValueKey('patient-consultation-reply-8'));
    await tester.ensureVisible(reply);
    await tester.tap(reply);
    await tester.pumpAndSettle();
    expect(opened, ['8']);
    expect(api.reads, 2);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('no consultations, or no answer from the server: no card', (
    tester,
  ) async {
    for (final api in [_Api(empty: true), _Api(fail: true)]) {
      await pumpDesktop(
        tester,
        NewLookTheme(
          isDark: false,
          child: PatientConsultationsCard(
            key: UniqueKey(),
            api: api,
            patientId: '1',
            onOpen: (_) async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('overview-consultations')),
        findsNothing,
      );
    }
  }, variant: desktopWidths);
}
