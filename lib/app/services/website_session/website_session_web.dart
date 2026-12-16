import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

/// POSTs to `<this origin>/account/app-token` with the site's session cookie
/// and its CSRF token (the `XSRF-TOKEN` cookie). Same origin only: the
/// endpoint sends no CORS headers.
Future<Map<String, dynamic>?> fetchWebsiteSession() async {
  try {
    final csrf = _cookie('XSRF-TOKEN');
    if (csrf == null || csrf.isEmpty) return null;

    final url = '${web.window.location.origin}/account/app-token';
    final response = await web.window
        .fetch(
          url.toJS,
          web.RequestInit(
            method: 'POST',
            credentials: 'same-origin',
            headers: {
              'Accept': 'application/json',
              'X-Requested-With': 'XMLHttpRequest',
              'X-XSRF-TOKEN': csrf,
            }.jsify()! as web.HeadersInit,
          ),
        )
        .toDart;
    if (!response.ok) return null;

    final body = (await response.text().toDart).toDart;
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) return null;
    final data = decoded['data'];
    if (data is! Map<String, dynamic>) return null;
    final token = data['token'];
    if (token is! String || token.isEmpty) return null;
    return decoded;
  } catch (e) {
    debugPrint('website session check failed: $e');
    return null;
  }
}

Future<void> endWebsiteSession() async {
  try {
    final csrf = _cookie('XSRF-TOKEN');
    if (csrf == null || csrf.isEmpty) return;
    await web.window
        .fetch(
          '${web.window.location.origin}/account/logout'.toJS,
          web.RequestInit(
            method: 'POST',
            credentials: 'same-origin',
            redirect: 'manual',
            headers: {
              'Accept': 'application/json',
              'X-Requested-With': 'XMLHttpRequest',
              'X-XSRF-TOKEN': csrf,
            }.jsify()! as web.HeadersInit,
          ),
        )
        .toDart;
  } catch (e) {
    debugPrint('website sign-out failed: $e');
  }
}

String? _cookie(String name) {
  for (final part in web.document.cookie.split(';')) {
    final index = part.indexOf('=');
    if (index < 0) continue;
    if (part.substring(0, index).trim() == name) {
      return Uri.decodeComponent(part.substring(index + 1).trim());
    }
  }
  return null;
}
