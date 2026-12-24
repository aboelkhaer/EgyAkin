/// The server's message if a doctor can read it, else null.
///
/// Some answers the old store apps share still say "Internal server error" or
/// name internals ("FCM token", "conversation_id"). Their wording stays on the
/// server; the app shows its own line instead.
String? plainServerMessage(Object? message) {
  final text = message?.toString().trim() ?? '';
  if (text.isEmpty || _technical.hasMatch(text)) return null;
  return text;
}

final _technical = RegExp(
  r'^\s*<|internal server error|خطأ في الخادم الداخلي|SQLSTATE|'
  r'\bexception\b|\bFCM\b|\bMIME\b|\bendpoint\b|conversation_id|'
  r'realtime is not configured|خدمة الوقت الفعلي',
  caseSensitive: false,
);
