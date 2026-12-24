import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_patient_api/patient_api_models.dart' as v4;
import '../data/centers_api.dart';
import 'assistant_banner.dart';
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
          _SelectBox(
            key: const ValueKey('profile-center'),
            text: main?.nameFor(lang) ?? context.tr('Pick your center'),
            placeholder: main == null,
            loading: _saving,
            badge: main != null && !main.verified
                ? context.tr('Waiting for review')
                : null,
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
            _SelectBox(
              key: const ValueKey('profile-supervisor'),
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

class _SelectBox extends StatelessWidget {
  const _SelectBox({
    super.key,
    required this.text,
    required this.onTap,
    this.placeholder = false,
    this.loading = false,
    this.badge,
  });

  final String text;
  final VoidCallback? onTap;
  final bool placeholder;
  final bool loading;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: NewLookMetrics.minTap),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            border: Border.all(color: c.hairline),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: type.body.copyWith(
                    color: placeholder ? c.muted : c.text,
                  ),
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 8),
                NLBadge(label: badge!),
              ],
              const SizedBox(width: 8),
              if (loading)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(Icons.expand_more_rounded, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Search centers, or request a new one (unverified until an admin
/// approves it). Pops the chosen [v4.Center].
class CenterPicker extends StatefulWidget {
  const CenterPicker({
    super.key,
    required this.api,
    this.currentId,
    this.debounce = const Duration(milliseconds: 350),
    this.title,
  });

  final CentersApi api;
  final String? currentId;
  final Duration debounce;

  /// Sheet title; "Main center" when null (profile).
  final String? title;

  @override
  State<CenterPicker> createState() => _CenterPickerState();
}

class _CenterPickerState extends State<CenterPicker> {
  Timer? _timer;
  int _seq = 0;
  String _query = '';
  bool _loading = true;
  List<v4.Center> _results = const [];
  bool _requesting = false;
  String _name = '';
  String _governorate = '';
  String _city = '';
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onQuery(String q) {
    _query = q.trim();
    _timer?.cancel();
    setState(() => _loading = true);
    _timer = Timer(widget.debounce, _search);
  }

  Future<void> _search() async {
    final seq = ++_seq;
    try {
      final list = await widget.api.centers(
        search: _query.isEmpty ? null : _query,
      );
      if (!mounted || seq != _seq) return;
      setState(() {
        _results = list;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted || seq != _seq) return;
      setState(() {
        _loading = false;
        _error = centersErrorText(context, e);
      });
    }
  }

  Future<void> _request() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final center = await widget.api.requestCenter(
        name: _name.trim(),
        governorate: _governorate.trim().isEmpty ? null : _governorate.trim(),
        city: _city.trim().isEmpty ? null : _city.trim(),
      );
      if (center == null) throw StateError('no center');
      unawaited(AppAnalytics.track('center_requested', {}));
      if (mounted) Navigator.of(context).pop(center);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = centersErrorText(context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _requesting
                ? context.tr('Request a new center')
                : context.tr(widget.title ?? 'Main center'),
            style: type.heading2.copyWith(fontSize: 18, color: c.text),
          ),
          const SizedBox(height: 12),
          if (!_requesting) ...[
            NLTextField(
              key: const ValueKey('center-search'),
              label: context.tr('Search centers'),
              hint: context.tr('Hospital or unit name'),
              initialValue: _query,
              onChanged: _onQuery,
              textInputAction: TextInputAction.search,
            ),
            const SizedBox(height: 8),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
              )
            else ...[
              if (_results.isEmpty && _error == null)
                Padding(
                  key: const ValueKey('center-none'),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    context.tr('No center found'),
                    style: type.small.copyWith(color: c.muted),
                  ),
                ),
              for (final center in _results)
                ChoiceRow(
                  key: ValueKey('center-pick-${center.id}'),
                  title: center.nameFor(lang),
                  detail: center.city == null && center.governorate == null
                      ? null
                      : [?center.city, ?center.governorate].join(' · '),
                  selected: center.id == widget.currentId,
                  trailing: center.verified
                      ? null
                      : NLBadge(label: context.tr('Waiting for review')),
                  onTap: () => Navigator.of(context).pop(center),
                ),
            ],
            const SizedBox(height: 8),
            NLSecondaryButton(
              key: const ValueKey('center-request'),
              label: context.tr('Request a new center'),
              leading: const Icon(Icons.add_rounded),
              onPressed: () => setState(() {
                _requesting = true;
                _name = _query;
              }),
            ),
          ] else ...[
            NLTextField(
              key: const ValueKey('center-request-name'),
              label: context.tr('Center name'),
              required: true,
              initialValue: _name,
              onChanged: (v) => setState(() => _name = v),
            ),
            const SizedBox(height: 12),
            NLTextField(
              key: const ValueKey('center-request-governorate'),
              label: context.tr('Governorate'),
              trailing: const _Optional(),
              initialValue: _governorate,
              onChanged: (v) => _governorate = v,
            ),
            const SizedBox(height: 12),
            NLTextField(
              key: const ValueKey('center-request-city'),
              label: context.tr('City'),
              trailing: const _Optional(),
              initialValue: _city,
              onChanged: (v) => _city = v,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 8),
            Text(
              context.tr(
                'An admin reviews new centers. You can use it right away.',
              ),
              style: type.small.copyWith(color: c.muted),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            NLNotice(kind: NLNoticeKind.danger, text: _error!),
          ],
          if (_requesting) ...[
            const SizedBox(height: 16),
            NLSecondaryButton(
              key: const ValueKey('center-request-back'),
              label: context.tr('Back to the list'),
              onPressed: _saving
                  ? null
                  : () => setState(() {
                      _requesting = false;
                      _error = null;
                    }),
            ),
            const SizedBox(height: 8),
            NLPrimaryButton(
              key: const ValueKey('center-request-send'),
              label: context.tr('Send request'),
              arrow: false,
              loading: _saving,
              missing: [
                if (_name.trim().isEmpty)
                  context.tr('Center name')
                else if (_name.trim().length < 3)
                  nlAtLeast(context, context.tr('Center name'), 3),
              ],
              onPressed: _request,
            ),
          ],
        ],
      ),
    );
  }
}

class _Optional extends StatelessWidget {
  const _Optional();

  @override
  Widget build(BuildContext context) => Text(
    context.tr('Optional'),
    style: context.nlType.small.copyWith(color: context.nl.muted),
  );
}
