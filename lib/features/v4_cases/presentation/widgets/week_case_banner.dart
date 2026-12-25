import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/widgets/profile_parts.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../exports.dart';
import '../../data/case_models.dart';
import '../../data/cases_api.dart';
import '../../data/week_store.dart';
import '../cases_links.dart';
import 'week_poll_view.dart';

/// The case of the week above the community feed. Takes no room at all while
/// the feature is off, on v3, or when there is nothing to show. When it was
/// there the last time, its place is kept while it loads, so the feed does
/// not move under a finger.
class WeekCaseBanner extends StatefulWidget {
  const WeekCaseBanner({
    super.key,
    required this.currentDoctorModel,
    required this.homeDataModel,
    this.padding = EdgeInsets.zero,
    this.api,
  });

  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;

  /// Around the banner, only when it is there.
  final EdgeInsetsGeometry padding;
  final CasesApi? api;

  @override
  State<WeekCaseBanner> createState() => _WeekCaseBannerState();
}

class _WeekCaseBannerState extends State<WeekCaseBanner> {
  CasesApi? _api;

  /// Kept while the feed's list drops this row out of view and builds it
  /// again; per doctor, as two accounts can use one phone.
  static (int?, WeekCaseNews?)? _last;

  static const _wasShown = 'week_case_banner_shown';

  WeekCaseNews? _news;
  bool _keepPlace = false;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? (PatientApiSwitch.useV4 ? CasesLinks.api : null);
    if (_last case (
      final doctor,
      final news,
    ) when doctor == widget.currentDoctorModel.id) {
      _news = news;
    } else if (_api != null) {
      unawaited(_keepPlaceIfShownBefore());
    }
    WeekCaseNews.refreshes.addListener(_load);
    unawaited(_load());
  }

  @override
  void dispose() {
    WeekCaseNews.refreshes.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final api = _api;
    if (api == null) return;
    final news = await WeekCaseNews.load(api);
    _last = (widget.currentDoctorModel.id, news);
    if (mounted) {
      setState(() {
        _news = news;
        _keepPlace = false;
      });
    }
    // Offline says nothing about next time.
    if (news != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_wasShown, !news.isEmpty);
    }
  }

  Future<void> _keepPlaceIfShownBefore() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted || _news != null || _last != null) return;
    if (prefs.getBool(_wasShown) ?? false) setState(() => _keepPlace = true);
  }

  @override
  Widget build(BuildContext context) {
    final news = _news;
    final api = _api;
    if (api != null && news == null && _keepPlace) {
      return Padding(
        padding: widget.padding,
        child: const ProfileSkeleton(
          key: ValueKey('week-banner-loading'),
          heights: [150],
        ),
      );
    }
    if (api == null || news == null || news.isEmpty) {
      return const SizedBox.shrink();
    }
    final links = CasesLinks(
      doctor: widget.currentDoctorModel,
      home: widget.homeDataModel,
    );
    return NewLookTheme(
      child: Padding(
        padding: widget.padding,
        child: Builder(
          builder: (context) {
            final c = context.nl;
            final type = context.nlType;
            final current = news.current;
            return NLGridPanel(
              key: const ValueKey('week-banner'),
              borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.tr('Case of the week'),
                    style: type.label.copyWith(color: c.panelText),
                  ),
                  if (current != null) ...[
                    const SizedBox(height: 4),
                    NLOwnText(
                      current.week.question ?? current.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.small.copyWith(color: c.panelText),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _when(context, current.week),
                      style: type.small.copyWith(color: c.panelMuted),
                    ),
                  ],
                  Wrap(
                    spacing: 20,
                    children: [
                      if (current != null)
                        _link(
                          context,
                          'week-open',
                          current.week.votingOpen &&
                                  current.week.myOptionId == null
                              ? 'Open and vote'
                              : 'Open the case',
                          Icons.how_to_vote_outlined,
                          () => links.openPost(current.postId),
                        ),
                      if (news.waiting != null)
                        _link(
                          context,
                          'week-waiting',
                          'Your case was chosen. Read it and answer',
                          Icons.arrow_forward_rounded,
                          () => unawaited(links.openRequests(api)),
                        ),
                      if (news.hasPast)
                        _link(
                          context,
                          'week-past',
                          'Past cases',
                          Icons.history_rounded,
                          () => links.openPastCases(api),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _link(
    BuildContext context,
    String key,
    String label,
    IconData icon,
    VoidCallback onTap,
  ) => NLLink(
    key: ValueKey(key),
    label: context.tr(label),
    icon: icon,
    color: context.nl.panelAccent,
    weight: FontWeight.w600,
    onTap: onTap,
  );

  String _when(BuildContext context, CaseOfWeek week) {
    if (week.status == WeekStatus.revealed) {
      return context.tr('The answer is out.');
    }
    if (!week.votingOpen) {
      return context.tr('Voting is closed. The answer shows here soon.');
    }
    final reveal = week.revealAt;
    return reveal == null
        ? ''
        : context
              .tr('The answer shows on {date}.')
              .replaceAll('{date}', weekMoment(context, reveal));
  }
}
