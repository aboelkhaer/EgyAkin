import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_api.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_api.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_models.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/widgets/doctor_card_row.dart';

/// The doctors whose name or workplace matches [query], over the posts, each
/// with Follow. Draws nothing when nobody matches.
class PeopleResults extends StatefulWidget {
  const PeopleResults({
    super.key,
    required this.query,
    required this.homeDataModel,
    required this.currentDoctorModel,
    this.api,
    this.profileApi,
  });

  final String query;
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final CommunityApi? api;
  final DoctorProfileApi? profileApi;

  /// Shown before "Show all".
  static const int firstRows = 3;

  @override
  State<PeopleResults> createState() => _PeopleResultsState();
}

class _PeopleResultsState extends State<PeopleResults> {
  List<DoctorCard> _people = const [];
  bool _all = false;
  Timer? _typing;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(PeopleResults oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query.trim() == widget.query.trim()) return;
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 300), _load);
  }

  @override
  void dispose() {
    _typing?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    final query = widget.query.trim();
    var people = const <DoctorCard>[];
    // A hashtag is never a name.
    if (query.length >= 2 && !query.startsWith('#')) {
      final api =
          widget.api ??
          (sl.isRegistered<CommunityApi>() ? sl<CommunityApi>() : null);
      try {
        people = await api?.people(query) ?? const [];
      } catch (_) {
        // The posts are still there; typing again asks again.
      }
    }
    if (!mounted || request != _request) return;
    setState(() {
      _people = people;
      _all = false;
    });
  }

  void _open(int doctorId) => navigatorKey.currentState?.pushNamed(
    AppRoutes.doctorInfoView,
    arguments: AppRoutesArgs.doctorInfoViewRouteArgs(
      doctorId: '$doctorId',
      initialIndex: 0,
      currentDoctorModel: widget.currentDoctorModel,
      isSyndicateCardRequired: '${widget.homeDataModel.isSyndicateCardRequired}',
      accountVerification: widget.homeDataModel.verified ?? false,
      currentDoctorRole: '${widget.homeDataModel.role}',
      currentDoctorPoints: wholeNumber(widget.homeDataModel.scoreValue),
      homeDataModel: widget.homeDataModel,
      isNavigateToTheButtonOfInformationTab: false,
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (_people.isEmpty) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    final hidden = _all ? 0 : _people.length - PeopleResults.firstRows;
    return Padding(
      key: const ValueKey('people-results'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              context.tr('Doctors'),
              style: type.label.copyWith(color: c.muted),
            ),
          ),
          for (final doctor in _all
              ? _people
              : _people.take(PeopleResults.firstRows))
            DoctorCardRow(
              key: ValueKey('person-${doctor.id}'),
              api: widget.profileApi ?? sl<DoctorProfileApi>(),
              doctor: doctor,
              source: 'community_search',
              onOpen: _open,
            ),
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
          Divider(height: 16, color: c.border),
        ],
      ),
    );
  }
}
