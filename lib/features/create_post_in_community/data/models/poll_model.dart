/// A new poll, as the form makes it and the server takes it.
class PollModel {
  const PollModel({
    this.question,
    this.options,
    this.allowMultipleChoices,
    this.allowAddOptions,
    this.showNames,
  });

  final String? question;
  final List<String>? options;
  final bool? allowMultipleChoices;
  final bool? allowAddOptions;

  /// Doctors see who chose what. Otherwise the votes are secret.
  final bool? showNames;

  bool get hasQuestion => (question ?? '').trim().isNotEmpty;

  Map<String, dynamic> toJson() => {
    'question': question,
    'options': options,
    'allow_multiple_choice': allowMultipleChoices,
    'allow_add_options': allowAddOptions,
    'show_names': showNames,
  };
}
