import 'package:egy_akin/app/shared/functions/icon_semantic_label.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/features/agreements/agreements.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/shared/widgets/leave_guard.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/local_profile_avatar_image.dart';
import 'package:egy_akin/features/community/presentation/poll_rules.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/post_limits.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/cubit/create_post_in_community_state.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/pages/create_poll_screen.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/widgets/build_setting_item.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/widgets/desktop/desktop_poll_form.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/widgets/desktop/desktop_post_composer.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_fields.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_list.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_picker.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

import '../../../../exports.dart';

class CreatePostInCommunityScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  final PostCommunityModel? feed;
  final String? groupId;
  final String? groupName;
  final VoidCallback? onPostUploaded;

  const CreatePostInCommunityScreen({
    super.key,
    required this.currentDoctorModel,
    required this.homeDataModel,
    this.feed,
    this.groupId,
    this.groupName,
    this.onPostUploaded,
  });

  @override
  State<CreatePostInCommunityScreen> createState() =>
      _CreatePostInCommunityScreenState();
}

class _CreatePostInCommunityScreenState
    extends State<CreatePostInCommunityScreen>
    with SingleTickerProviderStateMixin {
  PollModel? _poll;

  /// A discussed case: only its text can change.
  bool get _isCase => widget.feed?.casePost?.isCase ?? false;
  late final ValueNotifier<TextDirection> _textDirectionNotifier;
  late final AnimationController _enterCtrl;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideIn;

  @override
  void initState() {
    super.initState();
    if (widget.feed != null) {
      context
          .read<CreatePostInCommunityCubit>()
          .emitLoadedStateForEditPost(widget.feed!);
    }
    _textDirectionNotifier = ValueNotifier(_initialTextDirection());
    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _fadeIn = CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOutCubic);
    _slideIn = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOutCubic));
    _enterCtrl.forward();
  }

  @override
  void dispose() {
    _textDirectionNotifier.dispose();
    _enterCtrl.dispose();
    super.dispose();
  }

  TextDirection _initialTextDirection() {
    final cubit = context.read<CreatePostInCommunityCubit>();
    final content = cubit.editableFeed?.content ?? '';
    if (content.trim().isNotEmpty) {
      final firstChar = content.trim()[0];
      final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(firstChar);
      return hasArabic ? TextDirection.rtl : TextDirection.ltr;
    }
    return context.isRTL ? TextDirection.rtl : TextDirection.ltr;
  }

  /// True from the press on Post to its answer: a second press is the same
  /// post.
  bool _submitting = false;

  Future<void> _submit(CreatePostInCommunityCubit cubit) async {
    if (_submitting) return;
    _submitting = true;
    try {
      if (!await Agreements.ensure(context, Agreement.communityRules) ||
          !mounted) {
        return;
      }
      await cubit.submitPost(context, widget.groupId, _poll);
    } finally {
      _submitting = false;
    }
  }

  Future<void> _createPoll() async {
    if (context.isDesktopLayout) {
      await showAppDialog<void>(
        context: context,
        width: DesktopPollForm.width,
        barrierDismissible: false,
        builder: (_) => CreatePollScreen(
          onPollCreated: (poll) => setState(() => _poll = poll),
          initialOptionCount: 2,
          existingPoll: _poll,
        ),
      );
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: AppRoutes.createPoll),
        builder: (context) => CreatePollScreen(
          onPollCreated: (poll) {
            setState(() => _poll = poll);
          },
          initialOptionCount: 2,
          existingPoll: _poll,
        ),
      ),
    );
  }

  /// The poll of the post being edited: shown, but it can't change.
  PollModel? get _publishedPoll {
    final poll = _isCase ? null : widget.feed?.poll;
    if (poll == null) return null;
    return PollModel(
      question: poll.question,
      options: [for (final o in poll.options ?? const []) o.optionText ?? ''],
      allowMultipleChoices: poll.allowMultipleChoice,
      allowAddOptions: poll.allowAddOptions,
      showNames: poll.showNames,
    );
  }

  Future<void> _deletePoll() async {
    final confirmed = await askToDelete(
      context,
      title: context.tr('Delete the poll from your post?'),
      message: context.tr('Its question and choices are lost. Your text stays.'),
    );
    if (confirmed && mounted) setState(() => _poll = null);
  }

  void _onTextChanged(CreatePostInCommunityCubit cubit, String value) {
    if (cubit.editableFeed == null) {
      cubit.postContent = value;
    } else {
      cubit.editFeedContentForEditableFeed(value);
    }

    if (value.trim().isNotEmpty) {
      final firstChar = value.trim()[0];
        final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(firstChar);
      _textDirectionNotifier.value =
          hasArabic ? TextDirection.rtl : TextDirection.ltr;
    } else {
      _textDirectionNotifier.value =
          context.isRTL ? TextDirection.rtl : TextDirection.ltr;
    }

    cubit.changePostLength(value.length);
  }

  void _handleUploadSuccess() {
    final cubit = CreatePostInCommunityCubit.get(context);
    final hasHashtags = RegExp(
      r'#[a-zA-Z0-9_\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]+',
    ).hasMatch(cubit.postContent);

    // Only refresh trends when a new post includes hashtags.
    if (widget.feed == null && hasHashtags) {
      sl<TrendingCubit>().refreshTrends();
    }

    navigatorKey.currentState?.pop();

    if (widget.groupId != null) {
      widget.onPostUploaded?.call();
      return;
    }

    // Refresh feeds once — avoid pushReplacement(home) + push(community),
    // which created two CommunityScreens and called getAllFeeds twice.
    sl<CommunityCubit>().getAllFeeds();

    final homeCubit = sl<HomeCubit>();
    if (!homeCubit.isClosed) {
      homeCubit.jumpToCommunityTab();
    }
  }

  Widget _buildDesktop(CreatePostInCommunityCubit cubit) {
    final isEdit = widget.feed != null;
    final title = context.tr(isEdit ? AppStrings.editPost : AppStrings.newPost);
    final groupName = widget.groupName?.trim() ?? '';
    final inGroup = widget.groupId != null;
    final destination = groupName.isNotEmpty
        ? groupName
        : context.tr(inGroup ? AppStrings.groupFeed : AppStrings.community);
    final author = cubit.editableFeed?.doctor ?? widget.currentDoctorModel;

    return Scaffold(
      body: BlocListener<CreatePostInCommunityCubit, CreatePostInCommunityState>(
        listener: (context, state) => state.maybeWhen(
          orElse: () => null,
          error: (message) =>
              customSnackBar(context: context, message: message),
          loaded: (_, __, ___, ____, isUploadPostLoaded, message) {
            if (message != '') {
              customSnackBar(context: context, message: message);
            }
            if (isUploadPostLoaded) _handleUploadSuccess();
            return null;
          },
        ),
        child: AppPageBody(
          title: title,
          maxWidth: ContentWidth.compose,
          breadcrumbs: [
            AppBreadcrumb(
              context.tr(AppStrings.back),
              onTap: () => Navigator.of(context).maybePop(),
            ),
            AppBreadcrumb(title),
          ],
          child: DesktopPostComposer(
            doctor: resolveDoctorForAvatar(author) ?? author,
            destination:
                '${context.tr(inGroup ? AppStrings.postingIn : AppStrings.publishingTo)} $destination',
            isEdit: isEdit,
            isPublishedPoll: _publishedPoll != null,
            textOnly: _isCase,
            poll: _publishedPoll ?? _poll,
            textDirection: _textDirectionNotifier,
            onTextChanged: (value) => _onTextChanged(cubit, value),
            onCreatePoll: _createPoll,
            onDeletePoll: _deletePoll,
            onSubmit: () => _submit(cubit),
            onCancel: () => Navigator.of(context).maybePop(),
          ),
        ),
      ),
    );
  }

  /// Words, a picture or a poll that no post holds yet.
  bool _isUnsaved(CreatePostInCommunityCubit cubit) {
    if (cubit.imagesPicked.isNotEmpty || _poll != null) return true;
    final feed = widget.feed;
    if (feed == null) return cubit.postContent.trim().isNotEmpty;
    final edited = cubit.editableFeed;
    return edited != null &&
        ((edited.content ?? '').trim() != (feed.content ?? '').trim() ||
            (edited.mediaPath?.length ?? 0) != (feed.mediaPath?.length ?? 0));
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<CreatePostInCommunityCubit, CreatePostInCommunityState>(
        builder: (context, _) => LeaveGuard(
          unsaved: _isUnsaved(CreatePostInCommunityCubit.get(context)),
          title: widget.feed == null
              ? context.tr('Leave without posting?')
              : null,
          message: context.tr('What you wrote here is lost.'),
          child: _buildPage(context),
        ),
      );

  Widget _buildPage(BuildContext context) {
    final cubit = CreatePostInCommunityCubit.get(context);
    if (context.isDesktopLayout) return _buildDesktop(cubit);
    final isEdit = widget.feed != null;
    final desktop = context.isDesktopLayout;

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final palette = _StudioPalette(isDark);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: isDark
              ? SystemUiOverlayStyle.light
                  .copyWith(statusBarColor: Colors.transparent)
              : SystemUiOverlayStyle.dark
                  .copyWith(statusBarColor: Colors.transparent),
          child: Scaffold(
            backgroundColor: palette.canvas,
            body: KeyboardVisibilityBuilder(
              builder: (context, isKeyboardVisible) {
                final fullHeight = MediaQuery.sizeOf(context).height;
                return Stack(
                  children: [
                    // Atmosphere (phone only) — pinned so keyboard
                    // insets don't shift the glow blobs.
                    if (!desktop)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: OverflowBox(
                            maxHeight: fullHeight,
                            alignment: Alignment.topCenter,
                            child: SizedBox(
                              height: fullHeight,
                              width: double.infinity,
                              child: Stack(
                                children: [
                                  Positioned(
                                    top: -80.h,
                                    right: -60.w,
                                    child: Container(
                                      width: 260.w,
                                      height: 260.w,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          colors: [
                                            palette.glow.withOpacity(
                                              isDark ? 0.35 : 0.22,
                                            ),
                                            palette.glow.withOpacity(0),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: fullHeight * 0.48,
                                    left: -90.w,
                                    child: Container(
                                      width: 220.w,
                                      height: 220.w,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          colors: [
                                            palette.glowAlt.withOpacity(
                                              isDark ? 0.22 : 0.12,
                                            ),
                                            palette.glowAlt.withOpacity(0),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    Column(
                      children: [
                        _StudioTopBar(
                          palette: palette,
                          isEdit: isEdit,
                          desktop: desktop,
                          onBack: () => Navigator.of(context).maybePop(),
                          onSubmit: () => _submit(cubit),
                        ),
                        Expanded(
                          child: FadeTransition(
                            opacity: _fadeIn,
                            child: SlideTransition(
                              position: _slideIn,
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: desktop
                                        ? ContentWidth.compose
                                        : double.infinity,
                                  ),
                                  child: ListView(
                                    physics: const BouncingScrollPhysics(),
                                    padding: EdgeInsets.fromLTRB(
                                      desktop ? 28 : 18.w,
                                      desktop ? 12 : 4.h,
                                      desktop ? 28 : 18.w,
                                      desktop ? 28 : 16.h,
                                    ),
                                    children: [
                                  Builder(
                                    builder: (context) {
                                      DoctorModel? homeDoctor;
                                      try {
                                        homeDoctor =
                                            resolveHomeCubit().currentDoctorModel;
                                      } catch (_) {}

                                      final feedDoctor =
                                          cubit.editableFeed?.doctor;
                                      final widgetDoctor =
                                          widget.currentDoctorModel;

                                      // Create-post route args often omit name;
                                      // prefer live HomeCubit / feed doctor.
                                      final DoctorModel doctor = () {
                                        if (feedDoctor != null &&
                                            ((feedDoctor.firstName
                                                        ?.trim()
                                                        .isNotEmpty ??
                                                    false) ||
                                                (feedDoctor.lastName
                                                        ?.trim()
                                                        .isNotEmpty ??
                                                    false))) {
                                          return feedDoctor;
                                        }
                                        if (homeDoctor != null &&
                                            ((homeDoctor.firstName
                                                        ?.trim()
                                                        .isNotEmpty ??
                                                    false) ||
                                                (homeDoctor.lastName
                                                        ?.trim()
                                                        .isNotEmpty ??
                                                    false))) {
                                          return homeDoctor;
                                        }
                                        return widgetDoctor;
                                      }();

                                      final role = (doctor
                                                  .isSyndicateCardRequired ??
                                              homeDoctor
                                                  ?.isSyndicateCardRequired ??
                                              widget.homeDataModel
                                                  .isSyndicateCardRequired)
                                          ?.toString() ??
                                          '';

                                      final displayName = doctorName(
                                        firstName: doctor.firstName ??
                                            homeDoctor?.firstName ??
                                            widgetDoctor.firstName,
                                        lastName: doctor.lastName ??
                                            homeDoctor?.lastName ??
                                            widgetDoctor.lastName,
                                        role: role,
                                      ).trim();

                                      return _IdentityPill(
                                        palette: palette,
                                        imageUrl: doctor.image ??
                                            homeDoctor?.image ??
                                            widgetDoctor.image,
                                        userId: doctor.id ??
                                            homeDoctor?.id ??
                                            widgetDoctor.id,
                                        name: displayName,
                                        showVerified: role == 'Verified' ||
                                            doctor.isSyndicateCardRequired ==
                                                'Verified' ||
                                            widgetDoctor
                                                    .isSyndicateCardRequired ==
                                                'Verified',
                                        destinationLabel: () {
                                          final groupName =
                                              widget.groupName?.trim();
                                          if (groupName != null &&
                                              groupName.isNotEmpty) {
                                            return groupName;
                                          }
                                          if (widget.groupId != null) {
                                            return context
                                                .tr(AppStrings.groupFeed);
                                          }
                                          return context
                                              .tr(AppStrings.community);
                                        }(),
                                        postingInGroup: widget.groupId != null,
                                      );
                                    },
                                  ),
                                  SizedBox(height: 16.h),
                                  _WritingSheet(
                                    palette: palette,
                                    desktop: desktop,
                                    textDirectionNotifier:
                                        _textDirectionNotifier,
                                    initialValue: cubit.editableFeed?.content,
                                    hint:
                                        context.tr(AppStrings.whatsOnYourMind),
                                    onChanged: (value) =>
                                        _onTextChanged(cubit, value),
                                  ),
                                  SizedBox(height: 10.h),
                                  BlocBuilder<CreatePostInCommunityCubit,
                                      CreatePostInCommunityState>(
                                    builder: (context, state) {
                                      final length = state.maybeWhen(
                                        orElse: () => 0,
                                        loaded: (postLength, _, __, ___, ____,
                                                _____) =>
                                            postLength,
                                      );
                                      return _CharacterMeter(
                                        palette: palette,
                                        length: length,
                                        max: PostLimits.letters,
                                      );
                                    },
                                  ),
                                  if (_publishedPoll ?? _poll case final poll?) ...[
                                    SizedBox(height: 16.h),
                                    _BallotCard(
                                      palette: palette,
                                      poll: poll,
                                      isPublished: _publishedPoll != null,
                                      onEdit: _createPoll,
                                      onDelete: _deletePoll,
                                    ),
                                  ],
                                  BlocBuilder<CreatePostInCommunityCubit,
                                      CreatePostInCommunityState>(
                                    builder: (context, state) {
                                      final c = CreatePostInCommunityCubit.get(
                                          context);
                                      final hasLocal =
                                          c.imagesPicked.isNotEmpty;
                                      final hasRemote =
                                          c.editableFeed?.mediaPath != null &&
                                              c.editableFeed!.mediaPath!
                                                  .isNotEmpty;
                                      if (!hasLocal && !hasRemote) {
                                        return SizedBox(height: 12.h);
                                      }
                                      return Padding(
                                        padding: EdgeInsets.only(top: 16.h),
                                        child: Column(
                                          children: [
                                            _MediaFilmstrip(
                                              palette: palette,
                                              localCount: c.imagesPicked.length,
                                              localBuilder: (i) => LocalFiles.image(
                                                c.imagesPicked[i],
                                                fit: BoxFit.cover,
                                                width: double.infinity,
                                                height: double.infinity,
                                              ),
                                              onRemoveLocal: c.removeImage,
                                              remoteCount: hasRemote
                                                  ? c.editableFeed!.mediaPath!
                                                      .length
                                                  : 0,
                                              remoteBuilder: (i) => FadeIn(
                                                child: CachedNetworkImage(
                                                  memCacheWidth: CustomCachedNetworkImage.sharedMemCacheWidth(context),
                                                  imageUrl: c.editableFeed!
                                                      .mediaPath![i],
                                                  fit: BoxFit.cover,
                                                  width: double.infinity,
                                                  height: double.infinity,
                                                ),
                                              ),
                                              onRemoveRemote: c
                                                  .removeMediaPathInEditableFeed,
                                            ),
                                            if (hasLocal) ...[
                                              SizedBox(height: 12.h),
                                              _UploadQualitySelector(
                                                palette: palette,
                                                mode: c.uploadMode,
                                                onChanged: c.setUploadMode,
                                              ),
                                            ],
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                  SizedBox(height: 24.h),
                                ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        _StudioDock(
                          palette: palette,
                          desktop: desktop,
                          isKeyboardVisible: isKeyboardVisible,
                          isEdit: isEdit,
                          poll: _poll,
                          feed: widget.feed,
                          onCreatePoll: _createPoll,
                          onPickGallery: () =>
                              cubit.pickImageAndShowIt(false, context),
                          onPickCamera: () =>
                              cubit.pickImageAndShowIt(true, context),
                          submitListener: BlocListener<
                              CreatePostInCommunityCubit,
                              CreatePostInCommunityState>(
                            listener: (context, state) {
                              state.maybeWhen(
                                orElse: () {},
                                error: (message) {
                                  customSnackBar(
                                    context: context,
                                    message: message,
                                  );
                                },
                                loaded: (
                                  postLength,
                                  changeCounter,
                                  isImagePick,
                                  isUploadPostLoading,
                                  isUploadPostLoaded,
                                  message,
                                ) {
                                  if (message != '') {
                                    customSnackBar(
                                      context: context,
                                      message: message,
                                    );
                                  }
                                  if (isUploadPostLoaded) {
                                    _handleUploadSuccess();
                                  }
                                },
                              );
                            },
                            child: const SizedBox.shrink(),
                          ),
                          onSubmit: () => _submit(cubit),
                        ),
                      ],
                    ),
                    BlocBuilder<CreatePostInCommunityCubit,
                        CreatePostInCommunityState>(
                  builder: (context, state) {
                    return state.maybeWhen(
                          orElse: () => const SizedBox.shrink(),
                      loaded: (
                            _,
                            __,
                        isImagePick,
                        isUploadPostLoading,
                            ___,
                            ____,
                          ) {
                            if (!isImagePick && !isUploadPostLoading) {
                              return const SizedBox.shrink();
                            }
                            final c = CreatePostInCommunityCubit.get(context);
                            return _PostBusyOverlay(
                              palette: palette,
                              isPicking: isImagePick,
                              isPublishing: isUploadPostLoading,
                              imageCount: c.imagesPicked.length,
                              isEdit: isEdit,
                              isFastMode:
                                  c.uploadMode == PostImageUploadMode.fast,
                            );
                          },
                        );
                      },
                    ),
                  ],
                    );
                  },
                ),
              ),
        );
      },
    );
  }
}

class _UploadQualitySelector extends StatelessWidget {
  final _StudioPalette palette;
  final PostImageUploadMode mode;
  final ValueChanged<PostImageUploadMode> onChanged;

  const _UploadQualitySelector({
    required this.palette,
    required this.mode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: palette.toolBg.withOpacity(palette.isDark ? 0.85 : 1),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: palette.line.withOpacity(0.75)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _QualityChip(
              palette: palette,
              selected: mode == PostImageUploadMode.fast,
              icon: Icons.bolt_rounded,
              title: context.tr(AppStrings.faster),
              subtitle: context.tr(AppStrings.smallerFiles),
              onTap: () => onChanged(PostImageUploadMode.fast),
            ),
          ),
          Expanded(
            child: _QualityChip(
              palette: palette,
              selected: mode == PostImageUploadMode.fullQuality,
              icon: Icons.high_quality_rounded,
              title: context.tr(AppStrings.fullQuality),
              subtitle: context.tr(AppStrings.originalSize),
              onTap: () => onChanged(PostImageUploadMode.fullQuality),
            ),
          ),
        ],
      ),
    );
  }
}

class _QualityChip extends StatelessWidget {
  final _StudioPalette palette;
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QualityChip({
    required this.palette,
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? palette.accent.withOpacity(0.14) : Colors.transparent,
      borderRadius: BorderRadius.circular(11.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
          child: Row(
                    children: [
              Icon(
                icon,
                size: 18.sp,
                color: selected ? palette.accent : palette.muted,
              ),
              SizedBox(width: 8.w),
              Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: selected ? palette.accent : palette.ink,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w500,
                        color: palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostBusyOverlay extends StatelessWidget {
  final _StudioPalette palette;
  final bool isPicking;
  final bool isPublishing;
  final int imageCount;
  final bool isEdit;
  final bool isFastMode;

  const _PostBusyOverlay({
    required this.palette,
    required this.isPicking,
    required this.isPublishing,
    required this.imageCount,
    required this.isEdit,
    required this.isFastMode,
  });

  @override
  Widget build(BuildContext context) {
    final photoLabel = context.tr(
      imageCount == 1 ? AppStrings.photoSingular : AppStrings.photosPlural,
    );
    final title = isPicking
        ? context.tr(AppStrings.preparingPhotos)
        : (isEdit
            ? context.tr(AppStrings.savingYourPost)
            : context.tr(AppStrings.publishingYourPost));
    final subtitle = isPicking
        ? context.tr(AppStrings.openingYourGalleryAndAddingSelectedImages)
        : (imageCount > 0
            ? (isFastMode
                ? '${context.tr(AppStrings.optimizingAndUploading)} $imageCount $photoLabel…'
                : '${context.tr(AppStrings.uploading)} $imageCount $photoLabel ${context.tr(AppStrings.inFullQualityEllipsis)}')
            : context.tr(AppStrings.sendingYourPost));

    return PopScope(
      canPop: false,
      child: Positioned.fill(
        child: AbsorbPointer(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            builder: (context, t, child) => Opacity(opacity: t, child: child),
            child: ColoredBox(
              color: Colors.black.withOpacity(palette.isDark ? 0.55 : 0.38),
              child: Center(
                child: Container(
                  width: 280.w,
                  padding: EdgeInsets.fromLTRB(22.w, 24.h, 22.w, 22.h),
                                    decoration: BoxDecoration(
                    color: palette.sheet,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: palette.line.withOpacity(0.85)),
                                      boxShadow: [
                                        BoxShadow(
                        color: Colors.black.withOpacity(0.22),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                                        ),
                                      ],
                                    ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 54.r,
                        height: 54.r,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 54.r,
                              height: 54.r,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: palette.accent,
                                backgroundColor:
                                    palette.accent.withOpacity(0.16),
                              ),
                            ),
                            Icon(
                              isPicking
                                  ? Icons.photo_library_outlined
                                  : (isFastMode
                                      ? Icons.bolt_rounded
                                      : Icons.cloud_upload_rounded),
                              size: 22.sp,
                              color: palette.accent,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          color: palette.ink,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.sp,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                          color: palette.muted,
                        ),
                      ),
                      if (isPublishing && imageCount > 0) ...[
                        SizedBox(height: 14.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: palette.accent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            isFastMode
                                ? context.tr(AppStrings.faster)
                                : context.tr(AppStrings.fullQuality),
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: palette.accent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StudioPalette {
  final bool isDark;

  const _StudioPalette(this.isDark);

  Color get canvas => isDark ? AppColors.darkScaffoldBG : AppColors.scaffoldBG;
  Color get sheet => isDark ? AppColors.darkCardBG : AppColors.white;
  Color get ink => isDark ? AppColors.darkTitle : AppColors.title;
  Color get muted => isDark ? AppColors.darkDescription : AppColors.description;
  Color get line =>
      isDark ? AppColors.darkBorder : AppColors.primary.withOpacity(0.14);
  Color get glow => isDark ? AppColors.darkPrimary : AppColors.primary;
  Color get glowAlt => isDark ? AppColors.primary : AppColors.darkPrimary;
  Color get accent => isDark ? AppColors.darkPrimary : AppColors.primary;
  Color get cta => isDark ? AppColors.darkPrimary : AppColors.primary;
  Color get toolBg => isDark ? AppColors.darkSurface : AppColors.subBG;
}

class _StudioTopBar extends StatelessWidget {
  final _StudioPalette palette;
  final bool isEdit;
  final bool desktop;
  final VoidCallback onBack;
  final VoidCallback onSubmit;

  const _StudioTopBar({
    required this.palette,
    required this.isEdit,
    required this.desktop,
    required this.onBack,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    if (desktop) {
      return Material(
        color: palette.sheet,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: palette.line)),
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: ContentWidth.compose),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                child: Row(
                  children: [
                    Semantics(
                      button: true,
                      label: context.tr('Close'),
                      child: InkWell(
                      onTap: onBack,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: palette.ink,
                        ),
                      ),
                    ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isEdit
                          ? context.tr(AppStrings.editPost)
                          : context.tr(AppStrings.newPost),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: palette.ink,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: onBack,
                      child: NLIconLabel(icon: Icons.close_rounded, child: Text(
                        context.tr(AppStrings.cancel),
                        style: TextStyle(color: palette.muted),
                      )),
                    ),
                    const SizedBox(width: 4),
                    BlocBuilder<CreatePostInCommunityCubit,
                        CreatePostInCommunityState>(
                      builder: (context, state) {
                        final busy = state.maybeWhen(
                          orElse: () => false,
                          loaded: (_, __, isImagePick, isUploadPostLoading,
                                  ____, _____) =>
                              isImagePick || isUploadPostLoading,
                        );
                        return FilledButton.icon(
                          onPressed: busy ? null : onSubmit,
                          style: FilledButton.styleFrom(
                            backgroundColor: palette.cta,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: Icon(
                            Icons.send_rounded,
                            size: 16,
                            color: Colors.white.withValues(alpha: 0.95),
                          ),
                          label: Text(
                            isEdit
                                ? context.tr(AppStrings.save)
                                : context.tr(AppStrings.addPost),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(14.w, 6.h, 18.w, 8.h),
        child: Row(
          children: [
            Material(
              color: palette.sheet.withOpacity(0.9),
              shape: const CircleBorder(),
              elevation: palette.isDark ? 0 : 1.5,
              shadowColor: Colors.black26,
              child: Semantics(
                button: true,
                label: context.tr('Close'),
                child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onBack,
                child: SizedBox(
                  width: 40.w,
                  height: 40.w,
                  child: Icon(
                    Icons.close_rounded,
                    size: 20.sp,
                    color: palette.ink,
                  ),
                ),
              ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEdit
                        ? context.tr(AppStrings.editDraftUpper)
                        : context.tr(AppStrings.newPostUpper),
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      color: palette.accent,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    isEdit
                        ? context.tr(AppStrings.editPost)
                        : context.tr(AppStrings.compose),
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: palette.ink,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IdentityPill extends StatelessWidget {
  final _StudioPalette palette;
  final String? imageUrl;
  final int? userId;
  final String name;
  final bool showVerified;
  final String destinationLabel;
  final bool postingInGroup;

  const _IdentityPill({
    required this.palette,
    required this.imageUrl,
    this.userId,
    required this.name,
    required this.showVerified,
    required this.destinationLabel,
    this.postingInGroup = false,
  });

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'DR';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(8.w, 8.h, 14.w, 8.h),
      decoration: BoxDecoration(
        color: palette.sheet.withOpacity(palette.isDark ? 0.85 : 0.95),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.line.withOpacity(0.7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 34.w,
            height: 34.w,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: palette.accent.withOpacity(0.45),
                  width: 1.5,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(1.5.w),
                child: ClipOval(
                  child: LocalProfileAvatarImage(
                    imageUrl:
                        (imageUrl ?? '').trim().isEmpty ? null : imageUrl,
                    userId: userId,
                    width: 31.w,
                    height: 31.w,
                    fallback: ColoredBox(
                      color: palette.accent.withOpacity(0.12),
                      child: Center(
                        child: Text(
                          _initials,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w800,
                            color: palette.accent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                    ),
                    if (showVerified) ...[
                      SizedBox(width: 4.w),
                      const VerificationIcon(
                        isPatientCard: false,
                        isSmaller: true,
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Icon(
                      postingInGroup
                          ? Icons.groups_rounded
                          : Icons.public_rounded,
                      size: 12.sp,
                      color: palette.accent,
                    ),
                    SizedBox(width: 4.w),
                    Flexible(
                      child: Text(
                        postingInGroup
                            ? '${context.tr(AppStrings.postingIn)} $destinationLabel'
                            : '${context.tr(AppStrings.publishingTo)} $destinationLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          color: palette.accent,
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

class _WritingSheet extends StatefulWidget {
  final _StudioPalette palette;
  final bool desktop;
  final ValueNotifier<TextDirection> textDirectionNotifier;
  final String? initialValue;
  final String hint;
  final ValueChanged<String> onChanged;

  const _WritingSheet({
    required this.palette,
    this.desktop = false,
    required this.textDirectionNotifier,
    required this.initialValue,
    required this.hint,
    required this.onChanged,
  });

  @override
  State<_WritingSheet> createState() => _WritingSheetState();
}

class _WritingSheetState extends State<_WritingSheet> {
  late final HashtagTextEditingController _controller;
  MentionPicker? _picker;

  @override
  void initState() {
    super.initState();
    _controller = HashtagTextEditingController(
      text: widget.initialValue,
      hashtagStyle: TextStyle(
        color: widget.palette.accent,
        fontWeight: FontWeight.w700,
      ),
      mentions: CreatePostInCommunityCubit.get(context).mentions,
    );
    _picker = doctorsPicker(_controller, onInserted: _changed);
  }

  @override
  void didUpdateWidget(covariant _WritingSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.palette.accent != widget.palette.accent) {
      _controller.updateHashtagStyle(TextStyle(
        color: widget.palette.accent,
        fontWeight: FontWeight.w700,
      ));
    }
  }

  void _changed(String text) {
    CreatePostInCommunityCubit.get(context).mentions = _controller.mentions;
    widget.onChanged(text);
  }

  @override
  void dispose() {
    _picker?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final desktop = widget.desktop;
    final radius = desktop ? 12.0 : 22.r;
    final sheet = Material(
      color: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(minHeight: desktop ? 180 : 220.h),
        decoration: BoxDecoration(
          color: palette.sheet,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: palette.line.withOpacity(0.65)),
          boxShadow: palette.isDark || desktop
              ? null
              : [
                  BoxShadow(
                    color: AppColors.brand(context).withOpacity(0.08),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!desktop)
                Container(
                  width: 4.w,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        palette.accent,
                        palette.accent.withOpacity(0.15),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    desktop ? 16 : 14.w,
                    desktop ? 14 : 16.h,
                    desktop ? 16 : 16.w,
                    desktop ? 12 : 14.h,
                  ),
                  child: ValueListenableBuilder<TextDirection>(
                    valueListenable: widget.textDirectionNotifier,
                    builder: (context, textDirection, _) {
                      return MentionKeys(
                        picker: _picker,
                        child: TextField(
                        controller: _controller,
                        style: TextStyle(
                          color: palette.ink,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          height: 1.55,
                          letterSpacing: -0.15,
                        ),
                        onTapOutside: (_) => FocusScope.of(context).unfocus(),
                                        decoration: InputDecoration(
                          hintText: widget.hint,
                                          hintStyle: TextStyle(
                            color: palette.muted.withOpacity(0.85),
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w500,
                            height: 1.55,
                                          ),
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          errorBorder: InputBorder.none,
                                          focusedErrorBorder: InputBorder.none,
                                          disabledBorder: InputBorder.none,
                                          filled: false,
                          contentPadding: EdgeInsets.zero,
                                        ),
                                        keyboardType: TextInputType.multiline,
                                        maxLines: null,
                        minLines: 7,
                                        textDirection: textDirection,
                        onChanged: _changed,
                        ),
                      );
                                    },
                                  ),
                ),
              ),
                                ],
                              ),
                            ),
      ),
    );
    final picker = _picker;
    return Column(
      children: [
        sheet,
        if (picker != null)
          MentionList(
            picker: picker,
            margin: const EdgeInsets.only(top: 10),
          ),
      ],
    );
  }
}

class _CharacterMeter extends StatelessWidget {
  final _StudioPalette palette;
  final int length;
  final int max;

  const _CharacterMeter({
    required this.palette,
    required this.length,
    required this.max,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (length / max).clamp(0.0, 1.0);
    final nearLimit = length > max * 0.9;
    final tooLong = PostLimits.tooLong(length);

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 3.h,
              // Light enough not to look like a full line at 0.
              backgroundColor: palette.line.withOpacity(0.3),
              valueColor: AlwaysStoppedAnimation(
                nearLimit ? const Color(0xFFD23A4E) : palette.accent,
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
                                                Text(
          '${tooLong == null ? '' : '$tooLong · '}$length / $max',
                                                  style: TextStyle(
            fontSize: 10.sp,
            fontWeight: FontWeight.w600,
            color: nearLimit ? context.tokens.danger : palette.muted,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

class _BallotCard extends StatelessWidget {
  final _StudioPalette palette;
  final PollModel poll;

  /// Already posted: shown as it is.
  final bool isPublished;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BallotCard({
    required this.palette,
    required this.poll,
    required this.isPublished,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: palette.sheet,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: palette.line.withOpacity(0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: palette.accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  context.tr(AppStrings.poll).toUpperCase(),
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: palette.accent,
                  ),
                ),
              ),
              const Spacer(),
              if (isPublished)
                Icon(Icons.lock_outline, size: 16.sp, color: palette.muted)
              else ...[
                _MiniIconBtn(
                  palette: palette,
                  icon: Icons.edit_outlined,
                  onTap: onEdit,
                ),
                SizedBox(width: 6.w),
                _MiniIconBtn(
                  palette: palette,
                  icon: Icons.delete_outline_rounded,
                  onTap: onDelete,
                  danger: true,
                ),
              ],
            ],
          ),
          if (poll.question?.isNotEmpty ?? false) ...[
            SizedBox(height: 12.h),
                                                  Text(
              poll.question!,
                                                    style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15.sp,
                color: palette.ink,
                letterSpacing: -0.2,
              ),
            ),
          ],
          SizedBox(height: 12.h),
          ...?(poll.options?.asMap().entries.map((entry) {
            final i = entry.key;
            final option = entry.value;
                                                  return Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
                decoration: BoxDecoration(
                  color: palette.toolBg.withOpacity(palette.isDark ? 0.7 : 1),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                                                    child: Row(
                                                      children: [
                    Container(
                      width: 22.w,
                      height: 22.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: palette.accent, width: 1.4),
                      ),
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w800,
                          color: palette.accent,
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                                                        Expanded(
                                                          child: Text(
                                                            option,
                                                            style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: palette.ink,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                ),
                                                    ),
                                                  );
                                                })),
          if (isPublished)
            Text(
              context.tr(PollRules.published),
              key: const ValueKey('poll-published'),
              style: TextStyle(fontSize: 12.sp, color: palette.muted),
            )
          else if ((poll.allowMultipleChoices ?? false) ||
              (poll.allowAddOptions ?? false) ||
              (poll.showNames ?? false)) ...[
            SizedBox(height: 4.h),
            if (poll.allowMultipleChoices ?? false)
                                                        buildSettingItem(
                icon: Icons.check_box_outlined,
                label: context.tr(AppStrings.allowMultipleChoices),
              ),
            if (poll.allowAddOptions ?? false)
                                                        buildSettingItem(
                icon: Icons.add_circle_outline,
                label: context.tr(AppStrings.allowAddOptions),
              ),
            if (poll.showNames ?? false)
              buildSettingItem(
                icon: Icons.visibility_outlined,
                label: context.tr(PollRules.showNames),
              ),
          ],
        ],
      ),
    );
  }
}

class _MiniIconBtn extends StatelessWidget {
  final _StudioPalette palette;
  final IconData icon;
  final VoidCallback onTap;
  final bool danger;

  const _MiniIconBtn({
    required this.palette,
    required this.icon,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.toolBg,
      borderRadius: BorderRadius.circular(10.r),
      child: Semantics(
        button: true,
        label: iconSemanticLabel(context, icon),
        child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Padding(
          padding: EdgeInsets.all(8.w),
          child: Icon(
            icon,
            size: 16.sp,
            color: danger ? const Color(0xFFD23A4E) : palette.ink,
          ),
                                      ),
                                    ),
      ),
                                  );
  }
}

class _MediaFilmstrip extends StatelessWidget {
  final _StudioPalette palette;
  final int localCount;
  final Widget Function(int index) localBuilder;
  final void Function(int index) onRemoveLocal;
  final int remoteCount;
  final Widget Function(int index) remoteBuilder;
  final void Function(int index) onRemoveRemote;

  const _MediaFilmstrip({
    required this.palette,
    required this.localCount,
    required this.localBuilder,
    required this.onRemoveLocal,
    required this.remoteCount,
    required this.remoteBuilder,
    required this.onRemoveRemote,
  });

  @override
  Widget build(BuildContext context) {
    final total = localCount + remoteCount;
                                return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
        Text(
          '${context.tr(AppStrings.attachmentsUpper)} · $total',
          style: TextStyle(
            fontSize: 10.sp,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
            color: palette.muted,
          ),
        ),
        SizedBox(height: 10.h),
        SizedBox(
          height: 108.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: total,
            separatorBuilder: (_, __) => SizedBox(width: 10.w),
                                          itemBuilder: (context, index) {
              final isLocal = index < localCount;
              final localIndex = index;
              final remoteIndex = index - localCount;
                                            return Stack(
                                              children: [
                  Container(
                    width: 108.w,
                    height: 108.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: palette.line),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: isLocal
                        ? localBuilder(localIndex)
                        : remoteBuilder(remoteIndex),
                  ),
                  Positioned(
                    top: 6.h,
                    right: 6.w,
                    child: Material(
                      color: Colors.black.withOpacity(0.55),
                      shape: const CircleBorder(),
                      child: Semantics(
                        button: true,
                        label: context.tr('Remove'),
                        child: InkWell(
                        customBorder: const CircleBorder(),
                                                  onTap: () {
                          if (isLocal) {
                            onRemoveLocal(localIndex);
                          } else {
                            onRemoveRemote(remoteIndex);
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.all(5.w),
                                                    child: Icon(
                            Icons.close_rounded,
                            size: 14.sp,
                            color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                      ),
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                      ),
      ],
    );
  }
}

class _StudioDock extends StatelessWidget {
  final _StudioPalette palette;
  final bool desktop;
  final bool isKeyboardVisible;
  final bool isEdit;
  final PollModel? poll;
  final PostCommunityModel? feed;
  final VoidCallback onCreatePoll;
  final VoidCallback onPickGallery;
  final VoidCallback onPickCamera;
  final VoidCallback onSubmit;
  final Widget submitListener;

  const _StudioDock({
    required this.palette,
    required this.desktop,
    required this.isKeyboardVisible,
    required this.isEdit,
    required this.poll,
    required this.feed,
    required this.onCreatePoll,
    required this.onPickGallery,
    required this.onPickCamera,
    required this.onSubmit,
    required this.submitListener,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CreatePostInCommunityCubit, CreatePostInCommunityState>(
                          builder: (context, state) {
                            return state.maybeWhen(
                              orElse: () => const SizedBox.shrink(),
                              loaded: (
                                postLength,
                                changeCounter,
                                isImagePick,
                                isUploadPostLoading,
                                isUploadPostLoaded,
                                message,
                              ) {
            final cubit = CreatePostInCommunityCubit.get(context);
            final hasPoll = poll != null || (cubit.editableFeed?.poll != null);
            final hasImages = cubit.imagesPicked.isNotEmpty ||
                (cubit.editableFeed?.mediaPath?.isNotEmpty ?? false);

            // A case keeps its words only: no pictures, no poll of its own.
            final isCase = feed?.casePost?.isCase ?? false;
            final isPublishedPoll = feed?.poll != null && !isCase;
            final ready =
                cubit.hasSomethingToPost(poll) &&
                postLength <= PostLimits.letters;
            // Keep the writing area clear while typing (phone).
            if (!desktop && isKeyboardVisible) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [submitListener],
              );
            }

            // Desktop: compact tool strip (publish lives in the top bar).
            if (desktop) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  submitListener,
                  Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: ContentWidth.compose,
                      ),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: palette.sheet,
                          border: Border(
                            top: BorderSide(color: palette.line),
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                        child: isImagePick
                            ? const Center(
                                child: SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                  ),
                                ),
                              )
                            : Row(
                                children: [
                                  if (!hasPoll) ...[
                                    _DesktopToolButton(
                                      palette: palette,
                                      icon: Icons.image_outlined,
                                      label: context.tr(AppStrings.gallery),
                                      onTap: onPickGallery,
                                    ),
                                    const SizedBox(width: 8),
                                    _DesktopToolButton(
                                      palette: palette,
                                      icon: Icons.photo_camera_outlined,
                                      label: context.tr(AppStrings.camera),
                                      onTap: onPickCamera,
                                    ),
                                    if (!hasImages) const SizedBox(width: 8),
                                  ],
                                  if (!hasImages && !isPublishedPoll)
                                    _DesktopToolButton(
                                      palette: palette,
                                      icon: Icons.how_to_vote_outlined,
                                      label: context.tr(AppStrings.poll),
                                      onTap: onCreatePoll,
                                    ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              );
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
                                        children: [
                submitListener,
                Container(
                  decoration: BoxDecoration(
                    color: palette.sheet.withOpacity(0.96),
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(26.r)),
                    border: Border(
                      top: BorderSide(color: palette.line.withOpacity(0.8)),
                    ),
                    boxShadow: palette.isDark
                        ? null
                        : [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 20,
                              offset: const Offset(0, -6),
                            ),
                          ],
                  ),
                  child: SafeArea(
                    top: false,
                    minimum: EdgeInsets.only(bottom: 10.h),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
                      child: isImagePick
                          ? Padding(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              child: Center(
                                child: SizedBox(
                                  width: 26.w,
                                  height: 26.w,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: palette.accent,
                                  ),
                                ),
                              ),
                            )
                          : Column(
                              children: [
                                if (!isCase && !isPublishedPoll) Row(
                                  children: [
                                    _ToolChip(
                                      palette: palette,
                                      icon: Icons.image_outlined,
                                      label: context.tr(AppStrings.gallery),
                                      onTap: hasPoll ? null : onPickGallery,
                                    ),
                                    SizedBox(width: 8.w),
                                    _ToolChip(
                                      palette: palette,
                                      icon: Icons.photo_camera_outlined,
                                      label: context.tr(AppStrings.camera),
                                      onTap: hasPoll ? null : onPickCamera,
                                    ),
                                    SizedBox(width: 8.w),
                                    _ToolChip(
                                      palette: palette,
                                      icon: Icons.how_to_vote_outlined,
                                      label: context.tr(AppStrings.poll),
                                      onTap: hasImages ? null : onCreatePoll,
                                    ),
                                  ],
                                ),
                                if (!isCase &&
                                    !isPublishedPoll &&
                                    (hasImages || hasPoll))
                                  Padding(
                                    padding: EdgeInsets.only(top: 8.h),
                                    child: Text(
                                      context.tr(
                                        'A post has photos or a poll, not both.',
                                      ),
                                      key: const ValueKey('photos-or-poll'),
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: palette.muted,
                                      ),
                                    ),
                                  ),
                                if (!isPublishedPoll) SizedBox(height: 12.h),
                                if (!cubit.hasSomethingToPost(poll) &&
                                    !isUploadPostLoading)
                                  Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: NLMissingLine(
                                      [
                                        context.tr(
                                          isCase
                                              ? AppStrings.content
                                              : hasPoll
                                              ? PollRules.textOrQuestion
                                              : 'Text or a photo',
                                        ),
                                      ],
                                      padding: EdgeInsets.only(bottom: 8.h),
                                    ),
                                  ),
                                SizedBox(
                                  width: double.infinity,
                                  height: 40.h,
                                  child: Material(
                                    color: ready || isUploadPostLoading
                                        ? palette.cta
                                        : context.nl.segmentTrack,
                                    borderRadius: BorderRadius.circular(12.r),
                                    child: InkWell(
                                      key: const ValueKey('composer-submit'),
                                      onTap: isUploadPostLoading || !ready
                                          ? null
                                          : onSubmit,
                                      borderRadius: BorderRadius.circular(12.r),
                                      child: Center(
                                        child: isUploadPostLoading
                                            ? Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                                  SizedBox(
                                                    width: 16.w,
                                                    height: 16.w,
                                                    child:
                                                        const CircularProgressIndicator(
                                                      strokeWidth: 2.2,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  SizedBox(width: 10.w),
                                                  Text(
                                                    isEdit
                                                        ? context.tr(
                                                            AppStrings
                                                                .savingEllipsis,
                                                          )
                                                        : context.tr(
                                                            AppStrings
                                                                .publishingEllipsis,
                                                          ),
                                              style: TextStyle(
                                                      fontSize: 12.sp,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.send_rounded,
                                                    size: 15.sp,
                                                    color: ready
                                                        ? Colors.white
                                                        : context.nl.muted,
                                                  ),
                                                  SizedBox(width: 6.w),
                                                  Text(
                                                    isEdit
                                                        ? context
                                                            .tr(AppStrings.save)
                                                        : context.tr(
                                                            AppStrings.addPost),
                                              style: TextStyle(
                                                      fontSize: 12.sp,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: ready
                                                        ? Colors.white
                                                        : context.nl.muted,
                                                      letterSpacing: -0.2,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
    );
  }
}

class _ToolChip extends StatelessWidget {
  final _StudioPalette palette;
  final IconData icon;
  final String label;

  /// Null while the other kind (photos or a poll) is on the post.
  final VoidCallback? onTap;

  const _ToolChip({
    required this.palette,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: palette.toolBg,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 11.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16.sp,
                  color: onTap == null
                      ? palette.muted.withOpacity(0.5)
                      : palette.accent,
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: onTap == null
                          ? palette.muted.withOpacity(0.6)
                          : palette.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopToolButton extends StatelessWidget {
  final _StudioPalette palette;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DesktopToolButton({
    required this.palette,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.toolBg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: palette.accent),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: palette.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
