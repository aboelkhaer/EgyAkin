import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../app/shared/widgets/hashtag_text_editing_controller.dart';
import '../../chat/data/mappers/chat_mappers.dart';
import '../../chat/data/models/chat_api_models.dart';
import '../data/mention_source.dart';

/// Offers names while the doctor types `@…`. The text field shows the offers
/// with a `MentionList` and passes its keys to [onKey].
class MentionPicker extends ChangeNotifier {
  MentionPicker({
    required this.text,
    required MentionSource source,
    this.onInserted,
  }) : _source = source {
    text.addListener(_onText);
  }

  /// The server mentions up to this many doctors in one text.
  static const maxPeople = 20;

  static const _pause = Duration(milliseconds: 300);
  static const _maxOffered = 20;
  static const _maxQuery = 30;

  final HashtagTextEditingController text;
  final MentionSource _source;

  /// Called with the whole text after a name was put in: the field itself
  /// reports only what is typed.
  final ValueChanged<String>? onInserted;

  List<ChatUserModel> _people = const [];
  int _selected = 0;
  int? _dismissedAt;
  int? _start;
  String? _query;
  int _asked = 0;
  Timer? _timer;
  bool _disposed = false;

  /// Empty while there is nothing to offer.
  List<ChatUserModel> get people => _people;
  int get selected => _selected;
  bool get isOpen => _people.isNotEmpty;

  void _onText() {
    final found = _queryAtCaret();
    if (found == null) {
      _dismissedAt = null;
      _start = _query = null;
      return _close();
    }
    final (start, query) = found;
    if (start == _start && query == _query) return;
    _start = start;
    _query = query;
    if (start != _dismissedAt) _dismissedAt = null;
    if (_dismissedAt != null || query.length < _source.minLength) {
      return _close();
    }
    _timer?.cancel();
    final asked = ++_asked;
    // Members of a chat are at hand: no need to wait for more letters.
    _timer = Timer(_source.minLength == 0 ? Duration.zero : _pause, () async {
      final people = await _source.find(query);
      if (_disposed || asked != _asked) return;
      _people = people.take(_maxOffered).toList();
      _selected = 0;
      notifyListeners();
    });
  }

  /// Where the `@` before the caret is and what follows it, or null when the
  /// doctor is not writing a name.
  (int, String)? _queryAtCaret() {
    final caret = text.selection;
    if (!caret.isValid || !caret.isCollapsed) return null;
    final before = text.text.substring(0, caret.baseOffset);
    final at = before.lastIndexOf('@');
    if (at < 0 || (at > 0 && _wordEnd.hasMatch(before.substring(0, at)))) {
      return null;
    }
    final query = before.substring(at + 1);
    if (query.length > _maxQuery ||
        query.startsWith(' ') ||
        query.contains('\n') ||
        ' '.allMatches(query).length > 2) {
      return null;
    }
    if (text.mentions.any((m) => m.start == at)) return null;
    if ({for (final m in text.mentions) m.userId}.length >= maxPeople) {
      return null;
    }
    return (at, query);
  }

  /// A letter or digit right before the `@`, as in an e-mail address.
  static final _wordEnd = RegExp(r'[\p{L}\p{N}_.]$', unicode: true);

  void _close() {
    _timer?.cancel();
    _asked++;
    if (_people.isEmpty) return;
    _people = const [];
    _selected = 0;
    notifyListeners();
  }

  /// Hides the offers until the next `@`.
  void dismiss() {
    _dismissedAt = _start;
    _close();
  }

  void pick(ChatUserModel person) {
    final start = _start;
    final id = person.id;
    if (start == null || id == null) return;
    text.insertMention(
      userId: id,
      name: ChatMappers.userDisplayName(person),
      start: start,
    );
    onInserted?.call(text.text);
  }

  KeyEventResult onKey(KeyEvent event) {
    if (!isOpen || event is KeyUpEvent) return KeyEventResult.ignored;
    // An IME uses the same keys on what it is composing.
    final composing = text.value.composing;
    final imeOpen = composing.isValid && !composing.isCollapsed;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown when !imeOpen:
        _select(1);
      case LogicalKeyboardKey.arrowUp when !imeOpen:
        _select(-1);
      case LogicalKeyboardKey.enter ||
              LogicalKeyboardKey.numpadEnter ||
              LogicalKeyboardKey.tab
          when !imeOpen:
        pick(_people[_selected]);
      case LogicalKeyboardKey.escape:
        dismiss();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _select(int step) {
    _selected = (_selected + step) % _people.length;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    text.removeListener(_onText);
    super.dispose();
  }
}
