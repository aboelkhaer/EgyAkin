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
  String _current = '';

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
      if (mounted) {
        setState(() {
          _needsPassword = account.needsPassword;
          _current = account.email;
        });
      }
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
    final sentTo = _sentTo;
    final needsPassword = _needsPassword;
    final (stage, body) = needsPassword == null && _problem == null
        ? (
            'loading',
            [
              const NLSkeleton(
                kind: NLSkeletonKind.form,
                count: 2,
                padding: EdgeInsets.zero,
                framed: false,
              ),
            ],
          )
        : needsPassword == null
        ? (
            'failed',
            [
              ?_notice(context),
              const SizedBox(height: 12),
              NLSecondaryButton(
                label: context.tr(AppStrings.tryAgain),
                leading: Icon(Icons.refresh_rounded, size: 18, color: c.text),
                onPressed: _load,
              ),
            ],
          )
        : sentTo == null
        ? ('address', _firstStep(context, needsPassword))
        : ('code', _secondStep(context));
    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Banner(
              step: sentTo == null ? 1 : 2,
              text: sentTo == null
                  ? context.tr(
                      'You sign in with this address. It changes only after you enter the code that we send to the new one.',
                    )
                  : context
                        .tr('Enter the code that we sent to {email}.')
                        .replaceAll('{email}', '\u2068$sentTo\u2069'),
            ),
            const SizedBox(height: 16),
            AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.topCenter,
                  children: [...previous, ?current],
                ),
                child: Column(
                  key: ValueKey(stage),
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: body,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget? _notice(BuildContext context) {
    final problem = _problem;
    if (problem == null) return null;
    final c = context.nl;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.dangerFill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded, size: 18, color: c.danger),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              centersErrorText(context, problem),
              key: const ValueKey('change-email-problem'),
              style: context.nlType.small.copyWith(
                fontSize: 13,
                color: c.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _firstStep(BuildContext context, bool needsPassword) => [
    if (_current.isNotEmpty) ...[
      _CurrentEmail(_current),
      const SizedBox(height: 14),
    ],
    NLTextField(
      key: const ValueKey('change-email-address'),
      label: context.tr('New e-mail'),
      controller: _email,
      icon: Icons.alternate_email_rounded,
      soft: true,
      hint: 'name@example.com',
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      textInputAction: needsPassword
          ? TextInputAction.next
          : TextInputAction.done,
      onFieldSubmitted: needsPassword ? null : (_) => _sendCode(),
      ltr: true,
      validator: (v) => AppValidators.emailValidator((v ?? '').trim()),
    ),
    if (needsPassword) ...[
      const SizedBox(height: 12),
      NLTextField(
        key: const ValueKey('change-email-password'),
        label: context.tr(AppStrings.password),
        controller: _password,
        icon: Icons.lock_outline_rounded,
        soft: true,
        obscureText: true,
        showObscureToggle: true,
        ltr: true,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => _sendCode(),
        validator: (v) =>
            (v ?? '').isEmpty ? context.tr('Enter your password') : null,
      ),
    ],
    ?_notice(context),
    const SizedBox(height: 18),
    NLPrimaryButton(
      key: const ValueKey('change-email-send'),
      label: context.tr('Send the code'),
      icon: Icons.send_rounded,
      arrow: false,
      height: 50,
      fontSize: 16,
      loading: _busy,
      onPressed: _sendCode,
    ),
  ];

  List<Widget> _secondStep(BuildContext context) => [
    _CodeBoxes(
      key: const ValueKey('change-email-code'),
      controller: _code,
      length: _codeLength,
      onChanged: () => setState(() {}),
      onDone: _confirm,
    ),
    ?_notice(context),
    const SizedBox(height: 18),
    NLPrimaryButton(
      key: const ValueKey('change-email-confirm'),
      label: context.tr('Change e-mail'),
      icon: Icons.check_rounded,
      arrow: false,
      height: 50,
      fontSize: 16,
      loading: _busy,
      onPressed: _code.text.length == _codeLength ? _confirm : null,
    ),
    const SizedBox(height: 8),
    NLSecondaryButton(
      label: context.tr('Use another address'),
      height: 46,
      fontSize: 14.5,
      leading: Icon(Icons.edit_outlined, size: 17, color: context.nl.text),
      onPressed: _busy
          ? null
          : () => setState(() {
              _sentTo = null;
              _problem = null;
            }),
    ),
  ];
}

/// The wine top of the sheet: what it does and which step this is.
class _Banner extends StatelessWidget {
  const _Banner({required this.step, required this.text});

  final int step;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final ink = c.onPrimary;
    Widget ring(double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ink.withValues(alpha: .1), width: 1.2),
      ),
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: c.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          PositionedDirectional(end: -50, top: -60, child: ring(170)),
          PositionedDirectional(end: -15, top: -25, child: ring(100)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: ink.withValues(alpha: .14),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: ink.withValues(alpha: .18)),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        child: Icon(
                          step == 1
                              ? Icons.mail_outline_rounded
                              : Icons.mark_email_read_outlined,
                          key: ValueKey(step),
                          size: 22,
                          color: ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              context.tr('Change e-mail'),
                              style: type.heading2.copyWith(
                                fontSize: 19,
                                color: ink,
                              ),
                            ),
                          ),
                          Text(
                            context
                                .tr('Step {step} of 2: {name}')
                                .replaceAll('{step}', '$step')
                                .replaceAll(
                                  '{name}',
                                  context.tr(step == 1 ? 'New e-mail' : 'Code'),
                                ),
                            style: type.small.copyWith(
                              fontSize: 12.5,
                              color: ink.withValues(alpha: .75),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  text,
                  style: type.small.copyWith(
                    fontSize: 13,
                    height: 1.45,
                    color: ink.withValues(alpha: .88),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  spacing: 6,
                  children: [
                    for (final n in [1, 2])
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          height: 4,
                          decoration: BoxDecoration(
                            color: ink.withValues(alpha: n <= step ? .95 : .22),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentEmail extends StatelessWidget {
  const _CurrentEmail(this.email);

  final String email;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.hairline),
      ),
      child: Row(
        children: [
          const NLIconTile(Icons.person_outline_rounded, size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Current e-mail'),
                  style: type.small.copyWith(fontSize: 12, color: c.muted),
                ),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: type.label.copyWith(fontSize: 14, color: c.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One box for each digit, typed into a single field so pasting and the
/// keyboard's code suggestion work.
class _CodeBoxes extends StatefulWidget {
  const _CodeBoxes({
    super.key,
    required this.controller,
    required this.length,
    required this.onChanged,
    required this.onDone,
  });

  final TextEditingController controller;
  final int length;
  final VoidCallback onChanged;
  final VoidCallback onDone;

  @override
  State<_CodeBoxes> createState() => _CodeBoxesState();
}

class _CodeBoxesState extends State<_CodeBoxes> {
  final _focus = FocusNode();

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final digits = LatinDigitsFormatter.digits(data?.text ?? '');
    if (digits.isEmpty) return;
    final code = digits.length > widget.length
        ? digits.substring(0, widget.length)
        : digits;
    widget.controller.value = TextEditingValue(
      text: code,
      selection: TextSelection.collapsed(offset: code.length),
    );
    widget.onChanged();
  }

  List<TextInputFormatter> get _formatters => [
    const LatinDigitsFormatter(),
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(widget.length),
  ];

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr('Code'),
          style: type.label.copyWith(fontSize: 13.5, color: c.text),
        ),
        const SizedBox(height: 8),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            children: [
              ExcludeSemantics(
                child: ListenableBuilder(
                  listenable: Listenable.merge([widget.controller, _focus]),
                  builder: (context, _) {
                    final code = widget.controller.text;
                    return Row(
                      spacing: 10,
                      children: [
                        for (var i = 0; i < widget.length; i++)
                          Expanded(child: _box(context, code, i)),
                      ],
                    );
                  },
                ),
              ),
              Positioned.fill(
                child: GestureDetector(
                  onLongPress: _paste,
                  child: Opacity(
                    opacity: 0,
                    alwaysIncludeSemantics: true,
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focus,
                      autofocus: true,
                      showCursor: false,
                      enableInteractiveSelection: false,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      textAlignVertical: TextAlignVertical.center,
                      decoration: InputDecoration(
                        labelText: context.tr('Code'),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 18,
                        ),
                      ),
                      inputFormatters: _formatters,
                      onTap: () =>
                          widget.controller.selection = TextSelection.collapsed(
                            offset: widget.controller.text.length,
                          ),
                      onChanged: (_) => widget.onChanged(),
                      onSubmitted: (_) => widget.onDone(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _box(BuildContext context, String code, int i) {
    final c = context.nl;
    final filled = i < code.length;
    final active =
        _focus.hasFocus &&
        i == (code.length < widget.length ? code.length : widget.length - 1);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled
            ? c.accent.withValues(alpha: c.isDark ? .12 : .05)
            : c.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active
              ? context.nlFocus
              : filled
              ? c.accent.withValues(alpha: .35)
              : c.border,
          width: active ? 1.8 : 1,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 140),
        transitionBuilder: (child, t) =>
            ScaleTransition(scale: t, child: child),
        child: Text(
          filled ? code[i] : '',
          key: ValueKey(filled ? code[i] : ''),
          style: context.nlType.heading2.copyWith(
            fontFamily: NewLookFonts.mono,
            fontSize: 24,
            color: c.text,
          ),
        ),
      ),
    );
  }
}
