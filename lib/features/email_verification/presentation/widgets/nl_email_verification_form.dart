import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';

/// Email verification content in the new look, shared by the phone page
/// and the desktop card: where the code went, the four boxes, Confirm and
/// the resend countdown. Only draws; the page wires the cubit.
class NLEmailVerificationForm extends StatefulWidget {
  const NLEmailVerificationForm({
    super.key,
    required this.email,
    required this.codeField,
    required this.isSendingCode,
    required this.isConfirming,
    required this.canResend,
    required this.isBusy,
    required this.formattedTime,
    required this.onSaveEmail,
    required this.onConfirm,
    required this.onResend,
    this.error,
    this.codeComplete = true,
    this.codeNotSent = false,
    this.showTitle = true,
  });

  /// Off where the page's own bar already says it.
  final bool showTitle;

  final String email;
  final Widget codeField;
  final bool isSendingCode;
  final bool isConfirming;
  final bool canResend;
  final bool isBusy;
  final String formattedTime;

  /// Puts [email] right and sends a code to the new one. Answers the reason
  /// when it can't.
  final Future<String?> Function(String email) onSaveEmail;
  final VoidCallback onConfirm;
  final VoidCallback onResend;

  /// The code could not be sent: the page doesn't say that it was.
  final bool codeNotSent;

  /// All four digits are in; Confirm waits for them.
  final bool codeComplete;

  /// Last server error, shown above Confirm.
  final String? error;

  @override
  State<NLEmailVerificationForm> createState() =>
      _NLEmailVerificationFormState();
}

class _NLEmailVerificationFormState extends State<NLEmailVerificationForm> {
  final _emailForm = GlobalKey<FormState>();

  /// The new address while it is being typed; null when it is not.
  TextEditingController? _editing;
  bool _saving = false;
  String? _refused;

  @override
  void dispose() {
    _editing?.dispose();
    super.dispose();
  }

  void _edit() => setState(() {
    _editing = TextEditingController(text: widget.email);
    _refused = null;
  });

  void _stopEditing() {
    final field = _editing;
    setState(() => _editing = null);
    WidgetsBinding.instance.addPostFrameCallback((_) => field?.dispose());
  }

  Future<void> _save() async {
    final field = _editing;
    if (field == null || _saving) return;
    setState(() => _refused = null);
    if (!(_emailForm.currentState?.validate() ?? false)) return;
    final email = field.text.trim();
    if (email.toLowerCase() == widget.email.trim().toLowerCase()) {
      _stopEditing();
      return;
    }
    setState(() => _saving = true);
    final reason = await widget.onSaveEmail(email);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _refused = reason;
    });
    if (reason == null) _stopEditing();
  }

  Widget _emailEditor(TextEditingController field) => Form(
    key: _emailForm,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        NLTextField(
          key: const ValueKey('verify-new-email'),
          label: context.tr('The right e-mail'),
          required: true,
          controller: field,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          autofocus: true,
          ltr: true,
          reserveError: true,
          below: _refused == null ? null : NLFieldMessage(text: _refused!),
          onChanged: (_) {
            if (_refused != null) setState(() => _refused = null);
          },
          validator: AppValidators.emailValidator,
          onFieldSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 4),
        NLPrimaryButton(
          key: const ValueKey('verify-save-email'),
          label: context.tr('Save and send a new code'),
          icon: Icons.forward_to_inbox_rounded,
          loading: _saving,
          loadingLabel: context.tr(AppStrings.nlSaving),
          onPressed: _save,
        ),
        const SizedBox(height: 4),
        Center(
          child: NLLink(
            key: const ValueKey('verify-keep-email'),
            label: context.tr(AppStrings.cancel),
            icon: Icons.close_rounded,
            onTap: () {
              if (!_saving) _stopEditing();
            },
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final error = widget.error;
    final editing = _editing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showTitle) ...[
          Semantics(
            header: true,
            child: Text(
              context.tr(AppStrings.verifyYourEmail),
              style: type.heading1.copyWith(color: c.text),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (editing != null) ...[
          _emailEditor(editing),
        ] else ...[
          NLCodeSentTo(
            prefix: context.tr(
              widget.isSendingCode
                  ? AppStrings.nlSendingCode
                  : widget.codeNotSent
                  ? 'We send the code to'
                  : AppStrings.nlCodeSentTo,
            ),
            email: widget.email,
            changeLabel: context.tr(AppStrings.nlChange),
            changeKey: const ValueKey('change-email'),
            onChange: _edit,
          ),
          if (!widget.codeNotSent) ...[
            const SizedBox(height: 10),
            const NLCodeHint(),
          ],
          const SizedBox(height: 24),
          NLFieldLabel(context.tr(AppStrings.nlEnterTheCode), required: true),
          const SizedBox(height: 10),
          widget.codeField,
          if (error != null && error.isNotEmpty)
            NLFieldMessage(
              key: const ValueKey('email-verification-error'),
              text: error,
              icon: Icons.warning_amber_rounded,
            )
          else
            const NLFieldMessageSpace(),
          const SizedBox(height: 4),
          NLPrimaryButton(
            key: const ValueKey('email-verification-confirm'),
            label: context.tr(AppStrings.confirm),
            loadingLabel: context.tr(AppStrings.nlCheckingCode),
            loading: widget.isConfirming,
            icon: Icons.check_rounded,
            keepLine: true,
            missing: [if (!widget.codeComplete) context.tr('Code')],
            onPressed: widget.onConfirm,
          ),
          const SizedBox(height: 8),
          NLResendRow(
            canResend: widget.canResend,
            busy: widget.isBusy,
            waitLabel: context.tr(AppStrings.nlResendCodeIn),
            time: widget.formattedTime,
            resendLabel: context.tr(AppStrings.nlResendCode),
            resendKey: const ValueKey('email-verification-resend'),
            onResend: widget.onResend,
          ),
        ],
      ],
    );
  }
}
