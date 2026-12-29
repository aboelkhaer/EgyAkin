import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_account/presentation/doctor_tool_parts.dart';

import '../../../exports.dart';
import '../../v4_patient_api/patient_api_models.dart' as v4;
import '../data/centers_api.dart';
import 'assistant_banner.dart';
import 'center_picker.dart';
import 'widgets/center_tiles.dart';
import 'widgets/choice_row.dart';

/// Main center on the profile (spec 2.16), plus the supervisor for a data
/// assistant (2.17). Saved through its own calls, never through the old
/// profile save. A failed load shows "Try again" in the card's place; the
/// rest of the profile works without it.
class ProfileCenterCard extends StatefulWidget {
  const ProfileCenterCard({
    super.key,
    required this.api,
    this.debounce = const Duration(milliseconds: 350),
  });

  final CentersApi api;
  final Duration debounce;

  @override
  State<ProfileCenterCard> createState() => _ProfileCenterCardState();
}

class _ProfileCenterCardState extends State<ProfileCenterCard> {
  v4.MyCenters? _mine;
  v4.AssistantStatus _assistant = v4.AssistantStatus.none;
  bool _failed = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final assistant = AssistantSession.of(widget.api);
    try {
      final mine = await widget.api.myCenters();
      final a = await assistant;
      if (!mounted) return;
      setState(() {
        _mine = mine;
        _assistant = a;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _pickCenter() async {
    final picked = await showCentersSheet<v4.Center>(
      context,
      builder: (_) => CenterPicker(
        api: widget.api,
        currentId: _mine?.main?.id,
        debounce: widget.debounce,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final mine = await widget.api.setMainCenter(picked.id);
      unawaited(
        AppAnalytics.track('main_center_set', {'verified': picked.verified}),
      );
      if (!mounted) return;
      setState(() {
        _mine = mine.main == null
            ? v4.MyCenters(main: picked, centers: mine.centers)
            : mine;
        _saving = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = centersErrorText(context, e);
      });
    }
  }

  Future<void> _pickSupervisor() async {
    final status = await showSupervisorPicker(
      context,
      api: widget.api,
      debounce: widget.debounce,
    );
    if (status != null && mounted) setState(() => _assistant = status);
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return DoctorToolCard(
        key: const ValueKey('profile-center-failed'),
        icon: Icons.local_hospital_outlined,
        title: context.tr('Main center'),
        children: [
          NLSecondaryButton(
            key: const ValueKey('profile-center-retry'),
            label: context.tr("Couldn't load. Try again."),
            leading: const Icon(Icons.refresh_rounded),
            onPressed: () {
              setState(() => _failed = false);
              _load();
            },
          ),
        ],
      );
    }
    if (_mine == null) return const DoctorToolSkeleton(DoctorToolShape.banner);
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final main = _mine!.main;
    final place = main == null ? null : centerPlace(main);
    final onHero = c.onPrimary;
    final soft = onHero.withValues(alpha: 0.78);
    final radius = BorderRadius.circular(20);
    return Column(
      key: const ValueKey('profile-center-card'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: c.primaryGradient,
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: c.primary.withValues(alpha: 0.22),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: Semantics(
              button: true,
              enabled: !_saving,
              child: InkWell(
                key: const ValueKey('profile-center'),
                onTap: _saving ? null : _pickCenter,
                child: Stack(
                  children: [
                    PositionedDirectional(
                      end: -28,
                      bottom: -36,
                      child: ExcludeSemantics(
                        child: Icon(
                          Icons.local_hospital_rounded,
                          size: 150,
                          color: onHero.withValues(alpha: 0.06),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: onHero.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color: onHero.withValues(alpha: 0.18),
                                  ),
                                ),
                                child: Icon(
                                  Icons.local_hospital_outlined,
                                  size: 22,
                                  color: onHero,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  context.tr('Main center'),
                                  style: type.small.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: soft,
                                  ),
                                ),
                              ),
                              if (_saving)
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: onHero,
                                  ),
                                )
                              else if (main != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: onHero.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(
                                      NewLookMetrics.pillRadius,
                                    ),
                                  ),
                                  child: Text(
                                    context.tr('Change'),
                                    style: type.small.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: onHero,
                                    ),
                                  ),
                                )
                              else
                                Icon(Icons.expand_more_rounded, color: onHero),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            main?.nameFor(lang) ??
                                context.tr('Pick your center'),
                            style: type.heading2.copyWith(
                              fontSize: 19,
                              color: onHero,
                            ),
                          ),
                          if (place != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 15,
                                  color: soft,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    place,
                                    style: type.small.copyWith(
                                      fontSize: 13,
                                      color: soft,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (main != null && !main.verified) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 15,
                                  color: soft,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    context.tr('Waiting for review'),
                                    style: type.small.copyWith(
                                      fontSize: 13,
                                      color: soft,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          NLNotice(kind: NLNoticeKind.danger, text: _error!),
        ],
        if (_assistant.isAssistant) ...[
          const SizedBox(height: 14),
          DoctorToolCard(
            icon: Icons.supervisor_account_outlined,
            title: context.tr('Your supervisor'),
            children: [
              PickBox(
                key: const ValueKey('profile-supervisor'),
                icon: Icons.person_outline_rounded,
                text: _assistant.supervisor == null
                    ? context.tr('Pick the doctor you enter data for')
                    // The server's name already carries "Dr.".
                    : _assistant.supervisor!.name,
                placeholder: _assistant.supervisor == null,
                onTap: _pickSupervisor,
              ),
            ],
          ),
        ],
      ],
    );
  }
}
