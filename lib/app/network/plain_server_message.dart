/// The server's message if a doctor can read it, else null.
///
/// Some answers the old store apps share still say "Internal server error" or
/// name internals ("FCM token", "conversation_id"). Their wording stays on the
/// server; the app shows its own line instead.
String? plainServerMessage(Object? message) {
  final text = message?.toString().trim() ?? '';
  if (text.isEmpty || _technical.hasMatch(text)) return null;
  return _codeWords[text] ?? text.replaceAll(RegExp(r'\bOTP\b'), 'code');
}

/// The server's words for the code sent by e-mail, without "OTP". The Arabic
/// ones need no change.
const _codeWords = {
  'Failed to send OTP. Please try again later.':
      'The code could not be sent. Please try again later.',
  'Failed to resend OTP. Please try again later.':
      'The code could not be sent. Please try again later.',
  'Invalid or expired OTP': 'The code is wrong or no longer works.',
  'OTP does not exist': 'The code is wrong or no longer works.',
  'OTP is not valid': 'The code is wrong.',
  'Invalid OTP': 'The code is wrong.',
  'OTP has expired': 'The code no longer works. Ask for a new one.',
  'OTP Expired': 'The code no longer works. Ask for a new one.',
};

final _technical = RegExp(
  r'^\s*<|internal server error|خطأ في الخادم الداخلي|SQLSTATE|'
  r'\bexception\b|\bFCM\b|\bMIME\b|\bendpoint\b|conversation_id|'
  r'realtime is not configured|خدمة الوقت الفعلي',
  caseSensitive: false,
);
