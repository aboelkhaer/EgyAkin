import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/constants/api_end_point.dart';
import 'package:egy_akin/app/constants/local_storage_key.dart';
import 'package:egy_akin/app/network/network_info.dart';
import 'package:egy_akin/app/services/local_storage.dart';
import 'package:egy_akin/app/utilities/base_usecase.dart';
import 'package:egy_akin/features/profile/domain/usecases/sign_out_usecase.dart';
import 'package:flutter/foundation.dart';

/// Ends a doctor's session on the server, also when they sign out without a
/// connection.
///
/// The phone always signs out at once. When the server could not be told, the
/// old session stayed alive there and its notifications kept reaching the
/// phone, so its token is kept and the sign-out is sent again later: at the
/// next app start, after the home loads, or when the connection returns.
///
/// Sending it late cannot touch a newer sign-in: the server ends the one
/// session that belongs to the token and the push token registered with it.
class PendingSignOuts {
  PendingSignOuts({
    required this.preferences,
    this.connection,
    Future<int?> Function(String token)? send,
  }) : _send = send ?? _postSignOut;

  final AppPreferences preferences;

  /// Reports when the connection is back.
  final NetworkInfo? connection;

  /// Answers the server's status code, or null when it did not answer.
  final Future<int?> Function(String token) _send;

  static const _maxWait = Duration(seconds: 10);
  static const _maxKept = 5;

  StreamSubscription<bool>? _online;
  bool _flushing = false;

  /// Encrypted on phones, like the session itself: these still work.
  Future<List<String>> _tokens() async {
    final stored = await preferences.getString(AppLocalStrings.pendingSignOuts);
    if (stored == null || stored.isEmpty) return const [];
    try {
      return [...jsonDecode(stored) as List];
    } catch (_) {
      return const [];
    }
  }

  /// Signs the current session out on the server, or keeps it for [flush].
  /// Call it before the session is removed from the phone.
  Future<void> signOut(SignOutUsecase usecase) async {
    final token = await preferences.getString(AppLocalStrings.keyToken) ?? '';
    var reached = false;
    try {
      final result = await usecase.execute(NoParams()).timeout(_maxWait);
      reached = result.fold(
        (failure) => _answered(failure.code),
        (_) => true,
      );
    } catch (e) {
      debugPrint('Sign-out request failed: ${e.runtimeType}');
    }
    if (reached || token.isEmpty) return;
    final kept = [...(await _tokens()).where((t) => t != token), token];
    await _save(
      kept.length > _maxKept ? kept.sublist(kept.length - _maxKept) : kept,
    );
    _waitForConnection();
  }

  /// Sends the sign-outs that did not reach the server.
  Future<void> flush() async {
    if (_flushing) return;
    _flushing = true;
    try {
      for (final token in await _tokens()) {
        // Any answer below 500 ends it: 401 means it was signed out already.
        if (_answered(await _send(token) ?? 0)) {
          await _save(
            (await _tokens()).where((t) => t != token).toList(),
          );
        }
      }
    } catch (e) {
      debugPrint('Pending sign-outs failed: ${e.runtimeType}');
    } finally {
      _flushing = false;
    }
    if ((await _tokens()).isEmpty) {
      await _online?.cancel();
      _online = null;
    } else {
      _waitForConnection();
    }
  }

  static bool _answered(int code) => code > 0 && code < 500;

  Future<void> _save(List<String> tokens) => tokens.isEmpty
      ? preferences.removeData(AppLocalStrings.pendingSignOuts)
      : preferences.setData(AppLocalStrings.pendingSignOuts, jsonEncode(tokens));

  void _waitForConnection() {
    _online ??= connection?.onConnectivityChanged.listen((online) {
      if (online) unawaited(flush());
    }, onError: (_) {});
  }

  /// Its own client: the app's one would send the current doctor's token.
  static Future<int?> _postSignOut(String token) async {
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: kIsWeb ? null : _maxWait,
          receiveTimeout: _maxWait,
          validateStatus: (_) => true,
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );
      final response = await dio.post<dynamic>(ApiEndPoint.signOut);
      return response.statusCode;
    } on DioException {
      return null;
    }
  }
}
