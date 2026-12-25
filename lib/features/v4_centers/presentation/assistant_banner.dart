import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_patient_api/patient_api_models.dart' as v4;
import '../data/centers_api.dart';
import 'widgets/choice_row.dart';

/// Info banner for a data assistant on every v4 patient screen (spec 2.17):
/// "You enter data for Dr. …". Shows nothing for anyone else. An assistant
/// with no supervisor yet gets a warning that opens the picker.
class AssistantBanner extends StatefulWidget {
  const AssistantBanner({super.key, required this.api});

  final CentersApi api;

  @override
  State<AssistantBanner> createState() => _AssistantBannerState();
}

class _AssistantBannerState extends State<AssistantBanner> {
  v4.AssistantStatus? _status;

  @override
  void initState() {
    super.initState();
    AssistantSession.of(widget.api).then((status) {
      if (mounted) setState(() => _status ??= status);
    });
  }

  Future<void> _pick() async {
    final picked = await showSupervisorPicker(context, api: widget.api);
    if (picked != null && mounted) setState(() => _status = picked);
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    if (status == null || !status.isAssistant) {
      return const SizedBox.shrink();
    }
    final supervisor = status.supervisor;
    if (supervisor == null) {
      return InkWell(
        key: const ValueKey('assistant-pick-supervisor'),
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        onTap: _pick,
        child: NLNotice(
          kind: NLNoticeKind.warning,
          icon: Icons.person_search_outlined,
          text: context.tr('Pick the doctor you enter data for'),
        ),
      );
    }
    return NLNotice(
      key: const ValueKey('assistant-banner'),
      kind: NLNoticeKind.info,
      icon: Icons.badge_outlined,
      text: context
          // The server's name already carries "Dr.".
          .tr('You enter data for {name}')
          .replaceAll('{name}', supervisor.name),
    );
  }
}

Future<v4.AssistantStatus?> showSupervisorPicker(
  BuildContext context, {
  required CentersApi api,
  Duration debounce = const Duration(milliseconds: 350),
}) => showCentersSheet<v4.AssistantStatus>(
  context,
  builder: (_) => SupervisorPicker(api: api, debounce: debounce),
);

/// Search doctors in the assistant's own center and pick the supervisor.
class SupervisorPicker extends StatefulWidget {
  const SupervisorPicker({
    super.key,
    required this.api,
    this.debounce = const Duration(milliseconds: 350),
  });

  final CentersApi api;
  final Duration debounce;

  @override
  State<SupervisorPicker> createState() => _SupervisorPickerState();
}

class _SupervisorPickerState extends State<SupervisorPicker> {
  Timer? _timer;
  int _seq = 0;
  String _query = '';
  bool _searching = false;
  List<v4.SupervisorDoctor> _results = const [];
  v4.SupervisorDoctor? _selected;
  bool _saving = false;
  String? _error;

  /// Supervisors are looked up in the assistant's own centers, so without
  /// one every search is empty. Only a lead's invite adds an assistant.
  bool _noCenter = false;

  @override
  void initState() {
    super.initState();
    widget.api
        .myCenters()
        .then((mine) {
          if (mounted) {
            setState(
              () => _noCenter = mine.main == null && mine.centers.isEmpty,
            );
          }
        })
        .catchError((Object _) {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onQuery(String q) {
    _query = q.trim();
    _timer?.cancel();
    if (_query.length < 2) {
      setState(() {
        _results = const [];
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    _timer = Timer(widget.debounce, _search);
  }

  Future<void> _search() async {
    final seq = ++_seq;
    try {
      final list = await widget.api.searchSupervisors(_query);
      if (!mounted || seq != _seq) return;
      setState(() {
        _results = list;
        _searching = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted || seq != _seq) return;
      setState(() {
        _searching = false;
        _error = centersErrorText(context, e);
      });
    }
  }

  Future<void> _save() async {
    final doctor = _selected;
    if (_saving || doctor == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final status = await widget.api.setSupervisor(doctor.id);
      final result = status.supervisor == null
          ? v4.AssistantStatus(isAssistant: true, supervisor: doctor)
          : status;
      unawaited(AppAnalytics.track('assistant_supervisor_set', {}));
      if (mounted) Navigator.of(context).pop(result);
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
            context.tr('Your supervisor'),
            style: type.heading2.copyWith(fontSize: 18, color: c.text),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr(
              'Cases you enter belong to this doctor. Names are hidden from you after the file is saved.',
            ),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 12),
          if (_noCenter) ...[
            NLNotice(
              key: const ValueKey('supervisor-no-center'),
              kind: NLNoticeKind.warning,
              icon: Icons.local_hospital_outlined,
              text: context.tr(
                'You are not in a center yet. Ask the lead of your center for an invite link: its doctors show here after you join.',
              ),
            ),
            const SizedBox(height: 12),
          ],
          NLTextField(
            key: const ValueKey('supervisor-search'),
            label: context.tr('Search doctors in your center'),
            hint: context.tr('Type at least 2 letters'),
            onChanged: _onQuery,
            textInputAction: TextInputAction.search,
            suffixIcon: _searching
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 8),
          if (!_searching &&
              !_noCenter &&
              _query.length >= 2 &&
              _results.isEmpty)
            Padding(
              key: const ValueKey('supervisor-none'),
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                context.tr('No doctor found in your center'),
                style: type.small.copyWith(color: c.muted),
              ),
            ),
          for (final d in _results)
            ChoiceRow(
              key: ValueKey('supervisor-${d.id}'),
              title: d.name,
              detail: d.center?.nameFor(lang),
              selected: _selected?.id == d.id,
              onTap: () => setState(() => _selected = d),
            ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            NLNotice(kind: NLNoticeKind.danger, text: _error!),
          ],
          const SizedBox(height: 16),
          NLPrimaryButton(
            key: const ValueKey('supervisor-save'),
            label: context.tr('Save'),
            icon: Icons.check_rounded,
            arrow: false,
            loading: _saving,
            missing: [if (_selected == null) context.tr('Supervisor')],
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
