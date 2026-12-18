/// Language the doctor picks before recording (v4 voice entry).
///
/// [auto] sends an empty `language`, so the server detects it.
enum VoiceLanguage {
  auto(''),
  arabic('ar'),
  english('en');

  const VoiceLanguage(this.code);

  /// Value of the multipart `language` field.
  final String code;

  /// Value for the `voice_entry_used` event.
  String get analyticsValue => this == auto ? 'auto' : code;

  /// Last choice in this app session; the picker opens on it.
  static VoiceLanguage lastUsed = VoiceLanguage.auto;
}
