import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_patient_api/patient_api_models.dart' as v4;
import '../data/centers_api.dart';
import 'widgets/choice_row.dart';

/// Opens the study / thesis tag sheet (spec 2.15). Returns the study the
/// patient was added to, or null.
Future<v4.Study?> showStudyTagSheet(
  BuildContext context, {
  required CentersApi api,
  required String patientId,
  Set<String> taggedIds = const {},
  ValueChanged<v4.Study>? onEnrol,
}) => showCentersSheet<v4.Study>(
  context,
  builder: (_) => StudyTagSheet(
    api: api,
    patientId: patientId,
    taggedIds: taggedIds,
    onEnrol: onEnrol,
  ),
);

/// Pick an existing study, or make a new one (title, thesis or paper,
/// supervisor), then add the patient to it.
class StudyTagSheet extends StatefulWidget {
  const StudyTagSheet({
    super.key,
    required this.api,
    required this.patientId,
    this.taggedIds = const {},
    this.onEnrol,
  });

  final CentersApi api;
  final String patientId;
  final Set<String> taggedIds;

  /// The sheet closes and hands over a study that asks for consent or a
  /// group: the Enrol sheet asks for them.
  final ValueChanged<v4.Study>? onEnrol;

  static const typeKeys = ['thesis', 'observational'];

  @override
  State<StudyTagSheet> createState() => _StudyTagSheetState();
}

class _StudyTagSheetState extends State<StudyTagSheet> {
  List<v4.Study>? _studies;
  Object? _loadError;
  String? _selectedId;
  bool _creating = false;
  String _name = '';
  int _type = 0;
  String _supervisor = '';
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loadError = null;
      _studies = null;
    });
    try {
      final list = await widget.api.studies();
      if (!mounted) return;
      setState(() {
        _studies = list.where((s) => s.active).toList();
        if (_studies!.isEmpty) _creating = true;
      });
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  /// The study picked, when the Enrol sheet takes it from here.
  v4.Study? get _toEnrol => _creating || widget.onEnrol == null
      ? null
      : _studies?.where((s) => s.id == _selectedId && s.needsEnrolment).firstOrNull;

  bool get _canSave =>
      !_saving &&
      (_creating ? _name.trim().length >= 3 : _selectedId != null);

  Future<void> _save() async {
    if (_saving) return;
    if (_toEnrol case final study?) {
      Navigator.of(context).pop();
      widget.onEnrol!(study);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      var studyId = _selectedId;
      if (_creating) {
        final created = await widget.api.createStudy(
          name: _name.trim(),
          type: StudyTagSheet.typeKeys[_type],
          supervisorName: _supervisor.trim().isEmpty
              ? null
              : _supervisor.trim(),
        );
        studyId = created?.id;
      }
      if (studyId == null) throw StateError('no study');
      final tagged = await widget.api.tagStudy(studyId, widget.patientId);
      unawaited(AppAnalytics.track('study_tagged', {'new_study': _creating}));
      if (!mounted) return;
      Navigator.of(context).pop(
        tagged ??
            _studies?.firstWhere(
              (s) => s.id == studyId,
              orElse: () => v4.Study(id: studyId!, name: _name.trim()),
            ),
      );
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
    final studies = _studies;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Add to a study'),
            style: type.heading2.copyWith(fontSize: 18, color: c.text),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('Tag this patient for your thesis or paper.'),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 12),
          if (_loadError != null) ...[
            NLNotice(
              key: const ValueKey('study-load-failed'),
              kind: NLNoticeKind.danger,
              text: centersErrorText(context, _loadError!),
            ),
            const SizedBox(height: 8),
            NLSecondaryButton(
              key: const ValueKey('study-retry'),
              label: context.tr('Try again'),
              icon: Icons.refresh_rounded,
              onPressed: _load,
            ),
          ] else if (studies == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            )
          else ...[
            for (final s in studies)
              ChoiceRow(
                key: ValueKey('study-${s.id}'),
                title: s.name,
                detail: _detail(context, s),
                check: widget.taggedIds.contains(s.id),
                selected:
                    widget.taggedIds.contains(s.id) ||
                    (!_creating && _selectedId == s.id),
                onTap: widget.taggedIds.contains(s.id)
                    ? null
                    : () => setState(() {
                        _selectedId = s.id;
                        _creating = false;
                      }),
              ),
            // Starting a study is not one of the studies above.
            if (studies.isNotEmpty) Divider(height: 24, color: c.hairline),
            ChoiceRow(
              key: const ValueKey('study-new'),
              title: context.tr('New study'),
              selected: _creating,
              onTap: () => setState(() => _creating = true),
            ),
            if (_creating) ...[
              const SizedBox(height: 8),
              NLTextField(
                key: const ValueKey('study-name'),
                label: context.tr('Study title'),
                required: true,
                hint: context.tr('e.g. AKI outcomes thesis 2026'),
                onChanged: (v) => setState(() => _name = v),
              ),
              const SizedBox(height: 12),
              Text(
                context.tr('Type'),
                style: type.label.copyWith(color: c.text),
              ),
              const SizedBox(height: 6),
              NLSegmented(
                key: const ValueKey('study-type'),
                options: [context.tr('Thesis'), context.tr('Observational')],
                selected: _type,
                onSelect: (i) => setState(() => _type = i),
              ),
              const SizedBox(height: 12),
              NLTextField(
                key: const ValueKey('study-supervisor'),
                label: context.tr('Supervisor'),
                trailing: const _Optional(),
                onChanged: (v) => _supervisor = v,
                textInputAction: TextInputAction.done,
              ),
            ],
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            NLNotice(
              key: const ValueKey('study-error'),
              kind: NLNoticeKind.danger,
              text: _error!,
            ),
          ],
          const SizedBox(height: 16),
          NLPrimaryButton(
            key: const ValueKey('study-save'),
            label: context.tr(_toEnrol == null ? 'Add to study' : 'Continue'),
            icon: _toEnrol == null
                ? Icons.add_rounded
                : Icons.arrow_forward_rounded,
            loading: _saving,
            arrow: false,
            missing: [
              // While the list loads there is nothing to choose from.
              if (studies != null)
                if (!_creating && _selectedId == null)
                  context.tr('Study')
                else if (_creating && _name.trim().isEmpty)
                  context.tr('Study title')
                else if (_creating && _name.trim().length < 3)
                  nlAtLeast(context, context.tr('Study title'), 3),
            ],
            onPressed: _canSave ? _save : null,
          ),
        ],
      ),
    );
  }

  String? _detail(BuildContext context, v4.Study s) {
    final lang = context.currentLocale?.languageCode ?? 'en';
    final parts = [
      if (s.type == 'thesis') context.tr('Thesis'),
      if (s.type == 'observational') context.tr('Observational'),
      ?s.center?.nameFor(lang),
      if (s.patientsCount != null)
        context.trCount('{count} patients', s.patientsCount!),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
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
