import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart'
    show HomeSurface;
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_api.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_models.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/widgets/doctor_card_row.dart';

/// The doctors who match the search, over the posts, each with Follow. The
/// search brings them with its posts; found later, they open smoothly.
class PeopleResults extends StatefulWidget {
  const PeopleResults({
    super.key,
    required this.people,
    required this.homeDataModel,
    required this.currentDoctorModel,
    this.profileApi,
  });

  final ValueListenable<List<DoctorCard>> people;
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final DoctorProfileApi? profileApi;

  /// Shown before "Show all".
  static const int firstRows = 3;

  @override
  State<PeopleResults> createState() => _PeopleResultsState();
}

class _PeopleResultsState extends State<PeopleResults>
    with AutomaticKeepAliveClientMixin {
  bool _all = false;

  /// Scrolled away and back, a followed doctor still says so.
  @override
  bool get wantKeepAlive => true;

  void _open(int doctorId) => navigatorKey.currentState?.pushNamed(
    AppRoutes.doctorInfoView,
    arguments: AppRoutesArgs.doctorInfoViewRouteArgs(
      doctorId: '$doctorId',
      initialIndex: 0,
      currentDoctorModel: widget.currentDoctorModel,
      isSyndicateCardRequired:
          '${widget.homeDataModel.isSyndicateCardRequired}',
      accountVerification: widget.homeDataModel.verified ?? false,
      currentDoctorRole: '${widget.homeDataModel.role}',
      currentDoctorPoints: wholeNumber(widget.homeDataModel.scoreValue),
      homeDataModel: widget.homeDataModel,
      isNavigateToTheButtonOfInformationTab: false,
    ),
  );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ValueListenableBuilder<List<DoctorCard>>(
      valueListenable: widget.people,
      builder: (context, people, _) => AnimatedSize(
        duration: NewLookMetrics.reduceMotion(context)
            ? Duration.zero
            : NewLookMetrics.page,
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: people.isEmpty
            ? const SizedBox(width: double.infinity)
            : _card(context, people),
      ),
    );
  }

  Widget _card(BuildContext context, List<DoctorCard> people) {
    final c = context.nl;
    final hidden = _all ? 0 : people.length - PeopleResults.firstRows;
    final shown = _all ? people : people.take(PeopleResults.firstRows);
    return Padding(
      key: const ValueKey('people-results'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: HomeSurface(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const NLIconTile(Icons.people_outline_rounded, size: 28),
                const SizedBox(width: 9),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      context.tr('Doctors'),
                      style: context.nlType.label.copyWith(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (final (i, doctor) in shown.indexed) ...[
              if (i > 0) Divider(height: 1, color: c.hairline),
              DoctorCardRow(
                key: ValueKey('person-${doctor.id}'),
                api: widget.profileApi ?? sl<DoctorProfileApi>(),
                doctor: doctor,
                source: 'community_search',
                onOpen: _open,
              ),
            ],
            if (hidden > 0)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const ValueKey('all-people'),
                  onPressed: () => setState(() => _all = true),
                  icon: const Icon(Icons.expand_more_rounded, size: 18),
                  label: Text(
                    context
                        .tr('Show {count} more doctors')
                        .replaceAll('{count}', '$hidden'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
