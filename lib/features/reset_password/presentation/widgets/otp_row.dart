import 'package:egy_akin/app/theme/new_look/new_look.dart';

import 'package:egy_akin/features/v4_form/domain/number_normalizer.dart';

import '../../../../exports.dart';

/// Invisible marker so soft-keyboard backspace still fires [onChanged]
/// when the OTP box looks empty.
const String _otpMarker = '\u200b';

/// Digits only, Arabic ones as 0–9, with the marker kept.
class _CodeDigits extends TextInputFormatter {
  const _CodeDigits();

  static final _other = RegExp('[^0-9$_otpMarker]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = NumberNormalizer.latinDigits(
      newValue.text,
    ).replaceAll(_other, '');
    if (text == newValue.text) return newValue;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class OTPRow extends StatefulWidget {
  final Key formKey;
  final FocusNode? firstOTPFocusNode;
  final FocusNode? secondOTPFocusNode;
  final FocusNode? thirdOTPFocusNode;
  final FocusNode? fourthOTPFocusNode;
  final Function(String) firstOTPOnChanged;
  final Function(String) secondOTPOnChanged;
  final Function(String) thirdOTPOnChanged;
  final Function(String) fourthOTPOnChanged;
  final String? Function(String?) firstOTPValidator;
  final String? Function(String?) secondOTPValidator;
  final String? Function(String?) thirdOTPValidator;
  final String? Function(String?) fourthOTPValidator;

  /// Draws the boxes in the new look (needs a [NewLookTheme] above). Input,
  /// focus and backspace behave the same either way.
  final bool newLook;

  /// The fourth digit is in, or Enter was pressed.
  final VoidCallback? onDone;

  const OTPRow({
    super.key,
    required this.formKey,
    this.firstOTPFocusNode,
    this.secondOTPFocusNode,
    this.thirdOTPFocusNode,
    this.fourthOTPFocusNode,
    required this.firstOTPOnChanged,
    required this.secondOTPOnChanged,
    required this.thirdOTPOnChanged,
    required this.fourthOTPOnChanged,
    required this.firstOTPValidator,
    required this.secondOTPValidator,
    required this.thirdOTPValidator,
    required this.fourthOTPValidator,
    this.newLook = false,
    this.onDone,
  });

  @override
  State<OTPRow> createState() => _OTPRowState();
}

class _OTPRowState extends State<OTPRow> {
  late final FocusNode _pin1Focus;
  late final FocusNode _pin2Focus;
  late final FocusNode _pin3Focus;
  late final FocusNode _pin4Focus;

  late final bool _ownsPin1;
  late final bool _ownsPin2;
  late final bool _ownsPin3;
  late final bool _ownsPin4;

  late final TextEditingController _pin1Controller;
  late final TextEditingController _pin2Controller;
  late final TextEditingController _pin3Controller;
  late final TextEditingController _pin4Controller;

  @override
  void initState() {
    super.initState();
    _ownsPin1 = widget.firstOTPFocusNode == null;
    _ownsPin2 = widget.secondOTPFocusNode == null;
    _ownsPin3 = widget.thirdOTPFocusNode == null;
    _ownsPin4 = widget.fourthOTPFocusNode == null;

    _pin1Focus = widget.firstOTPFocusNode ?? FocusNode();
    _pin2Focus = widget.secondOTPFocusNode ?? FocusNode();
    _pin3Focus = widget.thirdOTPFocusNode ?? FocusNode();
    _pin4Focus = widget.fourthOTPFocusNode ?? FocusNode();

    _pin1Controller = TextEditingController(text: _otpMarker);
    _pin2Controller = TextEditingController(text: _otpMarker);
    _pin3Controller = TextEditingController(text: _otpMarker);
    _pin4Controller = TextEditingController(text: _otpMarker);

    _attachFocusListener(_pin1Focus, _pin1Controller);
    _attachFocusListener(_pin2Focus, _pin2Controller);
    _attachFocusListener(_pin3Focus, _pin3Controller);
    _attachFocusListener(_pin4Focus, _pin4Controller);
  }

  void _attachFocusListener(
    FocusNode focus,
    TextEditingController controller,
  ) {
    focus.addListener(() {
      if (!focus.hasFocus) return;
      final digit = _digitOf(controller.text);
      controller.value = TextEditingValue(
        text: '$_otpMarker$digit',
        selection: TextSelection(
          baseOffset: 0,
          extentOffset: '$_otpMarker$digit'.length,
        ),
      );
    });
  }

  String _digitOf(String raw) => raw.replaceAll(_otpMarker, '');

  void _setMarked(
    TextEditingController controller, {
    required String digit,
  }) {
    final text = '$_otpMarker$digit';
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _handleChanged({
    required String value,
    required TextEditingController controller,
    required Function(String) onChanged,
    FocusNode? next,
    FocusNode? previous,
  }) {
    final cleaned = _digitOf(value);

    if (cleaned.isEmpty) {
      // Marker deleted (field looked empty) → move to previous.
      // Digit cleared but marker remains → stay on this field.
      final markerDeleted = value.isEmpty;
      _setMarked(controller, digit: '');
      onChanged('');
      if (markerDeleted) {
        previous?.requestFocus();
      }
      return;
    }

    if (cleaned.length >= 4) {
      _fill(cleaned.substring(cleaned.length - 4));
      return;
    }

    final digit = cleaned.substring(cleaned.length - 1);
    _setMarked(controller, digit: digit);
    onChanged(digit);
    if (next != null) {
      next.requestFocus();
    } else {
      // Last OTP field filled — dismiss keyboard.
      FocusManager.instance.primaryFocus?.unfocus();
      _done();
    }
  }

  /// A pasted or suggested code: one digit in each box.
  void _fill(String code) {
    for (final (i, (controller, onChanged)) in [
      (_pin1Controller, widget.firstOTPOnChanged),
      (_pin2Controller, widget.secondOTPOnChanged),
      (_pin3Controller, widget.thirdOTPOnChanged),
      (_pin4Controller, widget.fourthOTPOnChanged),
    ].indexed) {
      _setMarked(controller, digit: code[i]);
      onChanged(code[i]);
    }
    FocusManager.instance.primaryFocus?.unfocus();
    _done();
  }

  /// Once the page has drawn the last digit, and only with all four in.
  void _done() {
    final done = widget.onDone;
    if (done == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final full = [
        _pin1Controller,
        _pin2Controller,
        _pin3Controller,
        _pin4Controller,
      ].every((c) => _digitOf(c.text).isNotEmpty);
      if (full) done();
    });
  }

  String? _wrapValidator(String? Function(String?) validator, String? value) {
    final error = validator(_digitOf(value ?? ''));
    if (widget.newLook) _noteError(error);
    return error;
  }

  /// New look: one message under the row, from the boxes' own validators.
  final ValueNotifier<String?> _rowError = ValueNotifier(null);
  bool _errorQueued = false;
  String? _pendingError;

  void _noteError(String? error) {
    // Validators run box by box; keep the first message of this pass.
    if (!_errorQueued) {
      _errorQueued = true;
      _pendingError = error;
      scheduleMicrotask(() {
        _errorQueued = false;
        if (mounted) _rowError.value = _pendingError;
      });
    } else {
      _pendingError ??= error;
    }
  }

  @override
  void dispose() {
    if (_ownsPin1) _pin1Focus.dispose();
    if (_ownsPin2) _pin2Focus.dispose();
    if (_ownsPin3) _pin3Focus.dispose();
    if (_ownsPin4) _pin4Focus.dispose();
    _pin1Controller.dispose();
    _pin2Controller.dispose();
    _pin3Controller.dispose();
    _pin4Controller.dispose();
    _rowError.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final row = Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisAlignment: widget.newLook
              ? MainAxisAlignment.center
              : MainAxisAlignment.spaceEvenly,
          spacing: widget.newLook ? 12 : 0,
          children: [
            _otpBox(
              controller: _pin1Controller,
              focusNode: _pin1Focus,
              autoFocus: true,
              onChanged: (value) => _handleChanged(
                value: value,
                controller: _pin1Controller,
                onChanged: widget.firstOTPOnChanged,
                next: _pin2Focus,
              ),
              validator: widget.firstOTPValidator,
            ),
            _otpBox(
              controller: _pin2Controller,
              focusNode: _pin2Focus,
              onChanged: (value) => _handleChanged(
                value: value,
                controller: _pin2Controller,
                onChanged: widget.secondOTPOnChanged,
                next: _pin3Focus,
                previous: _pin1Focus,
              ),
              validator: widget.secondOTPValidator,
            ),
            _otpBox(
              controller: _pin3Controller,
              focusNode: _pin3Focus,
              onChanged: (value) => _handleChanged(
                value: value,
                controller: _pin3Controller,
                onChanged: widget.thirdOTPOnChanged,
                next: _pin4Focus,
                previous: _pin2Focus,
              ),
              validator: widget.thirdOTPValidator,
            ),
            _otpBox(
              controller: _pin4Controller,
              focusNode: _pin4Focus,
              textInputAction: TextInputAction.done,
              onChanged: (value) => _handleChanged(
                value: value,
                controller: _pin4Controller,
                onChanged: widget.fourthOTPOnChanged,
                previous: _pin3Focus,
              ),
              validator: widget.fourthOTPValidator,
            ),
          ],
        ),
      );
    if (!widget.newLook) return Form(key: widget.formKey, child: row);
    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          row,
          ValueListenableBuilder<String?>(
            valueListenable: _rowError,
            builder: (context, error, _) => error == null
                ? const SizedBox.shrink()
                : NLFieldMessage(
                    key: const ValueKey('nl-otp-error'),
                    text: error,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _otpBox({
    required TextEditingController controller,
    required FocusNode focusNode,
    required Function(String) onChanged,
    required String? Function(String?) validator,
    bool autoFocus = false,
    TextInputAction textInputAction = TextInputAction.next,
  }) {
    if (widget.newLook) {
      return _newLookBox(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        validator: validator,
        autoFocus: autoFocus,
        textInputAction: textInputAction,
      );
    }
    return SizedBox(
      height: 70,
      width: 60,
      child: CustomTextFormField(
        title: '',
        textFormFieldController: controller,
        textInputType: TextInputType.number,
        textInputAction: textInputAction,
        isOTP: true,
        autoFocus: autoFocus,
        focusNode: focusNode,
        onSave: (_) {},
        onChanged: onChanged,
        validator: (value) => _wrapValidator(validator, value),
        textAlign: TextAlign.center,
        // A longer text is a pasted code.
        maxLength: null,
        style: Theme.of(context).textTheme.titleLarge,
        inputFormatters: [
          const _CodeDigits(),
        ],
      ),
    );
  }

  Widget _newLookBox({
    required TextEditingController controller,
    required FocusNode focusNode,
    required Function(String) onChanged,
    required String? Function(String?) validator,
    required bool autoFocus,
    required TextInputAction textInputAction,
  }) {
    final c = context.nl;
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          borderSide: BorderSide(color: color, width: width),
        );
    return SizedBox(
      width: 60,
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autoFocus,
        keyboardType: TextInputType.number,
        textInputAction: textInputAction,
        textAlign: TextAlign.center,
        autofillHints: const [AutofillHints.oneTimeCode],
        onFieldSubmitted: (_) => _done(),
        cursorColor: c.accent,
        style: const TextStyle(
          fontFamily: NewLookFonts.mono,
          fontSize: 24,
          fontWeight: FontWeight.w500,
          height: 1.2,
        ).copyWith(color: c.text),
        inputFormatters: [
          const _CodeDigits(),
        ],
        onChanged: onChanged,
        validator: (value) => _wrapValidator(validator, value),
        // The form shows one message under the row instead.
        errorBuilder: (_, __) => const SizedBox.shrink(),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: c.field,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          border: border(c.fieldBorder),
          enabledBorder: border(c.fieldBorder),
          focusedBorder: border(context.nlFocus, 2),
          errorBorder: border(c.danger),
          focusedErrorBorder: border(c.danger, 2),
        ),
      ),
    );
  }
}
