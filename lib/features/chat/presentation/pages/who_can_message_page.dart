import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/chat/data/api/chat_v4_api.dart';

import '../../../../exports.dart';

/// Settings → Privacy & Security → who may write to me. A choice is saved as
/// soon as it is pressed.
class WhoCanMessagePage extends StatefulWidget {
  const WhoCanMessagePage({super.key, required this.api});

  final ChatV4Api api;

  static void open(BuildContext context) => unawaited(
    context.pageNavigator.push(
      MaterialPageRoute<void>(
        builder: (_) =>
            NewLookTheme(child: WhoCanMessagePage(api: sl<ChatV4Api>())),
      ),
    ),
  );

  @override
  State<WhoCanMessagePage> createState() => _WhoCanMessagePageState();
}

class _WhoCanMessagePageState extends State<WhoCanMessagePage> {
  WhoCanMessage? _saved;
  WhoCanMessage? _saving;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (!_loading) setState(() => _loading = true);
    WhoCanMessage? saved;
    try {
      saved = await widget.api.whoCanMessage();
    } catch (_) {
      saved = null;
    }
    if (!mounted) return;
    setState(() {
      _saved = saved;
      _loading = false;
    });
  }

  Future<void> _choose(WhoCanMessage choice) async {
    if (_saving != null || choice == _saved) return;
    setState(() => _saving = choice);
    String message;
    try {
      await widget.api.setWhoCanMessage(choice);
      if (!mounted) return;
      _saved = choice;
      message = context.tr('Saved');
    } catch (_) {
      if (!mounted) return;
      message = context.tr(AppStrings.somethingWentWrong);
    }
    setState(() => _saving = null);
    customSnackBar(context: context, message: message);
  }

  static (String, String) _words(WhoCanMessage choice) => switch (choice) {
    WhoCanMessage.everyone => (
      'Everyone',
      'Anyone with an account can start a chat with you.',
    ),
    WhoCanMessage.doctors => (
      'Doctors only',
      'Only doctors can start a chat with you.',
    ),
    WhoCanMessage.users => (
      'Members only',
      'Only accounts that are not doctors can start a chat with you.',
    ),
    WhoCanMessage.nobody => (
      'Nobody',
      'No one can start a chat with you. You can still write to others.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return NLPageScaffold(
      title: context.tr('Who can message me'),
      child: _loading
          ? const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          : _saved == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.tr(AppStrings.somethingWentWrong),
                  style: type.body.copyWith(color: c.text),
                ),
                const SizedBox(height: 12),
                NLSecondaryButton(
                  label: context.tr('Try again'),
                  icon: Icons.refresh_rounded,
                  onPressed: _load,
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.tr(
                    'This is about new private chats. The chats you have now and your groups go on as they are.',
                  ),
                  style: type.body.copyWith(color: c.muted),
                ),
                const SizedBox(height: 12),
                for (final choice in WhoCanMessage.values)
                  // Set long ago by a few accounts; not offered to others.
                  if (choice != WhoCanMessage.users || _saved == choice)
                    _option(choice),
              ],
            ),
    );
  }

  Widget _option(WhoCanMessage choice) {
    final c = context.nl;
    final type = context.nlType;
    final (title, hint) = _words(choice);
    return NLOptionRow(
      key: ValueKey('who-can-message-${choice.value}'),
      selected: (_saving ?? _saved) == choice,
      onTap: _saving == null ? () => _choose(choice) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr(title),
            style: type.label.copyWith(color: c.text),
          ),
          Text(
            context.tr(hint),
            style: type.small.copyWith(color: c.muted),
          ),
        ],
      ),
    );
  }
}
