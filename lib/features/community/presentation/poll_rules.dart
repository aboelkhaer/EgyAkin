/// What a poll allows, the same on the form, the card and the server.
abstract final class PollRules {
  static const maxOptions = 6;
  static const maxOptionLength = 60;

  /// Not "secret": the old apps and the admin panel can still see them.
  static const secret =
      'Names are not shown with the votes. Only the numbers show.';
  static const namesShow =
      'Names show in this poll: other doctors can see what you chose.';
  static const textOrQuestion = 'Text, or a question in the poll';
  static const showNames = 'Show names';

  static String showNamesHint(bool on) => on
      ? 'Doctors see who chose what.'
      : 'Names are not shown with the votes.';

  static const alreadyThere = 'This choice is already there.';
  static const published =
      'The poll stays as it is, because doctors vote on these words. You can change your text.';
  static const locked = 'Only doctors who can see the case can vote.';

  /// Capitals and spaces make no difference.
  static String key(String text) =>
      text.replaceAll(RegExp(r'\s+'), '').toLowerCase();

  static bool has(Iterable<String> options, String text) =>
      options.any((o) => key(o) == key(text));
}
