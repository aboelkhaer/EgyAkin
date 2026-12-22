import 'package:egy_akin/app/shared/functions/chat_emoji_text.dart';
import 'package:egy_akin/features/v4_mentions/data/mention.dart';
import 'package:flutter/material.dart';

/// Colors `#hashtags` (and optional `*bold*`) while the user types.
/// Same behavior as create-post — no Unicode isolates (caret stays correct).
///
/// Emoji runs are painted without Tajawal so Arabic + emoji do not get a
/// fake gap from the custom-font → emoji-fallback boundary.
///
/// It also keeps the doctors picked after an `@` ([mentions]) with their names
/// while the text around them changes.
class HashtagTextEditingController extends TextEditingController {
  HashtagTextEditingController({
    String? text,
    required this.hashtagStyle,
    List<Mention> mentions = const [],
  })  : _mentions = Mention.fit(mentions, text ?? ''),
        super(text: text);

  TextStyle hashtagStyle;

  static final RegExp patternRegex = RegExp(
    r'(#[a-zA-Z0-9_\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]+)|(\*[^*]+\*)',
  );

  void updateHashtagStyle(TextStyle style) {
    if (hashtagStyle == style) return;
    hashtagStyle = style;
    notifyListeners();
  }

  List<Mention> _mentions;

  /// The picked doctors still named in the text, in order.
  List<Mention> get mentions => _mentions;

  /// The text for the screen and for the server.
  WrittenText get written => WrittenText.of(text, _mentions);

  /// Puts back a text that was not accepted, with its picked doctors.
  void writeAgain(String text, List<Mention> mentions) {
    this.text = text;
    _mentions = Mention.fit(mentions, text);
    notifyListeners();
  }

  /// Puts `@name` and a space in place of what was typed from [start] to the
  /// caret.
  void insertMention({
    required int userId,
    required String name,
    required int start,
  }) {
    final caret = selection.isValid ? selection.baseOffset : text.length;
    final mention = Mention(userId: userId, text: '@$name', start: start);
    final rest = text.substring(caret);
    final space = rest.startsWith(' ') ? '' : ' ';
    value = TextEditingValue(
      text: '${text.substring(0, start)}${mention.text}$space$rest',
      selection: TextSelection.collapsed(offset: mention.end + 1),
    );
    _mentions = [..._mentions, mention]
      ..sort((a, b) => a.start.compareTo(b.start));
    notifyListeners();
  }

  @override
  set value(TextEditingValue newValue) {
    if (_mentions.isNotEmpty && newValue.text != text) {
      _mentions = _moved(_mentions, text, newValue);
    }
    super.value = newValue;
  }

  /// The mentions after one edit: those behind it move with their text, those
  /// it cut into are ordinary text again.
  static List<Mention> _moved(
    List<Mention> mentions,
    String before,
    TextEditingValue after,
  ) {
    final now = after.text;
    final shorter = before.length < now.length ? before.length : now.length;
    // An edit leaves the caret at its end, so what follows the caret is old
    // text. Comparing letters alone can't tell which "a" of "aa" is new.
    var tail = after.selection.isValid
        ? now.length - after.selection.extentOffset
        : 0;
    if (tail > shorter || !before.endsWith(now.substring(now.length - tail))) {
      tail = 0;
    }
    var head = 0;
    while (head < shorter - tail && before[head] == now[head]) {
      head++;
    }
    while (tail < shorter - head &&
        before[before.length - tail - 1] == now[now.length - tail - 1]) {
      tail++;
    }
    final editEnd = before.length - tail;
    final shift = now.length - before.length;
    return [
      for (final m in mentions)
        if (m.end <= head)
          m
        else if (m.start >= editEnd)
          Mention(userId: m.userId, text: m.text, start: m.start + shift),
    ];
  }

  /// [from] to [to] of the text, with its mentions coloured.
  List<InlineSpan> _spans(int from, int to, TextStyle? style) {
    final spans = <InlineSpan>[];
    var at = from;
    for (final m in _mentions) {
      if (m.start < at || m.end > to) continue;
      if (m.start > at) {
        spans.addAll(ChatEmojiText.spans(text.substring(at, m.start), style));
      }
      spans.add(
        TextSpan(text: m.text, style: style?.merge(hashtagStyle) ?? hashtagStyle),
      );
      at = m.end;
    }
    if (at < to) {
      spans.addAll(ChatEmojiText.spans(text.substring(at, to), style));
    }
    return spans;
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (withComposing && value.composing.isValid && value.isComposingRangeValid) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }

    final text = value.text;
    if (text.isEmpty) {
      return TextSpan(style: style, text: text);
    }

    if (_mentions.isEmpty && !patternRegex.hasMatch(text)) {
      // glueWithRlm: false — span text must equal controller text.
      return ChatEmojiText.rich(text, style);
    }

    final boldStyle = (style ?? const TextStyle()).merge(
      const TextStyle(fontWeight: FontWeight.w800),
    );
    final starStyle = (style ?? const TextStyle()).merge(
      TextStyle(
        fontWeight: FontWeight.w500,
        color: (style?.color ?? Colors.grey).withValues(alpha: 0.45),
      ),
    );

    final children = <InlineSpan>[];
    var start = 0;
    for (final match in patternRegex.allMatches(text)) {
      if (match.start > start) {
        children.addAll(_spans(start, match.start, style));
      }

      final matched = match.group(0)!;
      if (matched.startsWith('#')) {
        children.addAll(
          ChatEmojiText.spans(
            matched,
            style?.merge(hashtagStyle) ?? hashtagStyle,
          ),
        );
      } else if (matched.startsWith('*') && matched.endsWith('*')) {
        children.add(TextSpan(text: '*', style: starStyle));
        children.addAll(_spans(match.start + 1, match.end - 1, boldStyle));
        children.add(TextSpan(text: '*', style: starStyle));
      }

      start = match.end;
    }
    if (start < text.length) {
      children.addAll(_spans(start, text.length, style));
    }

    return TextSpan(style: style, children: children);
  }
}
