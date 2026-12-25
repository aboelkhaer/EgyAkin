import 'app_strings.dart';

/// The one support address of the app. The server says it (Website > Site
/// Settings in the admin panel); before its first answer, or without a
/// connection, the address of the app's own texts is used.
abstract final class SupportContact {
  static String? _fromServer;

  static String get email => _fromServer ?? AppStrings.contactUsSupportEmail;

  static String get mailLink => 'mailto:$email';

  static void apply(String? address) {
    final text = address?.trim() ?? '';
    _fromServer = text.contains('@') ? text : null;
  }
}
