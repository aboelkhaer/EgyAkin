import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/network/page_reads.dart';
import '../v4_patient_api/patient_api_models.dart';

typedef DictionarySearch =
    Future<List<DictionaryItem>> Function(String key, String search);

enum LookupStatus { idle, searching, done, failed }

class LookupState {
  const LookupState({
    this.query = '',
    this.status = LookupStatus.idle,
    this.items = const [],
  });

  final String query;
  final LookupStatus status;
  final List<DictionaryItem> items;
}

/// Dictionary search (spec 2.9): 2 letters at least, debounced, and only
/// the latest answer is shown.
class LookupCubit extends Cubit<LookupState> with StopsReads<LookupState> {
  LookupCubit(
    this._search,
    this.dictionaryKey, {
    this.debounce = const Duration(milliseconds: 350),
    void Function(String event, Map<String, Object> props)? track,
  }) : _track = track ?? ((_, _) {}),
       super(const LookupState());

  final DictionarySearch _search;
  final String dictionaryKey;
  final Duration debounce;
  final void Function(String event, Map<String, Object> props) _track;
  Timer? _timer;
  int _seq = 0;

  void setQuery(String text) {
    final q = text.trim();
    _timer?.cancel();
    _seq++;
    if (q.length < 2) {
      emit(LookupState(query: text));
      return;
    }
    emit(LookupState(query: text, status: LookupStatus.searching));
    _timer = Timer(debounce, () => _run(q));
  }

  Future<void> retry() => _run(state.query.trim());

  Future<void> _run(String q) async {
    final seq = ++_seq;
    emit(LookupState(query: state.query, status: LookupStatus.searching));
    try {
      final items = await reading(() => _search(dictionaryKey, q));
      if (isClosed || seq != _seq) return;
      emit(
        LookupState(
          query: state.query,
          status: LookupStatus.done,
          items: items,
        ),
      );
      _track('dictionary_search', {
        'key': dictionaryKey,
        'has_result': items.isNotEmpty,
      });
    } catch (_) {
      if (!isClosed && seq == _seq) {
        emit(LookupState(query: state.query, status: LookupStatus.failed));
      }
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
