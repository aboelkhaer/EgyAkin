import 'package:egy_akin/app/services/kept_form.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../exports.dart';

class WriteCommentField extends StatefulWidget {
  const WriteCommentField({
    super.key,
    required this.cubit,
    required this.accountVerification,
    required this.currentDoctorModel,
    required this.patientId,
    required this.isSyndicateCardRequired,
  });

  final PatientCommentsCubit cubit;
  final bool accountVerification;
  final DoctorModel currentDoctorModel;
  final String patientId;
  final String isSyndicateCardRequired;

  @override
  State<WriteCommentField> createState() => _WriteCommentFieldState();
}

class _WriteCommentFieldState extends State<WriteCommentField> {
  late final TextEditingController _controller;
  late TextDirection _textDirection;

  /// An unsent comment waits here, so leaving the page does not lose it.
  late final _kept = KeptForm('patient-comment:${widget.patientId}');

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
    _controller = TextEditingController(text: widget.cubit.newComment);
    _textDirection = _controller.text.trim().isNotEmpty
        ? _directionFor(_controller.text)
        : _appTextDirection();
    _controller.addListener(_keep);
    unawaited(_bringBack());
  }

  void _keep() => _kept.write({
    if (_controller.text.trim().isNotEmpty) 'text': _controller.text,
  });

  Future<void> _bringBack() async {
    final text = (await _kept.read())?['text'];
    if (!mounted || text is! String || _controller.text.isNotEmpty) return;
    _controller.text = text;
    _onChanged(text);
  }

  @override
  void dispose() {
    unawaited(_kept.flush());
    _controller.dispose();
    super.dispose();
  }

  void _showEmailVerificationDialog(BuildContext context) {
    showCustomDialog(
      context: context,
      title: context.tr(AppStrings.emailVerification),
      description:
          context.tr(AppStrings.toAddCommentYouMustVerifyYourEmailAddress),
      noColoredButtonOnTap: () => Navigator.of(context).pop(),
      coloredButtonText: context.tr(AppStrings.verify),
      noColoredButtonText: context.tr(AppStrings.cancel),
      coloredButtonOnTap: () {
        Navigator.of(context).pop();
        navigatorKey.currentState?.pushNamed(
          AppRoutes.emailVerification,
          arguments: AppRoutesArgs.emailVerificationRouteArgs(
            currentDoctorModel: widget.currentDoctorModel,
          ),
        );
      },
    );
  }

  void _showSyndicateDialog(BuildContext context) {
    showCustomDialog(
      context: context,
      title: context.tr(AppStrings.syndicateCardVerification),
      description:
          context.tr(AppStrings.toAddCommentYouMustVerifyYourSyndicateCard),
      noColoredButtonOnTap: () => Navigator.of(context).pop(),
      coloredButtonText: context.tr(AppStrings.ok),
      noColoredButtonText: '',
      isNoColorShow: true,
      coloredButtonOnTap: () => Navigator.of(context).pop(),
    );
  }

  void _trySubmit(BuildContext context) {
    if (!widget.accountVerification) {
      _showEmailVerificationDialog(context);
      return;
    }

    final needsSyndicate = widget.isSyndicateCardRequired == 'Required' ||
        widget.isSyndicateCardRequired == 'Pending';

    if (needsSyndicate) {
      _showSyndicateDialog(context);
      return;
    }

    widget.cubit.addPatientComments(patientId: widget.patientId);
  }

  void _onChanged(String val) {
    widget.cubit.newComment = val;
    widget.cubit.newCommentValueChanged(val);
    final next = _directionFor(val);
    if (next != _textDirection) {
      setState(() => _textDirection = next);
    }
  }

  /// Bottom row of the desktop discussion card.
  Widget _desktopField({required bool canSend, required bool isLoading}) {
    final t = context.tokens;
    final style = AppText.body.copyWith(height: 1.2, color: t.ink);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: BorderSide(color: color),
        );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.border)),
      ),
      child: Row(
        children: [
          DoctorCircleAvatar(
            doctor: widget.currentDoctorModel,
            primary: t.primary,
            size: 36,
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: SizedBox(
              height: AppSize.control,
              child: TextField(
                controller: _controller,
                readOnly: isLoading,
                textDirection: _textDirection,
                textAlign: TextAlign.start,
                textInputAction: TextInputAction.send,
                cursorColor: t.primary,
                style: style,
                onChanged: _onChanged,
                // Keeps the focus so the next comment can be typed.
                onEditingComplete: () {},
                onSubmitted: (_) {
                  if (canSend) _trySubmit(context);
                },
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: t.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: border(t.inputBorder),
                  enabledBorder: border(t.inputBorder),
                  focusedBorder: border(t.primary),
                  hintText: context.tr(AppStrings.writeComment),
                  hintStyle: style.copyWith(color: t.muted),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          AppButton(
            label: context.tr(AppStrings.send),
            icon: Icons.send_rounded,
            isLoading: isLoading,
            onPressed: canSend ? () => _trySubmit(context) : null,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = HomeDashboardColors.primary(isDark);

        return BlocConsumer<PatientCommentsCubit, PatientCommentsState>(
          listener: (context, state) {
            state.maybeWhen(
              orElse: () {},
              loaded: (_, newComment, __, ___, message) {
                if (message.isNotEmpty) {
                  customSnackBar(
                    context: context,
                    message: context.tr(message),
                  );
                }
                if (newComment.isEmpty && _controller.text.isNotEmpty) {
                  // Opening the list again keeps the unsent text.
                  if (widget.cubit.newComment.trim().isNotEmpty) {
                    widget.cubit.newCommentValueChanged(
                      widget.cubit.newComment,
                    );
                    return;
                  }
                  _controller.clear();
                  final next = _appTextDirection();
                  if (next != _textDirection) {
                    setState(() => _textDirection = next);
                  }
                }
              },
            );
          },
          builder: (context, state) {
            return state.maybeWhen(
              orElse: () => const SizedBox.shrink(),
              loaded: (
                comments,
                newComment,
                isLoading,
                isCommentSuccess,
                message,
              ) {
                final canSend = newComment.trim().isNotEmpty && !isLoading;

                return PermissionGuard(
                  permission: AppPermissions.createPatientComment,
                  fallback: const SizedBox.shrink(),
                  child: context.isDesktopLayout
                      ? _desktopField(canSend: canSend, isLoading: isLoading)
                      : SafeArea(
                    top: false,
                    child: Container(
                      padding: EdgeInsets.fromLTRB(12.w, 8, 12.w, 8),
                      decoration: BoxDecoration(
                        color: HomeDashboardColors.scaffold(isDark),
                        border: Border(
                          top: BorderSide(
                            color: HomeDashboardColors.border(isDark)
                                .withOpacity(0.55),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 40,
                              alignment: Alignment.center,
                              padding: EdgeInsets.symmetric(horizontal: 14.w),
                              decoration: BoxDecoration(
                                color: HomeDashboardColors.cardBg(isDark),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: HomeDashboardColors.border(isDark)
                                      .withOpacity(0.8),
                                ),
                              ),
                              child: TextField(
                                controller: _controller,
                                enabled: !isLoading,
                                minLines: 1,
                                maxLines: 1,
                                textDirection: _textDirection,
                                textAlign: TextAlign.start,
                                textInputAction: TextInputAction.send,
                                cursorColor: primary,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: HomeDashboardColors.title(isDark),
                                ),
                                onChanged: _onChanged,
                                onSubmitted: (_) {
                                  if (canSend) _trySubmit(context);
                                },
                                decoration: InputDecoration(
                                  isDense: true,
                                  isCollapsed: true,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  focusedErrorBorder: InputBorder.none,
                                  filled: false,
                                  hintText:
                                      context.tr(AppStrings.writeComment),
                                  hintStyle: TextStyle(
                                    fontSize: 13.sp,
                                    color: HomeDashboardColors.subtitle(
                                      isDark,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Semantics(
                            button: true,
                            label: context.tr('Send'),
                            child: GestureDetector(
                            onTap: canSend ? () => _trySubmit(context) : null,
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 150),
                              opacity: canSend || isLoading ? 1 : 0.35,
                              child: Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: primary,
                                  shape: BoxShape.circle,
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Icon(
                                        Icons.send_rounded,
                                        size: 18.sp,
                                        color: Colors.white,
                                      ),
                              ),
                            ),
                          ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
