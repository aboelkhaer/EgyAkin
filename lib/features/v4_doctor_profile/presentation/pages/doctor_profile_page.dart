import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'dart:async';

import 'package:egy_akin/app/constants/app_strings.dart';
import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/shared/permissions/app_permissions.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../community_moderation/presentation/community_moderation.dart';
import '../../../doctor_info_view/presentation/cubit/doctor_info_view_cubit.dart';
import '../../../v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show PatientPanel;
import '../../../v4_centers/data/centers_api.dart';
import '../../data/doctor_papers_api.dart';
import '../../data/doctor_profile_api.dart';
import '../../data/doctor_profile_models.dart';
import '../cubit/doctor_profile_cubit.dart';
import '../doctor_profile_links.dart';
import '../sheets/interests_sheet.dart';
import '../sheets/profile_entry_sheets.dart';
import '../sheets/profile_sheet_frame.dart';
import '../sheets/profile_text_sheets.dart';
import '../widgets/follow_button.dart';
import '../widgets/profile_account_details.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/profile_parts.dart';
import '../widgets/profile_sections.dart';
import '../widgets/profile_work_cards.dart';
import 'my_papers_page.dart';
import 'profile_visibility_page.dart';

/// A doctor's professional profile, or the older screen on a server that has
/// no profiles yet.
class DoctorProfilePage extends StatefulWidget {
  const DoctorProfilePage({
    super.key,
    required this.api,
    required this.links,
    this.doctorId,
    this.centers,
    this.papers,
    this.saveOrcid,
    this.contributorSwitch,
    this.openAt,
    this.olderScreen,
    this.accountDetails,
    this.toCardReview = false,
    this.toDetails = false,
  });

  /// Reads the account details an administrator sees under the profile.
  final DoctorInfoViewCubit Function()? accountDetails;

  /// Scrolls to the syndicate card review, or to the account details.
  final bool toCardReview;
  final bool toDetails;

  final DoctorProfileApi api;
  final DoctorProfileLinks links;

  /// Null for my own profile.
  final String? doctorId;

  /// The list of workplaces to choose from; null leaves only typing one.
  final CentersApi? centers;

  /// Lets me add my own papers; null only shows them.
  final DoctorPapersApi? papers;

  /// Keeps an ORCID typed for the paper search on my account.
  final Future<void> Function(String orcid)? saveOrcid;

  /// "Show my name on the public contributors page", for my visibility page.
  final Widget? contributorSwitch;

  /// A [ProfileSection] to scroll to once the profile is here.
  final String? openAt;
  final WidgetBuilder? olderScreen;

  @override
  State<DoctorProfilePage> createState() => _DoctorProfilePageState();
}

class _DoctorProfilePageState extends State<DoctorProfilePage> {
  late final _cubit = DoctorProfileCubit(widget.api, doctorId: widget.doctorId);
  late final DoctorInfoViewCubit? _details = widget.doctorId == null
      ? null
      : widget.accountDetails?.call();

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
    _details?.getDoctorInfo(widget.doctorId!);
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    _details?.doctorInfoViewScrollController.dispose();
    unawaited(_details?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocSelector<DoctorProfileCubit, DoctorProfileState, bool>(
        bloc: _cubit,
        selector: (state) =>
            state.problem == DoctorProfileProblem.unsupported ||
            // An administrator still reaches the account of a doctor whose
            // profile cannot be read.
            (_details != null &&
                (state.problem == DoctorProfileProblem.notFound ||
                    ((widget.toCardReview || widget.toDetails) &&
                        state.problem != null))),
        builder: (context, unsupported) {
          final older = widget.olderScreen;
          // The older screen keeps its own look: no new-look theme over it.
          return unsupported && older != null
              ? older(context)
              : NewLookTheme(
                  child: _ProfileScreen(
                    page: widget,
                    cubit: _cubit,
                    details: _details,
                  ),
                );
        },
      );
}

/// The profile itself. On my own one every part can be edited. One column on
/// phones, two on wide windows.
class _ProfileScreen extends StatefulWidget {
  const _ProfileScreen({required this.page, required this.cubit, this.details});

  final DoctorInfoViewCubit? details;

  final DoctorProfilePage page;
  final DoctorProfileCubit cubit;

  @override
  State<_ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<_ProfileScreen> {
  static const _twoColumns = 860.0;

  final _openAtKey = GlobalKey();
  final _detailsKey = GlobalKey();
  Timer? _reload;

  @override
  void dispose() {
    _reload?.cancel();
    super.dispose();
  }

  bool _scrolled = false;
  bool _savingPhoto = false;
  bool _allAchievements = false;
  bool _allPapers = false;

  DoctorProfileCubit get _cubit => widget.cubit;
  DoctorProfileApi get _api => widget.page.api;
  DoctorProfileLinks get _links => widget.page.links;

  void _scrollToSection() {
    if (_scrolled || widget.page.openAt == null) return;
    _scrolled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _openAtKey.currentContext;
      if (target == null) return;
      unawaited(
        Scrollable.ensureVisible(
          target,
          duration: NewLookMetrics.reduceMotion(target)
              ? Duration.zero
              : NewLookMetrics.page,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DoctorProfileCubit, DoctorProfileState>(
      bloc: _cubit,
      builder: (context, state) {
        final problem = state.problem;
        final profile = state.profile;
        if (profile != null) _scrollToSection();
        final title = context.tr(
          _cubit.isMine ? 'My profile' : 'Doctor profile',
        );
        if (!context.isDesktopLayout) {
          return _phone(context, title, state);
        }
        return NLPageScaffold(
          title: title,
          maxWidth: 1100,
          desktopMaxWidth: ContentWidth.dashboard,
          child: profile != null
              ? _profile(context, profile)
              : problem == null
              ? const ProfileSkeleton(
                  key: ValueKey('profile-loading'),
                  heights: [260, 120, 180],
                )
              : _problem(context, problem),
        );
      },
    );
  }

  /// A phone: the doctor's head across the whole width, under a wine bar.
  Widget _phone(BuildContext context, String title, DoctorProfileState state) {
    final c = context.nl;
    final pad = MediaQuery.paddingOf(context);
    final profile = state.profile;
    final problem = state.problem;
    final menu = profile == null
        ? const <ProfileMenuAction>[]
        : _menu(context, profile);
    final completeness = profile?.completeness;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: c.background,
        body: SafeArea(
          top: false,
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PatientPanel(
                flat: true,
                padding: EdgeInsets.fromLTRB(14, pad.top + 6, 14, 8),
                child: Row(
                  children: [
                    IconButton(
                      key: const ValueKey('nl-page-back'),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onPressed: () => Navigator.of(context).maybePop(),
                      style: IconButton.styleFrom(
                        fixedSize: const Size.square(40),
                        minimumSize: const Size.square(40),
                        padding: EdgeInsets.zero,
                        backgroundColor: Colors.white.withValues(alpha: .1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: c.panelText,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PageFromLine(
                        name: title,
                        color: c.panelMuted,
                        child: Semantics(
                          header: true,
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.nlType.label.copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: c.panelText,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (menu.isNotEmpty)
                      ProfileMoreMenu(actions: menu, onPanel: true),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.only(bottom: 32 + pad.bottom),
                  child: profile == null
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: problem == null
                              ? const ProfileSkeleton(
                                  key: ValueKey('profile-loading'),
                                  heights: [260, 120, 180],
                                )
                              : _problem(context, problem),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _header(context, profile, hero: true),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 720,
                                  ),
                                  child: _column([
                                    if (completeness != null &&
                                        completeness.missing.isNotEmpty)
                                      ProfileCompletenessCard(
                                        completeness: completeness,
                                        onItem: (key) =>
                                            _complete(profile, key),
                                      ),
                                    ..._phoneOrder(context, profile),
                                    ?_details(context, profile),
                                  ]),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The account details and the administrator's tools.
  Widget? _details(BuildContext context, DoctorProfile p) {
    final details = widget.details;
    if (details == null || p.isMe) return null;
    return BlocProvider.value(
      value: details,
      child: ProfileAccountDetails(
        doctorId: '${p.id}',
        homeData: _links.homeData,
        toCardReview: widget.page.toCardReview,
        toDetails: widget.page.toDetails,
        onPatients: () => _links.openPatients(p),
        key: _detailsKey,
        onPoints: p.header.verified
            ? null
            : () => _links.openPoints(context, p),
        onPosts: p.counts.posts != null ? null : () => _links.openPosts(p),
        onChanged: () {
          _reload?.cancel();
          _reload = Timer(
            const Duration(milliseconds: 800),
            () => unawaited(_cubit.load()),
          );
        },
      ),
    );
  }

  Widget _problem(BuildContext context, DoctorProfileProblem problem) {
    final missing = problem == DoctorProfileProblem.notFound;
    return ProfileLoadProblem(
      key: const ValueKey('profile-problem'),
      text: missing ? context.tr('This doctor was not found') : null,
      offline: problem == DoctorProfileProblem.offline,
      onRetry: missing ? null : _cubit.load,
    );
  }

  Widget _profile(BuildContext context, DoctorProfile p) {
    final completeness = p.completeness;
    final incomplete = completeness != null && completeness.missing.isNotEmpty;
    final main = <Widget?>[
      _about(context, p),
      _positions(context, p),
      _education(context, p),
      _papers(context, p),
      _posts(context, p),
    ].nonNulls.toList();
    final side = <Widget?>[
      _research(context, p),
      _interests(context, p),
      _certificates(context, p),
      _achievements(context, p),
    ].nonNulls.toList();
    // A colleague may show little: both columns still hold something.
    if (side.isEmpty && !incomplete && main.length > 1) {
      side.add(main.removeLast());
    } else if (main.isEmpty && side.length > 1) {
      main.add(side.removeAt(0));
    }
    final oneColumn = main.isEmpty || (side.isEmpty && !incomplete);
    return LayoutBuilder(
      builder: (context, box) {
        final top = [
          _header(context, p),
          if (incomplete)
            ProfileCompletenessCard(
              completeness: completeness,
              onItem: (key) => _complete(p, key),
            ),
        ];
        final details = _details(context, p);
        if (box.maxWidth < _twoColumns) {
          return _column([...top, ..._phoneOrder(context, p), ?details]);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            top.first,
            const SizedBox(height: 16),
            if (oneColumn)
              _column([...top.skip(1), ...main, ...side], gap: 16)
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: _column(main, gap: 16)),
                  const SizedBox(width: 16),
                  Expanded(child: _column([...top.skip(1), ...side], gap: 16)),
                ],
              ),
            if (details != null) ...[const SizedBox(height: 16), details],
          ],
        );
      },
    );
  }

  Iterable<Widget> _phoneOrder(BuildContext context, DoctorProfile p) =>
      <Widget?>[
        _about(context, p),
        _research(context, p),
        _positions(context, p),
        _education(context, p),
        _interests(context, p),
        _papers(context, p),
        _certificates(context, p),
        _achievements(context, p),
        _posts(context, p),
      ].nonNulls;

  Widget _column(Iterable<Widget> children, {double gap = 12}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, child) in children.indexed) ...[
        if (i > 0) SizedBox(height: gap),
        child,
      ],
    ],
  );

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _header(BuildContext context, DoctorProfile p, {bool hero = false}) {
    final photo = p.header.image;
    return ProfileHeaderCard(
      profile: p,
      hero: hero,
      buttons: p.isMe ? _myButtons(context, p) : _theirButtons(context, p),
      menu: hero ? const [] : _menu(context, p),
      onPhoto: photo == null ? null : () => _links.openPhoto(context, photo),
      photoAction: p.isMe ? _photoButton(context) : null,
      onEditHeadline: p.isMe ? () => _editHeadline(p) : null,
      onFollowers: () => _openFollows(p, FollowList.followers),
      onFollowing: () => _openFollows(p, FollowList.following),
      onPosts: () => _links.openPosts(p),
      onPoints: () => _links.openPoints(context, p),
    );
  }

  List<Widget> _theirButtons(BuildContext context, DoctorProfile p) {
    final follow = p.follow;
    return [
      if (follow != null && follow.showsButton)
        FollowButton(
          api: _api,
          doctorId: p.id,
          isFollowing: follow.isFollowing,
          source: 'profile',
          onChanged: (result) => _cubit.show(
            p.withFollow(result.follow, followers: result.followers),
          ),
        ),
      if (follow?.canMessage ?? true)
        NLSecondaryButton(
          key: const ValueKey('profile-message'),
          radius: 14,
          label: context.tr('Send a message'),
          leading: _buttonIcon(context, Icons.chat_bubble_outline_rounded),
          height: NewLookMetrics.denseButtonHeight,
          fontSize: 15,
          onPressed: () => _links.openChat(p),
        ),
    ];
  }

  Widget _buttonIcon(BuildContext context, IconData icon) =>
      Icon(icon, size: 18, color: context.nl.accent);

  List<Widget> _myButtons(BuildContext context, DoctorProfile p) => [
    NLPrimaryButton(
      key: const ValueKey('profile-visibility'),
      label: context.tr('Who sees it'),
      icon: Icons.visibility_outlined,
      arrow: false,
      radius: 14,
      height: NewLookMetrics.denseButtonHeight,
      fontSize: 15,
      onPressed: _openVisibility,
    ),
    NLSecondaryButton(
      key: const ValueKey('profile-account'),
      radius: 14,
      label: context.tr('Edit Profile'),
      leading: _buttonIcon(context, Icons.edit_outlined),
      height: NewLookMetrics.denseButtonHeight,
      fontSize: 15,
      onPressed: _editAccount,
    ),
  ];

  List<ProfileMenuAction> _menu(BuildContext context, DoctorProfile p) {
    final url = p.publicUrl;
    final reviews =
        !p.isMe &&
        PermissionHelper.canPermission(AppPermissions.viewAdminSideInProfiles);
    void moderate(String choice) => unawaited(
      onModerationSelected(
        context,
        choice,
        ModerationTarget.ofDoctor(p.id, p.header.fullName),
      ),
    );
    return [
      if (url != null)
        ProfileMenuAction(
          key: 'share',
          icon: Icons.ios_share_rounded,
          label: context.tr('Share profile'),
          onTap: () => unawaited(_links.share(url)),
        ),
      // Only for administrators: the details under this profile.
      if (reviews)
        ProfileMenuAction(
          key: 'details',
          icon: Icons.badge_outlined,
          label: context.tr('Contact and account details'),
          onTap: () {
            final target = _detailsKey.currentContext;
            if (target == null) {
              unawaited(_links.openDoctor(p.id, accountDetails: true));
              return;
            }
            unawaited(
              Scrollable.ensureVisible(
                target,
                duration: NewLookMetrics.reduceMotion(target)
                    ? Duration.zero
                    : NewLookMetrics.page,
              ),
            );
          },
        ),
      if (!p.isMe)
        ProfileMenuAction(
          key: 'report',
          icon: Icons.flag_outlined,
          label: context.tr(AppStrings.reportDoctor),
          onTap: () => moderate(kReportMenuValue),
        ),
      if (!p.isMe)
        ProfileMenuAction(
          key: 'block',
          icon: Icons.block_rounded,
          label: context.tr(AppStrings.block),
          onTap: () => moderate(kBlockMenuValue),
        ),
    ];
  }

  Widget _photoButton(BuildContext context) {
    final c = context.nl;
    return Material(
      color: c.primary,
      shape: CircleBorder(side: BorderSide(color: c.surface, width: 2)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 36,
        height: 36,
        child: _savingPhoto
            ? Padding(
                padding: const EdgeInsets.all(9),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: c.onPrimary,
                ),
              )
            : IconButton(
                key: const ValueKey('profile-change-photo'),
                tooltip: context.tr('Change photo'),
                padding: EdgeInsets.zero,
                onPressed: _changePhoto,
                icon: Icon(
                  Icons.photo_camera_outlined,
                  size: 18,
                  color: c.onPrimary,
                ),
              ),
      ),
    );
  }

  // ── Sections ──────────────────────────────────────────────────────────────

  Widget? _section(
    BuildContext context,
    DoctorProfile p,
    String section, {
    required String title,
    required IconData icon,
    required Widget? child,
    List<Widget> actions = const [],
    String? invite,
    VoidCallback? onInvite,
    Widget? invitation,
  }) {
    // A part with nothing in it is only shown to its owner, as an invitation.
    final body =
        child ??
        (p.isMe && invite != null && onInvite != null
            ? invitation ?? _Invite(text: invite, onTap: onInvite)
            : null);
    if (body == null) return null;
    final card = ProfileSectionCard(
      key: ValueKey('section-$section'),
      title: title,
      icon: icon,
      actions: child == null ? const [] : actions,
      hiddenFromOthers:
          child != null && p.settings != null && !p.settings!.isShown(section),
      child: body,
    );
    return widget.page.openAt == section
        ? KeyedSubtree(key: _openAtKey, child: card)
        : card;
  }

  List<Widget> _edit(
    BuildContext context,
    DoctorProfile p,
    String section,
    VoidCallback onTap, {
    String? add,
  }) => [
    if (p.isMe && add != null)
      NLLink(
        key: ValueKey('edit-$section'),
        icon: Icons.add_rounded,
        label: context.tr(add),
        onTap: onTap,
      )
    else if (p.isMe)
      ProfileIconAction(
        key: ValueKey('edit-$section'),
        icon: Icons.edit_outlined,
        label: context.tr('Edit'),
        onTap: onTap,
      ),
  ];

  Widget? _about(BuildContext context, DoctorProfile p) => _section(
    context,
    p,
    ProfileSection.about,
    title: context.tr('About the doctor'),
    icon: Icons.notes_rounded,
    invite: context.tr('Write about your work'),
    onInvite: () => _editAbout(p),
    actions: _edit(context, p, ProfileSection.about, () => _editAbout(p)),
    child: p.about == null ? null : ProfileAboutText(p.about!),
  );

  Widget? _positions(BuildContext context, DoctorProfile p) {
    final lang = profileLanguage(context);
    return _section(
      context,
      p,
      ProfileSection.positions,
      title: context.tr('Experience'),
      icon: Icons.work_outline_rounded,
      invite: context.tr('Add where you work now or worked before'),
      onInvite: _editPosition,
      actions: _edit(
        context,
        p,
        ProfileSection.positions,
        _editPosition,
        add: 'Add a job',
      ),
      child: p.positions.isEmpty
          ? null
          : ProfileRows(
              rows: [
                for (final position in p.positions)
                  ProfileRow(
                    key: ValueKey('position-${position.id}'),
                    title: position.title,
                    lines: [
                      ?position.placeFor(lang),
                      ?positionYears(context, position),
                    ],
                    trailing: _pencil(context, p),
                    onTap: p.isMe ? () => _editPosition(position) : null,
                  ),
              ],
            ),
    );
  }

  Widget? _education(BuildContext context, DoctorProfile p) => _section(
    context,
    p,
    ProfileSection.education,
    title: context.tr('Education'),
    icon: Icons.school_outlined,
    invite: context.tr('Add your degrees'),
    onInvite: _editEducation,
    actions: _edit(
      context,
      p,
      ProfileSection.education,
      _editEducation,
      add: 'Add a degree',
    ),
    child: p.education.isEmpty
        ? null
        : ProfileRows(
            rows: [
              for (final education in p.education)
                ProfileRow(
                  key: ValueKey('education-${education.id}'),
                  title: education.degree,
                  lines: [
                    ?education.institution,
                    if (education.year != null) '${education.year}',
                  ],
                  trailing: _pencil(context, p),
                  onTap: p.isMe ? () => _editEducation(education) : null,
                ),
            ],
          ),
  );

  Widget? _pencil(BuildContext context, DoctorProfile p) => p.isMe
      ? Icon(Icons.edit_outlined, size: 18, color: context.nl.muted)
      : null;

  Widget? _interests(BuildContext context, DoctorProfile p) => _section(
    context,
    p,
    ProfileSection.interests,
    title: context.tr('Interests'),
    icon: Icons.interests_outlined,
    invite: context.tr('Choose the fields you work on'),
    onInvite: () => _editInterests(p),
    actions: _edit(
      context,
      p,
      ProfileSection.interests,
      () => _editInterests(p),
    ),
    child: p.interests.isEmpty ? null : ProfileInterests(p.interests),
  );

  Widget? _research(BuildContext context, DoctorProfile p) {
    // Numbers of patients: not for a community account.
    if (signedInIsCommunityOnly()) return null;
    final research = p.research;
    return _section(
      context,
      p,
      ProfileSection.research,
      title: context.tr('Research numbers'),
      icon: Icons.insights_rounded,
      child: research == null
          ? null
          : ProfileResearchNumbers(
              research,
              onCases: () => _links.openPatients(p),
            ),
    );
  }

  Widget? _papers(BuildContext context, DoctorProfile p) {
    const few = 5;
    final orcid = p.orcid;
    final shown = _allPapers ? p.papers : p.papers.take(few);
    final canAdd = widget.page.papers != null;
    return _section(
      context,
      p,
      ProfileSection.papers,
      title: context.tr('Papers'),
      icon: Icons.article_outlined,
      invite: context.tr('Add your papers, thesis or posters'),
      onInvite: canAdd ? _openPapers : null,
      invitation: ProfilePapersInvite(onTap: _openPapers),
      actions: canAdd
          ? _edit(context, p, ProfileSection.papers, _openPapers)
          : const [],
      child: p.papers.isEmpty && orcid == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfileTiles(
                  tiles: [
                    for (final paper in shown)
                      ProfilePaperTile(paper: paper, onTap: _opener(paper.url)),
                    if (orcid != null)
                      ProfileOrcidTile(
                        key: const ValueKey('profile-orcid'),
                        orcid: orcid,
                        onTap: () => _links.openUrl('https://orcid.org/$orcid'),
                      ),
                  ],
                ),
                if (p.papers.length > few && !_allPapers)
                  _seeAll(
                    context,
                    const ValueKey('papers-all'),
                    '${context.tr('See all')} (${p.papers.length})',
                    () => setState(() => _allPapers = true),
                  ),
              ],
            ),
    );
  }

  Widget? _certificates(BuildContext context, DoctorProfile p) {
    final dates = context.nlDates('MMM yyyy');
    return _section(
      context,
      p,
      ProfileSection.certificates,
      title: context.tr('Certificates'),
      icon: Icons.workspace_premium_outlined,
      child: p.certificates.isEmpty
          ? null
          : ProfileRows(
              rows: [
                for (final certificate in p.certificates)
                  ProfileRow(
                    title: context.tr('Research contributor certificate'),
                    lines: [
                      if (certificate.periodFrom != null &&
                          certificate.periodTo != null)
                        '${dates.format(certificate.periodFrom!)} – '
                            '${dates.format(certificate.periodTo!)}',
                    ],
                    trailing: _opens(context, certificate.checkUrl),
                    onTap: _opener(certificate.checkUrl),
                  ),
              ],
            ),
    );
  }

  Widget? _achievements(BuildContext context, DoctorProfile p) {
    const few = 4;
    final all = p.achievements;
    final shown = _allAchievements ? all : all.take(few);
    return _section(
      context,
      p,
      ProfileSection.achievements,
      title: context.tr('Achievements'),
      icon: Icons.emoji_events_outlined,
      child: all.isEmpty
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfileRows(
                  rows: [
                    for (final achievement in shown)
                      ProfileRow(
                        title: achievement.name,
                        lines: [?achievement.description],
                        leading: ProfileBadgeImage(achievement.image),
                      ),
                  ],
                ),
                if (all.length > few && !_allAchievements)
                  _seeAll(
                    context,
                    const ValueKey('achievements-all'),
                    '${context.tr('See all')} (${all.length})',
                    () => setState(() => _allAchievements = true),
                  ),
              ],
            ),
    );
  }

  Widget? _posts(BuildContext context, DoctorProfile p) {
    return _section(
      context,
      p,
      ProfileSection.posts,
      title: context.tr('Recent posts'),
      icon: Icons.forum_outlined,
      child: p.recentPosts.isEmpty
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfileTiles(
                  tiles: [
                    for (final post in p.recentPosts)
                      ProfilePostTile(
                        key: ValueKey('post-${post.id}'),
                        post: post,
                        onTap: () => _links.openPost(post.id),
                      ),
                  ],
                ),
                if ((p.counts.posts ?? 0) > p.recentPosts.length)
                  _seeAll(
                    context,
                    const ValueKey('posts-all'),
                    context.tr('See all posts'),
                    () => _links.openPosts(p),
                  ),
              ],
            ),
    );
  }

  Widget _seeAll(
    BuildContext context,
    Key key,
    String label,
    VoidCallback onTap,
  ) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: NLSecondaryButton(
      key: key,
      label: label,
      icon: Icons.arrow_forward_rounded,
      height: 42,
      fontSize: 14,
      onPressed: onTap,
    ),
  );

  Widget? _opens(BuildContext context, String? url) => url == null
      ? null
      : Icon(Icons.open_in_new_rounded, size: 18, color: context.nl.muted);

  VoidCallback? _opener(String? url) =>
      url == null ? null : () => _links.openUrl(url);

  // ── Actions ───────────────────────────────────────────────────────────────

  Future<void> _open(Widget sheet) async {
    final saved = await showProfileSheet(context, sheet);
    if (saved != null && mounted) _cubit.show(saved);
  }

  void _editHeadline(DoctorProfile p) =>
      unawaited(_open(HeadlineSheet(api: _api, initial: p.header.headline)));

  void _editAbout(DoctorProfile p) =>
      unawaited(_open(AboutSheet(api: _api, initial: p.about)));

  void _editPosition([ProfilePosition? position]) => unawaited(
    _open(
      PositionSheet(
        api: _api,
        centers: widget.page.centers,
        position: position,
      ),
    ),
  );

  void _editEducation([ProfileEducation? education]) =>
      unawaited(_open(EducationSheet(api: _api, education: education)));

  void _editInterests(DoctorProfile p) =>
      unawaited(_open(InterestsSheet(api: _api, selected: p.interests)));

  Future<void> _editAccount() async {
    await _links.editAccount();
    if (mounted) await _cubit.load();
  }

  Future<void> _openFollows(DoctorProfile p, FollowList list) =>
      _links.openFollowList(_api, p, list);

  /// Opens a page of my own profile; the browser keeps the profile's address.
  Future<void> _openMine(Widget page) async {
    final mine = _cubit.state.profile?.id;
    await Navigator.of(context).push(
      WebAddress.tag(
        MaterialPageRoute<void>(builder: (_) => NewLookTheme(child: page)),
        mine == null ? null : WebAddress.doctor('$mine'),
      ),
    );
  }

  Future<void> _openVisibility() => _openMine(
    ProfileVisibilityPage(
      api: _api,
      cubit: _cubit,
      onShare: _links.share,
      onOpen: _links.openUrl,
      contributorSwitch: widget.page.contributorSwitch,
    ),
  );

  Future<void> _openPapers() async {
    await _openMine(
      MyPapersPage(
        api: widget.page.papers!,
        onOpenUrl: _links.openUrl,
        saveOrcid: widget.page.saveOrcid,
      ),
    );
    if (mounted) await _cubit.load();
  }

  Future<void> _changePhoto() async {
    if (_savingPhoto) return;
    setState(() => _savingPhoto = true);
    var changed = false;
    try {
      changed = await _links.changePhoto(context);
    } finally {
      if (mounted) setState(() => _savingPhoto = false);
    }
    if (changed && mounted) await _cubit.load();
  }

  Future<void> _uploadCard() async {
    if (_links.isCardPending) {
      showProfileSnack(
        context,
        context.tr('The Syndicate card is being processed for verification.'),
      );
      return;
    }
    await _links.uploadCard();
    if (mounted) await _cubit.load();
  }

  /// Opens what fills [key], one of the server's completeness items.
  void _complete(DoctorProfile p, String key) {
    switch (key) {
      case 'headline':
        _editHeadline(p);
      case ProfileSection.about:
        _editAbout(p);
      case ProfileSection.positions:
        _editPosition();
      case ProfileSection.education:
        _editEducation();
      case ProfileSection.interests:
        _editInterests(p);
      case 'photo':
        unawaited(_changePhoto());
      case 'verified_card':
        unawaited(_uploadCard());
      default:
        // Specialty and anything newer lives with the account details.
        unawaited(_editAccount());
    }
  }
}

/// An empty part of my own profile: what to add, as one tappable line.
class _Invite extends StatelessWidget {
  const _Invite({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Material(
      color: c.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: c.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.add_circle_rounded, size: 20, color: c.accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: context.nlType.label.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: c.accent,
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
