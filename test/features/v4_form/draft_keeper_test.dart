import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/constants/local_storage_key.dart';
import 'package:egy_akin/app/services/doctor_leftovers.dart';
import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/draft_keeper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/services/session_vault_test.dart' show FakeSecretStore;

PatientForm _form() => PatientForm.fromResponse(
  jsonDecode(
    File('test/fixtures/api/v4/contract/patient-form.json').readAsStringSync(),
  ),
);

/// Question 71 is the episode's own, in section 6.
const _q = '71';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeSecretStore store;
  late KeptDrafts drafts;
  late DateTime now;
  int? doctor;

  /// What the server has for question 71 instead of the fixture's answer.
  FormAnswer? onServer;
  bool formFails = false;

  Future<(DataTabCubit, DraftKeeper)> open({AnswersSaver? save}) async {
    final cubit = DataTabCubit(
      loadForm: (_) async {
        if (formFails) throw Exception('offline');
        final form = _form();
        return onServer == null ? form : form.withAnswers({_q: onServer});
      },
      saveAnswers: save ?? (_) async => throw Exception('offline'),
      episodes: const [DataEpisode(id: '7', name: 'AKI')],
    );
    final keeper = DraftKeeper(cubit: cubit, slot: drafts.slot('file:12'));
    await cubit.load();
    await pumpEventQueue();
    return (cubit, keeper);
  }

  /// The app is killed, or its page goes without the doctor being asked.
  Future<void> lose((DataTabCubit, DraftKeeper) file) async {
    file.$2.dispose();
    await file.$1.close();
    await pumpEventQueue();
  }

  setUp(() {
    store = FakeSecretStore();
    now = DateTime(2026, 12, 23, 10);
    doctor = 5;
    onServer = null;
    formFails = false;
    drafts = KeptDrafts(
      store: store,
      doctorId: () async => doctor,
      now: () => now,
    );
  });

  test('unsaved answers are back when the file opens again', () async {
    final first = await open();
    first.$1.setAnswer(
      '7',
      _q,
      const FormAnswer(value: '2.4', unit: 'mg/dL', source: 'manual'),
    );
    await lose(first);
    expect(store.values.keys, ['5|file:12']);

    final (cubit, keeper) = await open();
    final back = cubit.state.drafts['7']![_q]!;
    expect((back.value, back.unit, back.source), ('2.4', 'mg/dL', 'manual'));
    final put = keeper.putBack.value!;
    expect((put.count, put.changed), (1, 0));
    expect(put.places.single.questionId, _q);
    expect(cubit.hasUnsaved, isTrue);

    keeper.undoPutBack();
    await pumpEventQueue();
    expect(cubit.state.drafts['7'], isEmpty);
    await keeper.flush();
    expect(store.values, isEmpty);
  });

  test('every kind of answer comes back as it was', () {
    for (final answer in const [
      FormAnswer(value: ['a', 'b'], other: 'c', otherCodes: ['N17']),
      FormAnswer(state: 'unknown'),
      FormAnswer(
        value: [
          {'timestamp': '2026-12-01T10:00:00', 'value': '3'},
        ],
        readingUnits: [
          ReadingUnit(unit: '%', status: UnitStatus.unknown, undated: true),
        ],
      ),
      FormAnswer(
        value: 'x',
        carriedFromEpisodeId: '3',
        confirmed: false,
        autoCodes: [AutoCode(code: 'N17', questionId: '4', option: 'o')],
      ),
    ]) {
      final text = jsonEncode(answer.toJson());
      expect(jsonEncode(FormAnswer.fromJson(jsonDecode(text))!.toJson()), text);
    }
  });

  test('an answer changed on the server since is not covered', () async {
    final first = await open();
    first.$1.setAnswer('7', _q, const FormAnswer(value: '2.4'));
    await lose(first);
    onServer = const FormAnswer(value: '9.9');
    final (cubit, keeper) = await open();
    expect(cubit.state.drafts['7']?[_q], isNull);
    final put = keeper.putBack.value!;
    expect((put.count, put.changed), (0, 1));
    // The doctor can still read what was typed.
    expect(put.leftOut.single.question.id, _q);
    expect(put.leftOut.single.typed?.value, '2.4');
  });

  test('a very long answer does not stop the others from being kept', () async {
    final first = await open();
    first.$1.setAnswer('7', _q, const FormAnswer(value: '2.4'));
    final long = first.$1.state
        .formOf('7')!
        .allQuestions
        .firstWhere((q) => q.id != _q && q.type == 'string');
    first.$1.setAnswer(
      '7',
      long.id,
      FormAnswer(value: 'x' * KeptDrafts.maxLength),
    );
    await lose(first);
    final (cubit, _) = await open();
    expect(cubit.state.drafts['7']?.keys, [_q]);
  });

  test('an answer that was saved after all says nothing', () async {
    final first = await open();
    first.$1.setAnswer('7', _q, const FormAnswer(value: '2.4'));
    await lose(first);
    onServer = const FormAnswer(value: 2.4);
    final (cubit, keeper) = await open();
    expect(cubit.hasUnsaved, isFalse);
    expect(keeper.putBack.value, isNull);
    await keeper.flush();
    expect(store.values, isEmpty);
  });

  test('a save removes the copy', () async {
    final file = await open(save: (_) async => const AnswersSaveResult());
    file.$1.setAnswer('7', _q, const FormAnswer(value: '2.4'));
    await pumpEventQueue();
    await file.$2.flush();
    expect(store.values, hasLength(1));
    file.$1.discard('7', [_q]);
    await pumpEventQueue();
    await file.$2.flush();
    expect(store.values, isEmpty);
  });

  test('leaving without saving removes the copy', () async {
    final file = await open();
    file.$1.setAnswer('7', _q, const FormAnswer(value: '2.4'));
    await pumpEventQueue();
    await file.$2.flush();
    file.$2.forget();
    await lose(file);
    expect(store.values, isEmpty);
  });

  test('a form that does not load keeps its answers for later', () async {
    final first = await open();
    first.$1.setAnswer('7', _q, const FormAnswer(value: '2.4'));
    await lose(first);
    formFails = true;
    final second = await open();
    await lose(second);
    expect(store.values, hasLength(1));

    final third = await open();
    formFails = false;
    await third.$1.retry('7');
    await pumpEventQueue();
    expect(third.$1.state.drafts['7']?[_q]?.value, '2.4');
  });

  test('another doctor never gets them, and a week ends them', () async {
    final first = await open();
    first.$1.setAnswer('7', _q, const FormAnswer(value: '2.4'));
    await lose(first);
    doctor = 6;
    expect((await open()).$1.hasUnsaved, isFalse);
    doctor = 5;
    now = now.add(const Duration(days: 7));
    expect((await open()).$1.hasUnsaved, isFalse);
    expect(store.values, isEmpty);
  });

  test('the check at start drops old, foreign and extra ones', () async {
    String at(DateTime t) =>
        jsonEncode({'at': t.toIso8601String(), 'answers': {}});
    store.values.addAll({
      '5|file:old': at(now.subtract(const Duration(days: 8))),
      '6|file:1': at(now),
      '5|file:broken': 'x',
    });
    // Signed out by the server: the doctor may come back.
    doctor = null;
    await drafts.purge();
    expect(store.values.keys, ['6|file:1']);
    store.values.addAll({
      for (var i = 0; i < 25; i++)
        '5|file:$i': at(now.subtract(Duration(minutes: i))),
    });
    doctor = 5;
    await drafts.purge();
    expect(store.values.keys.toSet(), {
      for (var i = 0; i < KeptDrafts.maxFiles; i++) '5|file:$i',
    });
  });

  test('a file still open cannot write after a sign-out', () async {
    final file = await open();
    file.$1.setAnswer('7', _q, const FormAnswer(value: '2.4'));
    await pumpEventQueue();
    await drafts.clear();
    await lose(file);
    expect(store.values, isEmpty);
  });

  test('a store that fails loses nothing on screen', () async {
    store.readsFail = store.writesFail = store.deletesFail = true;
    final file = await open();
    file.$1.setAnswer('7', _q, const FormAnswer(value: '2.4'));
    await pumpEventQueue();
    await file.$2.flush();
    expect(file.$1.state.drafts['7']![_q]!.value, '2.4');
    await lose(file);
  });

  test('a new doctor on the device clears the last one\'s things', () async {
    SharedPreferences.setMockInitialValues({
      AppLocalStrings.gfrCalculatorHistory: '[]',
      'v4_ai_draft_12': '3',
    });
    final settings = await SharedPreferences.getInstance();
    GetIt.instance.registerSingleton<KeptDrafts>(drafts);
    addTearDown(GetIt.instance.reset);
    store.values['5|file:1'] = 'x';

    // The update: what is here is the signed-in doctor's.
    await DoctorLeftovers.claim(settings, 5);
    await DoctorLeftovers.claim(settings, 5);
    expect(settings.containsKey('v4_ai_draft_12'), isTrue);
    expect(store.values, isNotEmpty);

    await DoctorLeftovers.claim(settings, 6);
    expect(settings.containsKey('v4_ai_draft_12'), isFalse);
    expect(settings.containsKey(AppLocalStrings.gfrCalculatorHistory), isFalse);
    expect(store.values, isEmpty);
  });
}
