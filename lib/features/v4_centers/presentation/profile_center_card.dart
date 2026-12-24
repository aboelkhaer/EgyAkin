import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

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
      return NLCard(
        key: const ValueKey('profile-center-failed'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('Main center'),
              style: context.nlType.label.copyWith(color: context.nl.text),
            ),
            const SizedBox(height: 8),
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
        ),
      );
    }
    if (_mine == null) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final main = _mine!.main;
    return NLCard(
      key: const ValueKey('profile-center-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Main center'),
            style: type.label.copyWith(color: c.text),
          ),
          const SizedBox(height: 8),
          PickBox.center(
            key: const ValueKey('profile-center'),
            center: main,
            language: lang,
            empty: context.tr('Pick your center'),
            loading: _saving,
            onTap: _saving ? null : _pickCenter,
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            NLNotice(kind: NLNoticeKind.danger, text: _error!),
          ],
          if (_assistant.isAssistant) ...[
            const SizedBox(height: 16),
            Text(
              context.tr('Your supervisor'),
              style: type.label.copyWith(color: c.text),
            ),
            const SizedBox(height: 8),
            PickBox(
              key: const ValueKey('profile-supervisor'),
              icon: Icons.person_outline_rounded,
              text: _assistant.supervisor == null
                  ? context.tr('Pick the doctor you enter data for')
                  : context
                        .tr('Dr. {name}')
                        .replaceAll('{name}', _assistant.supervisor!.name),
              placeholder: _assistant.supervisor == null,
              onTap: _pickSupervisor,
            ),
          ],
        ],
      ),
    );
  }
}
