import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/theme/new_look/new_look_theme.dart';

import '../../exports.dart';

/// Draws every [CustomTextFormField] below it in the new look.
class NewLookFields extends InheritedWidget {
  const NewLookFields({super.key, this.focusColor, required super.child});

  /// The border of the field being typed in, on a coloured header; the blue
  /// of the other fields when null.
  final Color? focusColor;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NewLookFields>() != null;

  /// The box of a field in the new look.
  static InputDecoration decoration(
    BuildContext context, {
    String? hint,
    Widget? prefix,
    Widget? suffix,
    BoxConstraints? prefixConstraints,
  }) {
    final c = context.nl;
    final focus = context
        .dependOnInheritedWidgetOfExactType<NewLookFields>()
        ?.focusColor;
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: c.background,
      hintText: hint,
      hintStyle: textStyle(context).copyWith(color: c.muted),
      counterText: '',
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      errorMaxLines: 3,
      errorStyle: context.nlType.small.copyWith(fontSize: 12.5, color: c.danger),
      border: border(c.border),
      enabledBorder: border(c.border),
      disabledBorder: border(c.hairline),
      focusedBorder: border(focus ?? context.nlFocus, 1.5),
      errorBorder: border(c.danger),
      focusedErrorBorder: border(c.danger, 1.5),
      prefixIcon: prefix,
      prefixIconConstraints: prefix == null
          ? null
          : prefixConstraints ??
                const BoxConstraints(minWidth: 44, minHeight: 44),
      suffixIcon: suffix,
      suffixIconConstraints: suffix == null
          ? null
          : const BoxConstraints(minWidth: 44, minHeight: 44),
    );
  }

  static TextStyle textStyle(BuildContext context) => context.nlType.body
      .copyWith(fontSize: 15, height: 1.35, color: context.nl.text);

  @override
  bool updateShouldNotify(NewLookFields oldWidget) =>
      focusColor != oldWidget.focusColor;
}

class CustomTextFormField extends StatefulWidget {
  final String title;
  final TextEditingController? textFormFieldController;
  final TextInputType textInputType;
  final VoidCallback? visiblePasswordIconFunction;
  final VoidCallback? unVisiblePasswordIconFunction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final List<TextInputFormatter>? inputFormatters;
  final bool enableSuggestions;
  final BoxConstraints? prefixIconConstraints;
  final String? initialValue;

  /// Lets a long error take this many lines; null keeps one, tightly set.
  final int? errorMaxLines;
  final int? maxLines;
  final int? minLines;
  final Widget? prefixIcon;
  final Widget? suffix;
  final bool? visiblePasswordIcon;
  final TextInputAction? textInputAction;
  final bool isSearchIconInCenter;
  final FocusNode? focusNode;
  final bool isCommunitySearch;
  final bool autoFocus;
  final bool enabled;
  final TextAlign textAlign;
  final bool obscureText;
  final bool isCreatePostInCommunity;
  final bool isOTP;
  final TextDirection? textDirectionForCreatePostInCommunity;
  final bool readOnly;
  final Function(String?)? onSave;
  final void Function()? onTextClick;
  final int? maxLength;
  final TextStyle? style;
  final EdgeInsetsGeometry? contentPadding;
  final bool showClearButton;
  final VoidCallback? onClear;
  final bool showCounter;
  final bool isChatInput;
  final Color? fillColor;
  final double? height;

  const CustomTextFormField({
    super.key,
    required this.title,
    this.textFormFieldController,
    this.onTextClick,
    this.prefixIcon,
    this.suffix,
    this.unVisiblePasswordIconFunction,
    this.isSearchIconInCenter = false,
    this.isCommunitySearch = false,
    this.visiblePasswordIcon,
    this.readOnly = false,
    this.textDirectionForCreatePostInCommunity,
    this.isCreatePostInCommunity = false,
    this.obscureText = false,
    this.enabled = true,
    this.isOTP = false,
    this.initialValue,
    this.errorMaxLines,
    this.autoFocus = false,
    this.prefixIconConstraints,
    this.onFieldSubmitted,
    this.onSave,
    this.style,
    this.textAlign = TextAlign.start,
    this.maxLength,
    this.maxLines = 1,
    this.minLines,
    required this.textInputType,
    this.focusNode,
    this.enableSuggestions = true,
    this.visiblePasswordIconFunction,
    this.textInputAction,
    required this.validator,
    this.onChanged,
    this.inputFormatters,
    this.contentPadding,
    this.showClearButton = false,
    this.onClear,
    this.showCounter = false,
    this.isChatInput = false,
    this.fillColor,
    this.height,
  });

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  late TextEditingController _controller;
  bool _isTextEmpty = true;
  late TextDirection _currentTextDirection;

  static final _arabicChar = RegExp(r'[\u0600-\u06FF]');
  static final _latinChar = RegExp(r'[A-Za-z]');

  TextDirection _appTextDirection() =>
      context.isRTL ? TextDirection.rtl : TextDirection.ltr;

  TextDirection _directionFor(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return _appTextDirection();
    for (final match in RegExp(r'[A-Za-z\u0600-\u06FF]').allMatches(trimmed)) {
      final ch = match.group(0)!;
      if (_arabicChar.hasMatch(ch)) return TextDirection.rtl;
      if (_latinChar.hasMatch(ch)) return TextDirection.ltr;
    }
    return _appTextDirection();
  }

  @override
  void initState() {
    super.initState();
    _controller = widget.textFormFieldController ??
        TextEditingController(text: widget.initialValue);

    _currentTextDirection =
        (widget.initialValue != null && widget.initialValue!.trim().isNotEmpty)
            ? _directionFor(widget.initialValue!)
            : _appTextDirection();
  }

  @override
  void didUpdateWidget(CustomTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.textFormFieldController != null) return;

    final oldIv = oldWidget.initialValue ?? '';
    final newIv = widget.initialValue ?? '';
    if (oldIv == newIv) return;

    // Avoid setState / controller notifications during build (assertion).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.textFormFieldController != null) return;
      final iv = widget.initialValue ?? '';
      if (iv != _controller.text) {
        _controller.value = TextEditingValue(
          text: iv,
          selection: TextSelection.collapsed(offset: iv.length),
        );
      }
      setState(() {
        _isTextEmpty = iv.isEmpty;
        _currentTextDirection = _directionFor(iv);
      });
    });
  }

  @override
  void dispose() {
    if (widget.textFormFieldController == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;
        final isMultiline = (widget.maxLines ?? 1) > 1 ||
            (widget.minLines != null && widget.minLines! > 1);
        // Desktop: 44px field, 15px text, token colours. Chat and post
        // composer inputs keep their own look.
        final desktop = context.isDesktopLayout &&
            !widget.isChatInput &&
            !widget.isCreatePostInCommunity;
        final t = context.tokens;
        final newLook = NewLookFields.of(context);
        final borderColor = desktop
            ? t.inputBorder
            : isDarkMode
                ? AppColors.darkBorder
                : Colors.grey.shade300;
        final focusColor = desktop
            ? t.primary
            : isDarkMode
                ? AppColors.darkPrimary
                : AppColors.primary;

        final textField = TextFormField(
          controller: _controller,
          keyboardType: widget.textInputType,
          textDirection: widget.isCreatePostInCommunity
              ? widget.textDirectionForCreatePostInCommunity
              : _currentTextDirection,
          inputFormatters: widget.inputFormatters ??
              [
                LengthLimitingTextInputFormatter(widget.maxLength ?? 500),
              ],
          enableSuggestions: widget.enableSuggestions,
          onTapOutside: (event) => FocusScope.of(context).unfocus(),
          enabled: widget.enabled,
          onTap: widget.onTextClick,
          autofocus: widget.autoFocus,
          onSaved: widget.onSave,
          onFieldSubmitted: widget.onFieldSubmitted,
          focusNode: widget.focusNode,
          onChanged: (value) {
            widget.onChanged?.call(value);
            setState(() {
              _isTextEmpty = value.isEmpty;
              _currentTextDirection = _directionFor(value);
            });
          },
          maxLength: widget.maxLength,
          maxLines: widget.maxLines,
          minLines: widget.minLines ?? (widget.isChatInput ? 1 : null),
          textAlign: widget.textAlign,
          textAlignVertical: isMultiline
              ? TextAlignVertical.top
              : TextAlignVertical.center,
          style: newLook
              ? NewLookFields.textStyle(context)
              : widget.style ?? (desktop ? AppText.body : null),
          obscureText: widget.obscureText,
          textInputAction: widget.textInputAction,
          decoration: newLook
              ? NewLookFields.decoration(
                  context,
                  hint: widget.title,
                  prefix: widget.prefixIcon,
                  suffix: widget.suffix,
                  prefixConstraints: widget.prefixIconConstraints,
                )
              : InputDecoration(
            isDense: true,
            contentPadding: widget.contentPadding ??
                (desktop
                    ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
                    : widget.isChatInput
                    ? const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      )
                    : const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 12,
                      )),
            counterText: widget.showCounter ? null : '',
            hintText: widget.title,
            hintStyle: TextStyle(
                color: desktop
                    ? t.muted
                    : isDarkMode
                        ? AppColors.darkDescription
                        : const Color(0xFF6A6470),
                fontSize: desktop ? 15 : 12.sp),
            errorStyle: widget.isOTP
                ? const TextStyle(height: 0, fontSize: 0)
                : desktop
                    ? AppText.caption.copyWith(color: t.danger)
                    : widget.errorMaxLines != null
                        ? const TextStyle(fontSize: 12, height: 1.3)
                        : const TextStyle(fontSize: 10, height: 0.3),
            errorMaxLines: widget.errorMaxLines,
            filled: true,
            fillColor: widget.fillColor ??
                (desktop
                    ? t.surface
                    : widget.isCreatePostInCommunity
                    ? Colors.transparent
                    : widget.isChatInput
                        ? (isDarkMode ? AppColors.darkCardBG : Colors.white)
                        : isDarkMode
                            ? AppColors.darkCardBG
                            : AppColors.subBG),
            enabledBorder: widget.isCreatePostInCommunity
                ? InputBorder.none
                : OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      widget.isChatInput ? 20 : 10,
                    ),
                    borderSide: BorderSide(
                      color: borderColor,
                      width: widget.isChatInput ? 1 : 1,
                    ),
                  ),
            focusedBorder: widget.isCreatePostInCommunity
                ? InputBorder.none
                : widget.isCommunitySearch
                    ? OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          widget.isChatInput ? 20 : 10,
                        ),
                        borderSide: BorderSide(color: borderColor),
                      )
                    : OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          widget.isChatInput ? 20 : 10,
                        ),
                        borderSide: BorderSide(color: focusColor),
                      ),
            disabledBorder: widget.isCreatePostInCommunity
                ? InputBorder.none
                : OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      widget.isChatInput ? 20 : 10,
                    ),
                    borderSide: BorderSide(
                      color: borderColor,
                    ),
                  ),
            errorBorder: widget.isCreatePostInCommunity
                ? InputBorder.none
                : OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      widget.isChatInput ? 20 : 10,
                    ),
                    borderSide: BorderSide(
                        color: widget.isOTP
                            ? const Color(0xFFD23A4E)
                            : desktop
                                ? t.danger
                                : borderColor),
                  ),
            focusedErrorBorder: widget.isCreatePostInCommunity
                ? InputBorder.none
                : OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      widget.isChatInput ? 20 : 10,
                    ),
                    borderSide: BorderSide(color: focusColor),
                  ),
            suffixIcon: widget.suffix ??
                (widget.visiblePasswordIcon == true
                    ? Semantics(
                      button: true,
                      label: context.tr('Show password'),
                      child: GestureDetector(
                        onTap: widget.visiblePasswordIconFunction,
                        child: Icon(
                          Icons.visibility_off,
                          color: isDarkMode
                              ? AppColors.darkDescription
                              : Colors.grey,
                        ),
                      ),
                    )
                    : widget.visiblePasswordIcon == false
                        ? Semantics(
                          button: true,
                          label: context.tr('Hide password'),
                          child: GestureDetector(
                            onTap: widget.unVisiblePasswordIconFunction,
                            child: Icon(
                              Icons.visibility,
                              color: isDarkMode
                                  ? AppColors.darkDescription
                                  : Colors.grey,
                            ),
                          ),
                        )
                        : widget.showClearButton && !_isTextEmpty
                            ? Semantics(
                              button: true,
                              label: context.tr('Clear'),
                              child: GestureDetector(
                                onTap: () {
                                  _controller.clear();
                                  widget.onChanged?.call('');
                                  widget.onClear?.call();
                                  setState(() {
                                    _isTextEmpty = true;
                                  });
                                },
                                child: Icon(
                                  Icons.clear,
                                  color: isDarkMode
                                      ? AppColors.darkDescription
                                      : Colors.grey,
                                  size: 20,
                                ),
                              ),
                            )
                            : null),
            prefixIcon: widget.prefixIcon,
            prefixIconConstraints: widget.prefixIconConstraints ??
                BoxConstraints(
                  minWidth: 40,
                  minHeight: desktop
                      ? AppSize.control
                      : widget.isChatInput
                      ? (widget.height ?? 36.h)
                      : (widget.height ?? 40.h),
                ),
          ),
          readOnly: widget.readOnly,
          validator: widget.validator,
        );

        final field = widget.isSearchIconInCenter && _isTextEmpty
            ? Stack(
                alignment: Alignment.center,
                children: [
                  textField,
                  Positioned(
                    left: 0,
                    right: context.currentLocale?.languageCode == 'ar'
                        ? 110
                        : 80,
                    top: 5,
                    bottom: 0,
                    child: IgnorePointer(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/search.png',
                            color: isDarkMode
                                ? AppColors.darkDescription
                                : Colors.grey,
                            width: 20,
                            height: 20,
                          ),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : textField;

        if (widget.isChatInput) {
          return SizedBox(
            height: widget.height ?? 36.h,
            child: field,
          );
        }

        // Single-line fields keep a compact fixed height.
        // Multiline fields must size from minLines/maxLines.
        if (isMultiline) {
          return field;
        }

        // Desktop: the 44px comes from the padding, so an error line can
        // show under the field instead of being squeezed into it. The same
        // on a phone for a field whose error may be long.
        if (desktop || newLook || widget.errorMaxLines != null) {
          return ConstrainedBox(
            constraints: BoxConstraints(minHeight: widget.height ?? 0),
            child: field,
          );
        }

        return SizedBox(
          height: widget.height ?? 40.h,
          child: field,
        );
      },
    );
  }
}
