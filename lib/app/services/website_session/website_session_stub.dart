import 'website_session.dart';

Future<Map<String, dynamic>?> fetchWebsiteSession() async => null;

Future<WebsiteStatus?> fetchWebsiteStatus() async => null;

Future<WebsiteResume> resumeWebsiteSession(String token) async =>
    WebsiteResume.failed;

Future<void> linkWebsiteSession(String token) async {}

Future<void> endWebsiteSession({int? userId}) async {}
