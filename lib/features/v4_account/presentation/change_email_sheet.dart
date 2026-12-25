import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_account/data/account_api.dart';
import 'package:egy_akin/features/v4_centers/presentation/widgets/choice_row.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/latin_digits_formatter.dart';

/// Changes the address I sign in with: my password, then the code that was
/// sent to the new address. Answers the new address, or null.
Future<String?> showChangeEmailSheet(BuildContext context, {AccountApi? api}) =>
    showCentersSheet<String>(
      context,
      builder: (_) => ChangeEmailSheet(api: api ?? sl<AccountApi>()),
    );

class ChangeEmailSheet extends StatefulWidget {
  const ChangeEmailSheet({super.key, required this.api});

  final AccountApi api;

  @override
  State<ChangeEmailSheet> createState() => _ChangeEmailSheetState();
}

class _ChangeEmailSheetState extends State<ChangeEmailSheet> {
  static const _codeLength = 4;

  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();

  /// Null until the server says; an account made with Google or Apple has no
  /// password to ask for.
  bool? _needsPassword;

  /// The address that has a code; null while the first step shows.
  String? _sentTo;
  bool _busy = false;
  Object? _problem;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _problem = null);
    try {
      final account = await widget.api.email();
      if (mounted) setState(() => _needsPassword = account.needsPassword);
    } catch (e) {
      if (mounted) setState(() => _problem = e);
    }
  }

  Future<void> _run(Future<void> Function() step) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await step();
    } catch (e) {
      if (mounted) setState(() => _problem = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final email = _email.text.trim();
    await _run(() async {
      await widget.api.requestEmailChange(
        email,
        password: _needsPassword! ? _password.text : null,
      );
      if (!mounted) return;
      setState(() {
        _code.clear();
        _sentTo = email;
      });
    });
  }

  Future<void> _confirm() async {
    final email = _sentTo!;
    if (_code.text.length != _codeLength) return;
    await _run(() async {
      await widget.api.confirmEmailChange(email, _code.text);
      if (mounted) Navigator.of(context).pop(email);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final sentTo = _sentTo;
    final needsPassword = _needsPassword;
    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('Change e-mail'),
              style: type.heading2.copyWith(color: c.text),
            ),
            const SizedBox(height: 6),
            Text(
              sentTo == null
                  ? context.tr(
                      'You sign in with this address. It changes only after you enter the code that we send to the new one.',
                    )
                  : context
                        .tr('Enter the code that we sent to {email}.')
                        .replaceAll('{email}', '\u2068$sentTo\u2069'),
              style: type.small.copyWith(color: c.muted),
            ),
            const SizedBox(height: 16),
            if (needsPassword == null && _problem == null)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (needsPassword == null)
              NLSecondaryButton(
                label: context.tr(AppStrings.tryAgain),
                leading: Icon(Icons.refresh_rounded, size: 18, color: c.text),
                onPressed: _load,
              )
            else if (sentTo == null)
              ..._firstStep(context, needsPassword)
            else
              ..._secondStep(context),
            if (_problem case final problem?) ...[
              const SizedBox(height: 12),
              Text(
                centersErrorText(context, problem),
                key: const ValueKey('change-email-problem'),
                style: type.small.copyWith(color: c.danger),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _firstStep(BuildContext context, bool needsPassword) => [
    NLTextField(
      key: const ValueKey('change-email-address'),
      label: context.tr('New e-mail'),
      controller: _email,
      keyboardType: TextInputType.emailAddress,
      ltr: true,
      validator: (v) => AppValidators.emailValidator((v ?? '').trim()),
    ),
    if (needsPassword) ...[
      const SizedBox(height: 12),
      NLTextField(
        key: const ValueKey('change-email-password'),
        label: context.tr(AppStrings.password),
        controller: _password,
        obscureText: true,
        showObscureToggle: true,
        ltr: true,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => _sendCode(),
        validator: (v) =>
            (v ?? '').isEmpty ? context.tr('Enter your password') : null,
      ),
    ],
    const SizedBox(height: 16),
    NLPrimaryButton(
      key: const ValueKey('change-email-send'),
      label: context.tr('Send the code'),
      icon: Icons.mark_email_unread_outlined,
      arrow: false,
      loading: _busy,
      onPressed: _sendCode,
    ),
  ];

  List<Widget> _secondStep(BuildContext context) => [
    NLTextField(
      key: const ValueKey('change-email-code'),
      label: context.tr('Code'),
      controller: _code,
      keyboardType: TextInputType.number,
      ltr: true,
      autofocus: true,
      textInputAction: TextInputAction.done,
      inputFormatters: [
        const LatinDigitsFormatter(),
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(_codeLength),
      ],
      onChanged: (_) => setState(() {}),
      onFieldSubmitted: (_) => _confirm(),
    ),
    const SizedBox(height: 16),
    NLPrimaryButton(
      key: const ValueKey('change-email-confirm'),
      label: context.tr('Change e-mail'),
      icon: Icons.check_rounded,
      arrow: false,
      loading: _busy,
      onPressed: _code.text.length == _codeLength ? _confirm : null,
    ),
    const SizedBox(height: 8),
    NLSecondaryButton(
      label: context.tr('Use another address'),
      leading: Icon(Icons.edit_outlined, size: 18, color: context.nl.text),
      onPressed: _busy
          ? null
          : () => setState(() {
              _sentTo = null;
              _problem = null;
            }),
    ),
  ];
}
