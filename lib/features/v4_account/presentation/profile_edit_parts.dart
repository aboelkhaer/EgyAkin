import 'dart:async';

import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_account/data/account_api.dart';
import 'package:egy_akin/features/v4_account/presentation/change_email_sheet.dart';

/// Which profile fields have the words of other doctors to choose from.
ProfileWords? profileWordsOf(String key) => switch (key) {
  'specialty' => ProfileWords.specialty,
  'job' => ProfileWords.job,
  'workingplace' => ProfileWords.workingplace,
  _ => null,
};

/// [options] with what is saved now, when it is not one of them.
List<String> withSavedOption(Iterable<String> options, String? saved) => [
  ...options,
  if (saved != null && saved.isNotEmpty && !options.contains(saved)) saved,
];

/// The address I sign in with. It is not typed over: a sheet asks for the
/// password and a code.
class SignInEmailField extends StatelessWidget {
  const SignInEmailField({
    super.key,
    required this.email,
    required this.onChanged,
  });

  final String email;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      children: [
        Expanded(
          child: Text(
            email,
            key: const ValueKey('sign-in-email'),
            textDirection: TextDirection.ltr,
            textAlign: context.isRTL ? TextAlign.right : TextAlign.left,
            overflow: TextOverflow.ellipsis,
            style: AppText.body.copyWith(color: t.ink),
          ),
        ),
        const SizedBox(width: 8),
        AppButton.secondary(
          key: const ValueKey('change-email'),
          label: context.tr('Change'),
          icon: Icons.edit_outlined,
          onPressed: () async {
            final changed = await showChangeEmailSheet(context);
            if (changed == null) return;
            onChanged(changed);
            if (context.mounted) {
              customSnackBar(
                context: context,
                message: context.tr('Your e-mail was changed'),
              );
            }
          },
        ),
      ],
    );
  }
}

/// A text field that offers, while typing, how other doctors wrote it. Any
/// other word can still be typed.
class ProfileWordField extends StatefulWidget {
  const ProfileWordField({
    super.key,
    required this.words,
    required this.title,
    required this.initialValue,
    required this.onChanged,
    this.validator,
    this.style,
    this.inputFormatters,
    this.api,
  });

  final ProfileWords words;
  final String title;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final String? Function(String?)? validator;
  final TextStyle? style;
  final List<TextInputFormatter>? inputFormatters;
  final AccountApi? api;

  @override
  State<ProfileWordField> createState() => _ProfileWordFieldState();
}

class _ProfileWordFieldState extends State<ProfileWordField> {
  late final _text = TextEditingController(text: widget.initialValue);
  Timer? _wait;
  List<String> _offers = const [];

  AccountApi? get _api =>
      widget.api ??
      (sl.isRegistered<AccountApi>() ? sl<AccountApi>() : null);

  @override
  void dispose() {
    _wait?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _typed(String value) {
    widget.onChanged(value);
    _wait?.cancel();
    final query = value.trim();
    if (query.length < 2) {
      if (_offers.isNotEmpty) setState(() => _offers = const []);
      return;
    }
    _wait = Timer(const Duration(milliseconds: 350), () => _ask(query));
  }

  Future<void> _ask(String query) async {
    try {
      final offers = await _api?.suggestions(widget.words, query) ?? const [];
      if (!mounted || _text.text.trim() != query) return;
      setState(
        () => _offers = [
          for (final offer in offers)
            if (offer != query) offer,
        ].take(5).toList(),
      );
    } catch (_) {
      // Only a help: typing goes on without it.
    }
  }

  void _choose(String offer) {
    _wait?.cancel();
    _text.value = TextEditingValue(
      text: offer,
      selection: TextSelection.collapsed(offset: offer.length),
    );
    widget.onChanged(offer);
    setState(() => _offers = const []);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomTextFormField(
          title: widget.title,
          textFormFieldController: _text,
          style: widget.style,
          textInputType: TextInputType.text,
          textInputAction: TextInputAction.next,
          inputFormatters: widget.inputFormatters,
          validator: widget.validator ?? (_) => null,
          onChanged: _typed,
        ),
        if (_offers.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final offer in _offers)
                  ActionChip(
                    key: ValueKey('offer-$offer'),
                    label: Text(offer),
                    onPressed: () => _choose(offer),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
