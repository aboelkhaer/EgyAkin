import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'website_session.dart';

/// Talks to `<this origin>/account/*` with the site's session cookie and its
/// CSRF token (the `XSRF-TOKEN` cookie). Same origin only: those endpoints
/// send no CORS headers. Every failure answers "no change".

/// POSTs to `/account/app-token`: an API token for the member signed in on
/// the website.
Future<Map<String, dynamic>?> fetchWebsiteSession() async {
  try {
    final response = await _post('/account/app-token');
    if (response == null || !response.ok) return null;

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

Future<WebsiteStatus?> fetchWebsiteStatus() async {
  try {
    final response = await web.window
        .fetch(
          '${web.window.location.origin}/account/session'.toJS,
          web.RequestInit(
            method: 'GET',
            credentials: 'same-origin',
            cache: 'no-store',
            headers:
                {
                      'Accept': 'application/json',
                      'X-Requested-With': 'XMLHttpRequest',
                    }.jsify()!
                    as web.HeadersInit,
          ),
        )
        .toDart;
    if (!response.ok) return null;
    final body = (await response.text().toDart).toDart;
    return WebsiteStatus.fromJson(jsonDecode(body));
  } catch (e) {
    debugPrint('website status check failed: $e');
    return null;
  }
}

Future<WebsiteResume> resumeWebsiteSession(String token) async {
  try {
    final response = await _post(
      '/account/web-session',
      token: token,
      body: const {'mode': 'resume'},
    );
    if (response == null) return WebsiteResume.failed;
    if (response.status == 204) return WebsiteResume.resumed;
    // 401: token unknown or expired, 403: blocked, 409: signed out on the site.
    if (const [401, 403, 409].contains(response.status)) {
      return WebsiteResume.refused;
    }
    return WebsiteResume.failed;
  } catch (e) {
    debugPrint('website session resume failed: $e');
    return WebsiteResume.failed;
  }
}

Future<void> linkWebsiteSession(String token) async {
  try {
    await _post(
      '/account/web-session',
      token: token,
      body: const {'mode': 'sign_in'},
    );
  } catch (e) {
    debugPrint('website sign-in failed: $e');
  }
}

Future<void> endWebsiteSession({int? userId}) async {
  try {
    await _post(
      '/account/logout',
      body: {if (userId != null) 'user_id': userId},
    );
  } catch (e) {
    debugPrint('website sign-out failed: $e');
  }
}

/// Null when there is no CSRF token to send (the site could not be reached).
Future<web.Response?> _post(
  String path, {
  String? token,
  Map<String, Object?>? body,
}) async {
  var csrf = _cookie('XSRF-TOKEN');
  if (csrf == null || csrf.isEmpty) {
    // /app is static: the first visit may not have the site's cookies yet.
    await fetchWebsiteStatus();
    csrf = _cookie('XSRF-TOKEN');
  }
  if (csrf == null || csrf.isEmpty) return null;

  return web.window
      .fetch(
        '${web.window.location.origin}$path'.toJS,
        web.RequestInit(
          method: 'POST',
          credentials: 'same-origin',
          redirect: 'manual',
          headers:
              {
                    'Accept': 'application/json',
                    'Content-Type': 'application/json',
                    'X-Requested-With': 'XMLHttpRequest',
                    'X-XSRF-TOKEN': csrf,
                    if (token != null) 'Authorization': 'Bearer $token',
                  }.jsify()!
                  as web.HeadersInit,
          body: jsonEncode(body ?? const {}).toJS,
        ),
      )
      .toDart;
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
