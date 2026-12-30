import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_doctor_profile/presentation/widgets/profile_parts.dart';
import '../data/case_team_api.dart';

/// Finds doctors by name, phone or e-mail.
typedef FindColleagues = Future<List<CaseColleague>> Function(String text);

/// The search the consultations use: only doctors whose card is checked.
Future<List<CaseColleague>> findColleagues(String text) async {
  final result = await sl<GetConsultationSearchUsecase>().execute(
    GetConsultationSearchUsecaseInput(searchContent: text),
  );
  return result.fold(
    (failure) => throw failure,
    (found) => [
      for (final d in found.data ?? const [])
        if (d.id != null && d.isInvited != true)
          CaseColleague(
            id: '${d.id}',
            name: '${d.firstName ?? ''} ${d.lastName ?? ''}'.trim(),
            image: d.image,
            specialty: d.specialty,
            workplace: d.workingplace,
          ),
    ],
  );
}

/// Picks one doctor. [about] says what the choice does; [without] are the
/// doctors it makes no sense to pick (already on the team). Null when closed.
Future<CaseColleague?> pickColleague(
  BuildContext context, {
  required String title,
  required String about,
  required String action,
  required IconData actionIcon,
  Set<String> without = const {},
  FindColleagues find = findColleagues,
}) => showCentersSheet<CaseColleague>(
  context,
  builder: (_) => _PickColleague(
    title: title,
    about: about,
    action: action,
    actionIcon: actionIcon,
    without: without,
    find: find,
  ),
);

class _PickColleague extends StatefulWidget {
  const _PickColleague({
    required this.title,
    required this.about,
    required this.action,
    required this.actionIcon,
    required this.without,
    required this.find,
  });

  final String title;
  final String about;
  final String action;
  final IconData actionIcon;
  final Set<String> without;
  final FindColleagues find;

  @override
  State<_PickColleague> createState() => _PickColleagueState();
}

class _PickColleagueState extends State<_PickColleague> {
  static const _debounce = Duration(milliseconds: 400);

  Timer? _timer;
  int _asked = 0;
  String _text = '';
  bool _searching = false;
  bool _failed = false;
  List<CaseColleague>? _found;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _type(String value) {
    _text = value.trim();
    _timer?.cancel();
    _asked++;
    if (_text.length < 2) {
      setState(() {
        _found = null;
        _searching = _failed = false;
      });
      return;
    }
    setState(() => _searching = true);
    _timer = Timer(_debounce, _search);
  }

  Future<void> _search() async {
    final asked = ++_asked;
    setState(() {
      _searching = true;
      _failed = false;
    });
    List<CaseColleague>? found;
    try {
      found = await widget.find(_text);
    } catch (_) {
      // Shown below with a retry.
    }
    if (!mounted || asked != _asked) return;
    setState(() {
      _searching = false;
      _failed = found == null;
      _found = [
        for (final d in found ?? const <CaseColleague>[])
          if (!widget.without.contains(d.id) && d.name.isNotEmpty) d,
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final found = _found;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLWinePanel(
            borderRadius: BorderRadius.circular(22),
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: nlWineGlass(radius: 14),
                  child: Icon(
                    Icons.person_search_outlined,
                    size: 23,
                    color: c.panelText,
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
                          context.tr(widget.title),
                          style: type.heading2.copyWith(
                            fontSize: 18,
                            height: 1.25,
                            color: c.panelText,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr(widget.about),
                        style: type.small.copyWith(
                          fontSize: 13,
                          height: 1.4,
                          color: c.panelMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          NLTextField(
            key: const ValueKey('colleague-search'),
            label: context.tr('Doctor’s name, phone or e-mail'),
            hint: context.tr('Search'),
            icon: Icons.search_rounded,
            soft: true,
            autofocus: true,
            enableSuggestions: false,
            textInputAction: TextInputAction.search,
            onChanged: _type,
          ),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_searching)
                    const NLSkeleton(
                      kind: NLSkeletonKind.people,
                      count: 3,
                      padding: EdgeInsets.zero,
                    )
                  else if (_failed) ...[
                    NLNotice(
                      text: context.tr("Couldn't load. Try again."),
                      icon: Icons.warning_amber_rounded,
                    ),
                    const SizedBox(height: 10),
                    NLSecondaryButton(
                      key: const ValueKey('colleague-retry'),
                      label: context.tr(AppStrings.tryAgain),
                      icon: Icons.refresh_rounded,
                      height: 46,
                      radius: 14,
                      onPressed: _search,
                    ),
                  ] else if (found != null && found.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: c.field,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: c.hairline),
                      ),
                      child: Row(
                        children: [
                          const NLIconTile(Icons.search_off_rounded),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              context.tr(
                                'No doctor found. Only doctors whose syndicate card is checked show here.',
                              ),
                              key: const ValueKey('colleague-none'),
                              style: type.small.copyWith(
                                fontSize: 13,
                                color: c.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (found == null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: c.accent.withValues(alpha: c.isDark ? .1 : .04),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          for (final (i, (icon, label)) in const [
                            (Icons.badge_outlined, 'Name'),
                            (Icons.phone_outlined, 'Phone'),
                            (Icons.alternate_email_rounded, 'Email'),
                          ].indexed) ...[
                            if (i > 0)
                              Container(
                                width: 1,
                                height: 16,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                color: c.hairline,
                              ),
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(icon, size: 15, color: c.accent),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      context.tr(label),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: type.small.copyWith(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: c.muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  else
                    for (final d in found)
                      _ColleagueRow(
                        colleague: d,
                        action: context.tr(widget.action),
                        icon: widget.actionIcon,
                        onPick: () => Navigator.of(context).pop(d),
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColleagueRow extends StatelessWidget {
  const _ColleagueRow({
    required this.colleague,
    required this.action,
    required this.icon,
    required this.onPick,
  });

  final CaseColleague colleague;
  final String action;
  final IconData icon;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: HomeSurface(
        radius: 18,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ProfileAvatar(
              name: colleague.name,
              image: colleague.image,
              size: 42,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    colleague.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.label.copyWith(
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                  if (colleague.detail.isNotEmpty)
                    Text(
                      colleague.detail,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.small.copyWith(
                        fontSize: 12.5,
                        height: 1.35,
                        color: c.muted,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IntrinsicWidth(
              child: NLSecondaryButton(
                key: ValueKey('colleague-pick-${colleague.id}'),
                label: action,
                icon: icon,
                height: NewLookMetrics.denseButtonHeight,
                radius: 12,
                highlighted: true,
                fontSize: 13.5,
                onPressed: onPick,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
