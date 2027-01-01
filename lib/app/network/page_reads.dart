import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// What one page reads from the server. The reads still on their way stop
/// when the page closes, so the next page does not wait behind them.
///
/// Only a GET can be stopped, whatever runs inside [call]: a save, an upload
/// or a sent message goes on after its page is closed (see `DioFactory`).
class PageReads {
  static final Object _key = Object();

  final CancelToken _token = CancelToken();

  /// The token of the page that asks now, or null outside of [call].
  static CancelToken? get current => Zone.current[_key] as CancelToken?;

  Future<T> call<T>(Future<T> Function() read) =>
      runZoned(read, zoneValues: {_key: _token});

  void stop() {
    if (!_token.isCancelled) _token.cancel('page closed');
  }
}

/// A cubit that lives with its page. Wrap only what loads the page in
/// [reading]: the answer is an error once the cubit is closed.
mixin StopsReads<S> on Cubit<S> {
  final PageReads _reads = PageReads();

  Future<T> reading<T>(Future<T> Function() read) => _reads(read);

  @override
  Future<void> close() {
    _reads.stop();
    return super.close();
  }
}

/// The same for a page or card that loads in its own state.
mixin StopsPageReads<W extends StatefulWidget> on State<W> {
  final PageReads _reads = PageReads();

  Future<T> reading<T>(Future<T> Function() read) => _reads(read);

  @override
  void dispose() {
    _reads.stop();
    super.dispose();
  }
}
