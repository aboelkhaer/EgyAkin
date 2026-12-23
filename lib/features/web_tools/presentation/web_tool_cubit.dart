import 'package:egy_akin/app/shared/safe_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/web_tool_models.dart';
import '../data/web_tools_repository.dart';

sealed class WebToolState {
  const WebToolState();
}

/// Hand-off in progress: the screen shows only the loading skeleton.
class WebToolLoading extends WebToolState {
  const WebToolLoading();
}

class WebToolReady extends WebToolState {
  const WebToolReady(this.code);
  final WebToolCode code;
}

class WebToolFailed extends WebToolState {
  const WebToolFailed(this.failure);
  final WebToolFailure failure;
}

/// Opens one tool page: asks for a one-time code, and when the page says the
/// code is used or expired (410) asks again once, silently. A second expiry
/// shows "Couldn't load this page" with Try again.
class WebToolCubit extends SafeCubit<WebToolState> {
  WebToolCubit(
    this._repository, {
    this.tool,
    this.path,
    this.theme,
    this.locale,
  })  : assert(tool != null || path != null),
        super(const WebToolLoading());

  final WebToolsRepository _repository;
  final String? tool;
  final String? path;
  final String? theme;
  final String? locale;

  bool _refreshedSilently = false;

  Future<void> load() async {
    emit(const WebToolLoading());
    try {
      final code = await _repository.requestCode(
        tool: tool,
        path: path,
        theme: theme,
        locale: locale,
      );
      if (!isClosed) emit(WebToolReady(code));
    } on WebToolException catch (e) {
      if (!isClosed) emit(WebToolFailed(e.failure));
    }
  }

  /// The page answered 410 (code used or expired).
  Future<void> codeExpired() async {
    if (_refreshedSilently) {
      emit(const WebToolFailed(WebToolFailure.failed));
      return;
    }
    _refreshedSilently = true;
    await load();
  }

  /// The page could not load for another reason.
  void pageFailed({bool offline = false}) {
    emit(WebToolFailed(offline ? WebToolFailure.offline : WebToolFailure.failed));
  }

  /// Try again / Retry: a fresh start, including one more silent refresh.
  Future<void> retry() {
    _refreshedSilently = false;
    return load();
  }
}
