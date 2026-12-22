import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/services/dio_factory.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_papers_api.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_papers_models.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/pages/find_papers_page.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/sheets/paper_sheet.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import 'profile_harness.dart';

class _Adapter implements HttpClientAdapter {
  final requests = <String>[];
  Object? answer = contract('my-papers.json');
  int status = 200;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path.replaceFirst(RegExp(r'^.*/api/v4'), '');
    final query = options.uri.query.isEmpty ? '' : '?${options.uri.query}';
    final body = options.data == null ? '' : ' ${jsonEncode(options.data)}';
    requests.add('${options.method} $path$query$body');
    return ResponseBody.fromString(
      jsonEncode(answer),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Factory extends Fake implements DioFactory {
  _Factory(this.adapter);

  final _Adapter adapter;

  @override
  Future<Dio> getDio() async => Dio()..httpClientAdapter = adapter;
}

void main() {
  late _Adapter adapter;
  late DioDoctorPapersApi api;

  setUp(() {
    adapter = _Adapter();
    api = DioDoctorPapersApi(_Factory(adapter));
  });

  test('my list, as the server sends it', () async {
    final mine = await api.mine();
    expect(adapter.requests, ['GET /me/papers']);
    final [pubmed, thesis] = mine.papers;
    expect([pubmed.id, pubmed.canEdit, pubmed.type], [12, false, 'paper']);
    expect(pubmed.authors, 'Fathy M, Saleh K, Fouad K, et al.');
    expect([thesis.id, thesis.canEdit, thesis.type], [14, true, 'thesis']);
    expect(
      [mine.search.by, mine.search.orcid, mine.search.affiliation],
      [PaperSearchBy.orcid, '0000-0002-1825-0097', 'Egypt'],
    );
    expect(
      [for (final t in mine.types) t.key],
      ['paper', 'poster', 'abstract', 'thesis'],
    );
    expect([mine.max, mine.isFull, mine.message], [200, false, null]);
  });

  test('a search by name says what it searched for and what is mine', () async {
    adapter.answer = contract('my-papers-search.json');
    final result = await api.search(
      const PaperSearchTerms(name: ' Mona Fathy ', affiliation: 'Egypt'),
    );
    final sent = Uri.parse(adapter.requests.single.substring(4));
    expect(sent.path, '/me/papers/search');
    expect(sent.queryParameters, {
      'by': 'name',
      'name': 'Mona Fathy',
      'affiliation': 'Egypt',
    });
    expect([for (final p in result.papers) p.added], [true, false]);
    expect(result.papers.last.pmid, 35111222);
    expect(result.more, isFalse);
  });

  test('an emptied place is sent, so the search is everywhere', () async {
    adapter.answer = contract('my-papers-search.json');
    await api.search(
      const PaperSearchTerms(name: 'Mona Fathy', affiliation: ''),
    );
    expect(
      Uri.parse(adapter.requests.single.substring(4)).queryParameters,
      containsPair('affiliation', ''),
    );
  });

  test('a search by ORCID sends no name', () async {
    adapter.answer = contract('my-papers-search.json');
    await api.search(
      const PaperSearchTerms(by: PaperSearchBy.orcid, name: 'Mona Fathy'),
    );
    expect(Uri.parse(adapter.requests.single.substring(4)).queryParameters, {
      'by': 'orcid',
    });
  });

  test('confirm, add, edit and delete', () async {
    adapter.answer = contract('my-papers-confirmed.json');
    expect((await api.confirm([35111222])).message, '1 paper added.');
    const draft = PaperDraft(title: ' My thesis ', type: 'thesis', year: 2016);
    await api.save(draft);
    await api.save(draft, id: 14);
    await api.delete(14);
    const body =
        '{"title":"My thesis","type":"thesis","journal":null,"year":2016,'
        '"authors":null,"doi":null,"url":null}';
    expect(adapter.requests, [
      'POST /me/papers/confirm {"pmids":[35111222]}',
      'POST /me/papers $body',
      'PUT /me/papers/14 $body',
      'DELETE /me/papers/14',
    ]);
  });

  test('refusals keep the server’s reason', () async {
    for (final (file, status, code) in [
      ('my-papers-name-needed.json', 422, 'name_needed'),
      ('my-papers-pubmed-down.json', 503, 'pubmed_unavailable'),
    ]) {
      adapter
        ..answer = contract(file)
        ..status = status;
      await expectLater(
        api.search(const PaperSearchTerms()),
        throwsA(
          isA<PatientApiException>()
              .having((e) => e.code, 'code', code)
              .having((e) => e.message, 'message', contract(file)['message']),
        ),
      );
    }
  });

  test('an answer without a list is a failure, not an empty list', () async {
    adapter.answer = {'value': true};
    await expectLater(api.mine(), throwsA(isA<PatientApiException>()));
  });

  test('an ORCID in any usual form', () {
    for (final typed in [
      '0000-0002-1825-0097',
      '0000000218250097',
      ' https://orcid.org/0000-0002-1825-0097 ',
      'orcid.org/0000-0002-1825-0097',
    ]) {
      expect(plainOrcid(typed), '0000-0002-1825-0097', reason: typed);
    }
    expect(plainOrcid('000000021694233x'), '0000-0002-1694-233X');
    expect(plainOrcid('1234'), '1234');
  });

  test('a DOI in any usual form', () {
    for (final typed in [
      '10.1000/xyz',
      ' https://doi.org/10.1000/xyz',
      'http://dx.doi.org/10.1000/xyz',
      'doi: 10.1000/xyz',
    ]) {
      expect(plainDoi(typed), '10.1000/xyz', reason: typed);
    }
  });
}
