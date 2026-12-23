import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

/// The contract form, where "DM duration" (310, section 1) shows only while
/// "Creatinine" (71, section 6) has no answer. The server knows that from
/// the answers it has saved, so section 6 must go first.
class _Server {
  final saved = <List<String>>[];
  bool creatinineCleared = false;
  int? status;

  Future<PatientForm> load(String _) async {
    final raw = jsonDecode(
      File(
        'test/fixtures/api/v4/contract/patient-form.json',
      ).readAsStringSync(),
    );
    for (final s in raw['data']['sections'] as List) {
      for (final sub in s['subsections'] ?? const []) {
        _change(sub['questions'] as List? ?? const []);
      }
      _change(s['questions'] as List? ?? const []);
    }
    return PatientForm.fromResponse(raw);
  }

  void _change(List questions) {
    for (final q in questions) {
      if (q['id'] == 310) {
        q['conditions'] = [
          {
            'group': 0,
            'depends_on_question_id': 71,
            'operator': 'not_answered',
            'value': null,
          },
        ];
      }
      if (q['id'] == 71 && creatinineCleared) q['answer'] = null;
    }
  }

  Future<AnswersSaveResult> save(List<Map<String, dynamic>> items) async {
    if (status case final s?) {
      throw PatientApiException.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/'),
          response: Response(
            requestOptions: RequestOptions(path: '/'),
            statusCode: s,
            data: const {'message': 'Unauthenticated.'},
          ),
        ),
      );
    }
    saved.add([for (final i in items) '${i['question_id']}']);
    final kept = [
      for (final i in items)
        if ('${i['question_id']}' != '310' || creatinineCleared)
          {'question_id': i['question_id'], 'state': 'answered'},
    ];
    if (saved.last.contains('71')) creatinineCleared = true;
    final body = jsonDecode(
      File(
        'test/fixtures/api/v4/contract/patient-answers-save.json',
      ).readAsStringSync(),
    );
    body['data']['saved'] = kept;
    return AnswersSaveResult.fromResponse(body);
  }
}

void main() {
  late _Server server;
  late DataTabCubit cubit;

  setUp(() async {
    server = _Server();
    cubit = DataTabCubit(
      loadForm: server.load,
      episodes: const [DataEpisode(id: '7', name: 'AKI')],
      saveAnswers: server.save,
    );
    await cubit.load();
    cubit
      ..setAnswer('7', '71', null)
      ..setAnswer('7', '310', const FormAnswer(value: '5', source: 'manual'));
  });
  tearDown(() => cubit.close());

  test('saving one section names the section to save first', () async {
    await cubit.saveSection('7', '1');
    final message = cubit.state.messages['7']!['310']!;
    expect(message.refused, isTrue);
    expect(message.text, answerSaveFirstMessage);
    expect(message.saveFirst!.id, '6');

    // Once that one is saved, the note goes and the answer can be saved.
    await cubit.saveSection('7', '6');
    expect(cubit.state.messages['7']?['310']?.saveFirst, isNull);
    await cubit.saveSection('7', '1');
    expect(cubit.hasUnsaved, isFalse);
  });

  test('"Save all" saves the section others wait for first', () async {
    expect(await cubit.saveAll(), isTrue);
    expect(server.saved, [
      ['71'],
      ['310'],
    ]);
    expect(cubit.hasUnsaved, isFalse);
  });

  test('a sign-in that ended is named, and the answers stay', () async {
    server.status = 401;
    await cubit.saveSection('7', '6');
    expect(cubit.state.saveErrors['7:6'], SectionSaveError.signedOut);
    expect(cubit.hasUnsaved, isTrue);
  });
}
