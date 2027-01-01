import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_attention_list.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_header.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_kpis.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_insights_card.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_patients_table.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_week_card.dart';

int _parseInt(String? raw) => num.tryParse(raw?.trim() ?? '')?.toInt() ?? 0;

/// Page padding of the desktop home.
const EdgeInsets _pagePadding = EdgeInsets.fromLTRB(28, 24, 28, 32);

/// Content wider than this gets the side column; narrower stacks it below.
/// Beside it the patients table still has room for its columns.
const double _twoColumnWidth = 1040;
const double _sideWidth = 300;

/// Patients shown beside the side cards; "See all patients" has the rest.
const int _besideRows = 5;

/// Desktop home (windows ≥ 900px): header, KPI tiles, then "Needs your
/// attention" with the patients table right under it, beside This week,
/// Network insights and Consultations waiting.
class DesktopHomeDashboard extends StatelessWidget {
  const DesktopHomeDashboard({
    super.key,
    required this.homeData,
    required this.doctor,
    required this.drafts,
    required this.hasUnreadNotifications,
    required this.banners,
    required this.adminSection,
    required this.actions,
    this.toolsRow,
    this.ownHome,
  });

  /// v4 Tools entries as a row above the attention list (P2-F6); null on
  /// v3, so nothing changes there.
  final Widget? toolsRow;

  /// A data assistant's Home, in place of the KPIs, the lists and the side
  /// cards of a doctor.
  final Widget? ownHome;

  final HomeModelResponse homeData;
  final DoctorModel doctor;

  /// Drafts to resume (`data.drafts`, else unfinished current patients).
  final List<PatientHomeDataModel> drafts;
  final bool hasUnreadNotifications;

  /// Email verification / syndicate card banners, as on the phone.
  final Widget banners;

  /// Admin-only doctors activation list (empty for other doctors).
  final Widget adminSection;
  final DesktopHomeActions actions;

  @override
  Widget build(BuildContext context) {
    final data = homeData.data;
    final recap = data?.weekRecap;
    // Other doctors' patients (list, tab and totals) are for view-all-patients only.
    final canViewAll =
        PermissionHelper.canPermission(AppPermissions.viewAllPatients);
    final insights = data?.researchInsights ?? homeData.researchInsights;
    final consultations = data?.pendingConsultations ?? const [];

    final main = <Widget>[
      adminSection,
      if (toolsRow != null) ...[toolsRow!, const SizedBox(height: AppSpace.xl)],
      DesktopAttentionList(
        drafts: drafts,
        outcomes: data?.pendingOutcomes ?? const [],
        consultations: consultations,
        actions: actions,
        followUpDue: data?.followUpDue ?? const [],
        criticalCases: homeData.criticalCases ?? const [],
        draftCount: _parseInt(homeData.draftCount),
        outcomeCount: _parseInt(homeData.pendingOutcomeCount),
        followUpCount:
            homeData.followUpDueCount ?? data?.followUpDueCount ?? 0,
        consultationCount: homeData.pendingConsultationCount ?? 0,
      ),
    ];

    // Under the attention list, so a short list leaves no empty space beside
    // the side cards.
    DesktopPatientsTable patients({int? rows}) => DesktopPatientsTable(
      maxRows: rows ?? 8,
      myPatients: data?.currentPatients ?? const [],
      allPatients: data?.allPatients ?? const [],
      myCount: _parseInt(homeData.doctorPatientCount),
      allCount: _parseInt(homeData.allPatientCount),
      showAllTab: canViewAll,
      actions: actions,
    );

    final week = recap == null ? null : DesktopWeekCard(summary: recap);
    final rest = <Widget>[
      if (insights != null) DesktopInsightsCard(insights: insights),
      if (consultations.isNotEmpty)
        DesktopConsultationsCard(
          consultations: consultations,
          actions: actions,
        ),
    ];
    List<Widget> spaced(List<Widget> cards) => [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpace.xl),
            cards[i],
          ],
        ];
    final sideColumn = spaced([if (week != null) week, ...rest]);

    return Padding(
      padding: _pagePadding,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ContentWidth.dashboard),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final twoColumn = constraints.maxWidth >= _twoColumnWidth;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DesktopHomeHeader(
                    doctor: doctor,
                    cardApproved: isVerifiedUser(
                      homeData.isSyndicateCardRequired,
                    ),
                    hasUnreadNotifications: hasUnreadNotifications,
                    onSearch: actions.onSearch,
                    onNotifications: actions.onNotifications,
                  ),
                  const SizedBox(height: AppSpace.xl),
                  banners,
                  if (ownHome != null) ...[
                    if (toolsRow != null) ...[
                      toolsRow!,
                      const SizedBox(height: AppSpace.xl),
                    ],
                    ownHome!,
                  ] else ...[
                  DesktopHomeKpis(
                    myPatients: _parseInt(homeData.doctorPatientCount),
                    myPatientsAdded: recap?.patientsAdded ?? 0,
                    allPatients: _parseInt(homeData.allPatientCount),
                    allPatientsAdded: recap?.allPatientsAdded ?? 0,
                    showAllPatients: canViewAll,
                    pendingOutcomes: _parseInt(homeData.pendingOutcomeCount),
                    score: _parseInt(homeData.scoreValue),
                    pointsEarned: recap?.pointsEarned ?? 0,
                    onPendingOutcomes: actions.onViewAllOutcomes,
                    onPatients: actions.onSeeAllPatients,
                    onScore: actions.onScore,
                  ),
                  const SizedBox(height: AppSpace.xl),
                  if (twoColumn)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ...main,
                              const SizedBox(height: AppSpace.xl),
                              // Ends about where the side cards do.
                              patients(
                                rows: sideColumn.isEmpty ? null : _besideRows,
                              ),
                            ],
                          ),
                        ),
                        if (sideColumn.isNotEmpty) ...[
                          const SizedBox(width: AppSpace.xl),
                          SizedBox(
                            width: _sideWidth,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: sideColumn,
                            ),
                          ),
                        ],
                      ],
                    )
                  else ...[
                    // One column: This week stays in view under the KPIs;
                    // the other side cards follow the patients table.
                    if (week != null) ...[
                      week,
                      const SizedBox(height: AppSpace.xl),
                    ],
                    ...main,
                    const SizedBox(height: AppSpace.xl),
                    patients(),
                    if (rest.isNotEmpty) ...[
                      const SizedBox(height: AppSpace.xl),
                      ...spaced(rest),
                    ],
                  ],
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Grey placeholders in the dashboard layout while home loads.
class DesktopHomeLoading extends StatelessWidget {
  const DesktopHomeLoading({super.key});

  @override
  Widget build(BuildContext context) {
    Widget block(double height, {double? width}) =>
        SizedBox(width: width, child: NLSkeletonBlock(height));

    return Padding(
      padding: _pagePadding,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ContentWidth.dashboard),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final twoColumn = constraints.maxWidth >= _twoColumnWidth;
              return Semantics(
                label: context.tr('Loading'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        block(52, width: 280),
                        const Spacer(),
                        block(AppSize.control, width: 300),
                      ],
                    ),
                    const SizedBox(height: AppSpace.xl),
                    Row(
                      children: [
                        for (var i = 0; i < 4; i++) ...[
                          if (i > 0) const SizedBox(width: AppSpace.lg),
                          Expanded(child: block(96)),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpace.xl),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              block(280),
                              const SizedBox(height: AppSpace.xl),
                              block(360),
                            ],
                          ),
                        ),
                        if (twoColumn) ...[
                          const SizedBox(width: AppSpace.xl),
                          SizedBox(
                            width: _sideWidth,
                            child: Column(
                              children: [
                                block(150),
                                const SizedBox(height: AppSpace.xl),
                                block(240),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
