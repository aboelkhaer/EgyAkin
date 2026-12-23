/// The part of ably_flutter's API that [ChatRealtimeService] uses, backed by
/// ably-js (`loadAblyScript` brings it in as the `Ably` global). Names and
/// signatures match ably_flutter so the service compiles unchanged.
library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

enum ConnectionState {
  initialized,
  connecting,
  connected,
  disconnected,
  suspended,
  closing,
  closed,
  failed,
}

enum ConnectionEvent {
  initialized,
  connecting,
  connected,
  disconnected,
  suspended,
  closing,
  closed,
  failed,
  update,
}

enum ChannelState {
  initialized,
  attaching,
  attached,
  detaching,
  detached,
  suspended,
  failed,
}

enum ChannelEvent {
  initialized,
  attaching,
  attached,
  detaching,
  detached,
  suspended,
  failed,
  update,
}

enum PresenceAction { absent, present, enter, leave, update }

class ErrorInfo {
  const ErrorInfo({this.code, this.message, this.statusCode, this.href});

  final int? code;
  final String? message;
  final int? statusCode;
  final String? href;

  @override
  String toString() =>
      'ErrorInfo message=$message code=$code statusCode=$statusCode';
}

class AblyException implements Exception {
  const AblyException({this.code, this.message, this.errorInfo});

  final String? code;
  final String? message;
  final ErrorInfo? errorInfo;

  @override
  String toString() => 'AblyException: $message (code: $code)';
}

class TokenParams {
  const TokenParams({
    this.capability,
    this.clientId,
    this.nonce,
    this.timestamp,
    this.ttl,
  });

  final String? capability;
  final String? clientId;
  final String? nonce;
  final DateTime? timestamp;
  final int? ttl;
}

class TokenRequest {
  TokenRequest({
    this.capability,
    this.clientId,
    this.keyName,
    this.mac,
    this.nonce,
    this.timestamp,
    this.ttl,
  });

  TokenRequest.fromMap(Map<String, dynamic> map)
      : capability = map['capability'] as String?,
        clientId = map['clientId'] as String?,
        mac = map['mac'] as String?,
        nonce = map['nonce'] as String?,
        timestamp = map['timestamp'] is int
            ? DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int)
            : null,
        ttl = map['ttl'] as int?,
        keyName = map['keyName'] as String?;

  final String? capability;
  final String? clientId;
  final String? keyName;
  final String? mac;
  final String? nonce;
  final DateTime? timestamp;
  final int? ttl;

  JSAny? _toJs() => {
        if (keyName != null) 'keyName': keyName,
        if (ttl != null) 'ttl': ttl,
        if (capability != null) 'capability': capability,
        if (clientId != null) 'clientId': clientId,
        if (timestamp != null) 'timestamp': timestamp!.millisecondsSinceEpoch,
        if (nonce != null) 'nonce': nonce,
        if (mac != null) 'mac': mac,
      }.jsify();
}

class TokenDetails {
  const TokenDetails(
    this.token, {
    this.capability,
    this.clientId,
    this.expires,
    this.issued,
  });

  final String? token;
  final String? capability;
  final String? clientId;
  final int? expires;
  final int? issued;

  JSAny? _toJs() => {
        'token': token,
        if (capability != null) 'capability': capability,
        if (clientId != null) 'clientId': clientId,
        if (expires != null) 'expires': expires,
        if (issued != null) 'issued': issued,
      }.jsify();
}

/// Returns a [TokenRequest], [TokenDetails] or token string.
typedef AuthCallback = Future<Object> Function(TokenParams params);

class ClientOptions {
  ClientOptions({
    this.key,
    this.clientId,
    this.authCallback,
    this.autoConnect = true,
    this.transportParams,
  });

  String? key;
  String? clientId;
  AuthCallback? authCallback;
  bool autoConnect;
  Map<String, String>? transportParams;
}

class RealtimePresenceParams {
  const RealtimePresenceParams({
    this.waitForSync = true,
    this.clientId,
    this.connectionId,
  });

  final bool waitForSync;
  final String? clientId;
  final String? connectionId;
}

class Message {
  const Message({
    this.id,
    this.name,
    this.data,
    this.clientId,
    this.connectionId,
    this.timestamp,
    this.encoding,
    this.extras,
  });

  final String? id;
  final String? name;
  final Object? data;
  final String? clientId;
  final String? connectionId;
  final DateTime? timestamp;
  final String? encoding;
  final Object? extras;
}

class PresenceMessage {
  const PresenceMessage({
    this.id,
    this.action,
    this.clientId,
    this.connectionId,
    this.data,
    this.encoding,
    this.extras,
    this.timestamp,
  });

  final String? id;
  final PresenceAction? action;
  final String? clientId;
  final String? connectionId;
  final Object? data;
  final String? encoding;
  final Object? extras;
  final DateTime? timestamp;
}

class ConnectionStateChange {
  const ConnectionStateChange({
    required this.current,
    required this.previous,
    required this.event,
    this.reason,
    this.retryIn,
  });

  final ConnectionState current;
  final ConnectionState previous;
  final ConnectionEvent event;
  final ErrorInfo? reason;
  final int? retryIn;
}

class ChannelStateChange {
  const ChannelStateChange({
    required this.current,
    required this.previous,
    required this.event,
    this.reason,
    this.resumed = false,
  });

  final ChannelState current;
  final ChannelState previous;
  final ChannelEvent event;
  final ErrorInfo? reason;
  final bool resumed;
}

class Realtime {
  Realtime({ClientOptions? options, String? key})
      : assert(options != null || key != null),
        options = options ?? ClientOptions(key: key) {
    final ably = globalContext['Ably'];
    if (ably == null) {
      throw StateError('ably-js is not loaded (see loadAblyScript)');
    }
    final constructor = (ably as JSObject)['Realtime'] as JSFunction;
    final js = constructor.callAsConstructor<_JsRealtime>(
      _jsClientOptions(this.options),
    );
    _js = js;
    connection = Connection._(js.connection);
    channels = RealtimeChannels._(js.channels);
    auth = RealtimeAuth._(js.auth);
  }

  final ClientOptions options;
  late final _JsRealtime _js;
  late final Connection connection;
  late final RealtimeChannels channels;
  late final RealtimeAuth auth;

  Future<void> close() async => _js.close();
}

class Connection {
  Connection._(this._js);

  final _JsConnection _js;

  ConnectionState get state => _connectionState(_js.state);

  String? get id => _js.id;

  Future<void> connect() async => _js.connect();

  Stream<ConnectionStateChange> on([ConnectionEvent? connectionEvent]) {
    return _jsEvents(
      add: (listener) => connectionEvent == null
          ? _js.onAll(listener)
          : _js.onEvent(connectionEvent.name, listener),
      remove: (listener) => _js.off(listener),
      convert: (change) => ConnectionStateChange(
        current: _connectionState(change.current),
        previous: _connectionState(change.previous),
        event: ConnectionEvent.values.asNameMap()[change.event] ??
            ConnectionEvent.update,
        reason: _errorInfo(change.reason),
        retryIn: change.retryIn?.toDartDouble.round(),
      ),
    );
  }
}

class RealtimeAuth {
  RealtimeAuth._(this._js);

  final _JsAuth _js;

  Future<TokenDetails> authorize() async {
    final details = await _awaitJs(_js.authorize()) as _JsTokenDetails?;
    return TokenDetails(
      details?.token,
      capability: details?.capability,
      clientId: details?.clientId,
      expires: details?.expires?.toDartDouble.round(),
      issued: details?.issued?.toDartDouble.round(),
    );
  }
}

class RealtimeChannels {
  RealtimeChannels._(this._js);

  final _JsChannels _js;
  final Map<String, RealtimeChannel> _byName = {};

  /// One wrapper per ably-js channel, so identity checks keep working.
  RealtimeChannel get(String name) {
    final js = _js.get(name);
    final cached = _byName[name];
    // Not identical(): in the WebAssembly build every JS value read gets a new
    // Dart wrapper, so two reads of one channel are never identical.
    if (cached != null && cached._js.strictEquals(js).toDart) return cached;
    return _byName[name] = RealtimeChannel._(js);
  }

  /// Throws unless the channel is initialized, detached or failed.
  void release(String name) {
    _js.release(name);
    _byName.remove(name);
  }
}

class RealtimeChannel {
  RealtimeChannel._(this._js) : presence = RealtimePresence._(_js.presence);

  final _JsChannel _js;
  final RealtimePresence presence;

  String get name => _js.name;

  ChannelState get state => _channelState(_js.state);

  /// ably-js keeps [state] current itself, so writes are ignored.
  set state(ChannelState _) {}

  Future<void> attach() => _awaitJs(_js.attach());

  Future<void> detach() => _awaitJs(_js.detach());

  Stream<Message> subscribe({String? name, List<String>? names}) {
    final filter = names ?? (name == null ? null : [name]);
    return _jsSubscription(
      subscribe: (listener) => filter == null
          ? _js.subscribeAll(listener)
          : _js.subscribeTo(filter.map((n) => n.toJS).toList().toJS, listener),
      unsubscribe: (listener) => _js.unsubscribe(listener),
      convert: (js) {
        final m = js as _JsMessage;
        return Message(
          id: m.id,
          name: m.name,
          data: _toDart(m.data),
          clientId: m.clientId,
          connectionId: m.connectionId,
          timestamp: _dateTime(m.timestamp),
          encoding: m.encoding,
          extras: _toDart(m.extras),
        );
      },
    );
  }

  Stream<ChannelStateChange> on([ChannelEvent? channelEvent]) {
    return _jsEvents(
      add: (listener) => channelEvent == null
          ? _js.onAll(listener)
          : _js.onEvent(channelEvent.name, listener),
      remove: (listener) => _js.off(listener),
      convert: (change) => ChannelStateChange(
        current: _channelState(change.current),
        previous: _channelState(change.previous),
        event: ChannelEvent.values.asNameMap()[change.event] ??
            ChannelEvent.update,
        reason: _errorInfo(change.reason),
        resumed: change.resumed?.toDart ?? false,
      ),
    );
  }
}

class RealtimePresence {
  RealtimePresence._(this._js);

  final _JsPresence _js;

  Future<List<PresenceMessage>> get([RealtimePresenceParams? params]) async {
    final query = {
      'waitForSync': params?.waitForSync ?? true,
      if (params?.clientId != null) 'clientId': params!.clientId,
      if (params?.connectionId != null) 'connectionId': params!.connectionId,
    }.jsify() as JSObject;
    final members = await _awaitJs(_js.get(query)) as JSArray<_JsPresenceMessage>?;
    return members?.toDart.map(_presenceMessage).toList() ?? const [];
  }

  Future<void> enter([Object? data]) => _awaitJs(_js.enter(data.jsify()));

  Future<void> update([Object? data]) => _awaitJs(_js.update(data.jsify()));

  Future<void> leave([Object? data]) => _awaitJs(_js.leave(data.jsify()));

  Stream<PresenceMessage> subscribe({
    PresenceAction? action,
    List<PresenceAction>? actions,
  }) {
    final filter = actions ?? (action == null ? null : [action]);
    return _jsSubscription(
      subscribe: (listener) => filter == null
          ? _js.subscribeAll(listener)
          : _js.subscribeTo(
              filter.map((a) => a.name.toJS).toList().toJS,
              listener,
            ),
      unsubscribe: (listener) => _js.unsubscribe(listener),
      convert: (js) => _presenceMessage(js as _JsPresenceMessage),
    );
  }
}

PresenceMessage _presenceMessage(_JsPresenceMessage m) => PresenceMessage(
      id: m.id,
      action: PresenceAction.values.asNameMap()[m.action],
      clientId: m.clientId,
      connectionId: m.connectionId,
      data: _toDart(m.data),
      encoding: m.encoding,
      extras: _toDart(m.extras),
      timestamp: _dateTime(m.timestamp),
    );

ConnectionState _connectionState(String? name) =>
    ConnectionState.values.asNameMap()[name] ?? ConnectionState.initialized;

ChannelState _channelState(String? name) =>
    ChannelState.values.asNameMap()[name] ?? ChannelState.initialized;

/// [value] with whole numbers as int, as ably_flutter gives them. The
/// WebAssembly build would otherwise turn every JS number into a double.
Object? _toDart(JSAny? value) => _wholeNumbersAsInt(value.dartify());

Object? _wholeNumbersAsInt(Object? value) => switch (value) {
      int() => value,
      double() when value.isFinite && value == value.truncateToDouble() =>
        value.toInt(),
      List<Object?>() when value is! TypedData =>
        value.map(_wholeNumbersAsInt).toList(),
      Map<Object?, Object?>() => value.map(
          (key, item) => MapEntry(key, _wholeNumbersAsInt(item)),
        ),
      _ => value,
    };

DateTime? _dateTime(JSNumber? ms) => ms == null
    ? null
    : DateTime.fromMillisecondsSinceEpoch(ms.toDartDouble.round());

ErrorInfo? _errorInfo(_JsErrorInfo? info) => info == null
    ? null
    : ErrorInfo(
        code: info.code?.toDartDouble.round(),
        message: info.message,
        statusCode: info.statusCode?.toDartDouble.round(),
        href: info.href,
      );

/// ably-js rejects with an ErrorInfo whose text carries the code (e.g. 40160
/// for a capability refusal), which callers match on.
Future<JSAny?> _awaitJs(JSPromise<JSAny?> promise) async {
  try {
    return await promise.toDart;
  } catch (error) {
    final text = error.toString();
    throw AblyException(
      code: RegExp(r'code=(\d+)').firstMatch(text)?.group(1),
      message: text,
    );
  }
}

JSObject _jsClientOptions(ClientOptions options) {
  final js = JSObject();
  js['autoConnect'] = options.autoConnect.toJS;
  if (options.key != null) js['key'] = options.key!.toJS;
  if (options.clientId != null) js['clientId'] = options.clientId!.toJS;
  final params = options.transportParams;
  if (params != null) js['transportParams'] = params.jsify();
  final authCallback = options.authCallback;
  if (authCallback != null) {
    js['authCallback'] = ((JSAny? _, JSFunction done) {
      authCallback(const TokenParams()).then(
        (result) {
          final JSAny? token = switch (result) {
            TokenRequest request => request._toJs(),
            TokenDetails details => details._toJs(),
            String value => value.toJS,
            _ => null,
          };
          if (token == null) {
            done.callAsFunction(null, 'Unsupported auth result'.toJS, null);
          } else {
            done.callAsFunction(null, null, token);
          }
        },
        onError: (Object error) {
          done.callAsFunction(null, error.toString().toJS, null);
        },
      );
    }).toJS;
  }
  return js;
}

/// A stream over an ably-js EventEmitter: listens on first subscription,
/// stops on cancel.
Stream<T> _jsEvents<T>({
  required void Function(JSFunction listener) add,
  required void Function(JSFunction listener) remove,
  required T Function(_JsStateChange change) convert,
}) {
  late final StreamController<T> controller;
  final listener = ((JSObject change) =>
      controller.add(convert(change as _JsStateChange))).toJS;
  controller = StreamController<T>(
    onListen: () => add(listener),
    onCancel: () => remove(listener),
  );
  return controller.stream;
}

/// Like [_jsEvents] for `subscribe`, whose implicit attach can fail (e.g. a
/// capability refusal): that failure becomes a stream error.
Stream<T> _jsSubscription<T>({
  required JSPromise<JSAny?> Function(JSFunction listener) subscribe,
  required void Function(JSFunction listener) unsubscribe,
  required T Function(JSObject message) convert,
}) {
  late final StreamController<T> controller;
  final listener =
      ((JSObject message) => controller.add(convert(message))).toJS;
  controller = StreamController<T>(
    onListen: () {
      _awaitJs(subscribe(listener)).then<void>(
        (_) {},
        onError: (Object error) {
          if (!controller.isClosed) controller.addError(error);
        },
      );
    },
    onCancel: () => unsubscribe(listener),
  );
  return controller.stream;
}

extension type _JsRealtime._(JSObject _) implements JSObject {
  external _JsConnection get connection;
  external _JsChannels get channels;
  external _JsAuth get auth;
  external void close();
}

extension type _JsConnection._(JSObject _) implements JSObject {
  external String? get state;
  external String? get id;
  external void connect();
  @JS('on')
  external void onAll(JSFunction listener);
  @JS('on')
  external void onEvent(String event, JSFunction listener);
  external void off(JSFunction listener);
}

extension type _JsAuth._(JSObject _) implements JSObject {
  external JSPromise<JSAny?> authorize();
}

extension type _JsTokenDetails._(JSObject _) implements JSObject {
  external String? get token;
  external String? get capability;
  external String? get clientId;
  external JSNumber? get expires;
  external JSNumber? get issued;
}

extension type _JsChannels._(JSObject _) implements JSObject {
  external _JsChannel get(String name);
  external void release(String name);
}

extension type _JsChannel._(JSObject _) implements JSObject {
  external String get name;
  external String? get state;
  external _JsPresence get presence;
  external JSPromise<JSAny?> attach();
  external JSPromise<JSAny?> detach();
  @JS('subscribe')
  external JSPromise<JSAny?> subscribeAll(JSFunction listener);
  @JS('subscribe')
  external JSPromise<JSAny?> subscribeTo(
    JSArray<JSString> names,
    JSFunction listener,
  );
  external void unsubscribe(JSFunction listener);
  @JS('on')
  external void onAll(JSFunction listener);
  @JS('on')
  external void onEvent(String event, JSFunction listener);
  external void off(JSFunction listener);
}

extension type _JsPresence._(JSObject _) implements JSObject {
  external JSPromise<JSAny?> get(JSObject params);
  external JSPromise<JSAny?> enter(JSAny? data);
  external JSPromise<JSAny?> update(JSAny? data);
  external JSPromise<JSAny?> leave(JSAny? data);
  @JS('subscribe')
  external JSPromise<JSAny?> subscribeAll(JSFunction listener);
  @JS('subscribe')
  external JSPromise<JSAny?> subscribeTo(
    JSArray<JSString> actions,
    JSFunction listener,
  );
  external void unsubscribe(JSFunction listener);
}

extension type _JsMessage._(JSObject _) implements JSObject {
  external String? get id;
  external String? get name;
  external JSAny? get data;
  external String? get clientId;
  external String? get connectionId;
  external JSNumber? get timestamp;
  external String? get encoding;
  external JSAny? get extras;
}

extension type _JsPresenceMessage._(JSObject _) implements JSObject {
  external String? get id;
  external String? get action;
  external String? get clientId;
  external String? get connectionId;
  external JSAny? get data;
  external String? get encoding;
  external JSAny? get extras;
  external JSNumber? get timestamp;
}

extension type _JsStateChange._(JSObject _) implements JSObject {
  external String? get current;
  external String? get previous;
  external String? get event;
  external _JsErrorInfo? get reason;
  external JSNumber? get retryIn;
  external JSBoolean? get resumed;
}

extension type _JsErrorInfo._(JSObject _) implements JSObject {
  external JSNumber? get code;
  external String? get message;
  external JSNumber? get statusCode;
  external String? get href;
}
