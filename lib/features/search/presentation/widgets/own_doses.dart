import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/shared/widgets/leave_guard.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../../v4_centers/presentation/widgets/choice_row.dart';
import '../../../v4_patient_api/patient_api_exception.dart';
import '../../../v4_patient_api/patient_api_switch.dart';
import '../../data/datasources/own_doses_api.dart';

/// Whether this account may write a dose of its own.
bool mayWriteOwnDoses() =>
    PatientApiSwitch.useV4 &&
    sl.isRegistered<OwnDosesApi>() &&
    !signedInIsCommunityOnly() &&
    !signedInIsLimited();

/// Whether what this account writes goes to every doctor at once.
bool _writesSharedList() =>
    sl.isRegistered<HomeCubit>() &&
    const {
      'admin',
      'super-admin',
      'medical_reviewer',
    }.contains(resolveHomeCubit().currentDoctorRole.trim().toLowerCase());

/// Where a doctor's own dose stands, in words; null on a shared one.
String? ownDoseStatus(
  BuildContext context,
  SearchDataForDosesModelResponse dose,
) => !dose.mine
    ? null
    : context.tr(switch (dose.status) {
        'suggested' => 'Yours, waiting for medical review',
        'added' => 'Yours, now in the shared list',
        'sent_back' => 'Yours, sent back by the medical reviewer',
        _ => 'Yours, only you see it',
      });

void _say(BuildContext context, String words) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(words)));

/// "Add my own dose" at the end of the doses, or where none was found.
class AddOwnDoseButton extends StatelessWidget {
  const AddOwnDoseButton({
    super.key,
    required this.text,
    required this.onChanged,
  });

  /// What was searched for: the first words of the medicine's name.
  final String text;

  /// A dose was written: search again.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    if (!mayWriteOwnDoses()) return const SizedBox.shrink();
    return AppButton.secondary(
      key: const ValueKey('own-dose-add'),
      icon: Icons.add_rounded,
      label: context.tr('Add a dose'),
      onPressed: () async {
        final kept = await _openDoseSheet(context, text: text);
        if (kept == null) return;
        onChanged();
        if (context.mounted) {
          _say(
            context,
            context.tr(
              kept.mine ? 'Saved with your doses' : 'Added for every doctor',
            ),
          );
        }
      },
    );
  }
}

Future<SearchDataForDosesModelResponse?> _openDoseSheet(
  BuildContext context, {
  SearchDataForDosesModelResponse? dose,
  String text = '',
}) => showCentersSheet<SearchDataForDosesModelResponse>(
  context,
  builder: (_) => NewLookTheme(
    child: OwnDoseSheet(api: sl<OwnDosesApi>(), dose: dose, text: text),
  ),
);

/// Edit, suggest and delete on the doctor's own dose. [onDone] closes the
/// dose and searches again.
class OwnDoseActions extends StatefulWidget {
  const OwnDoseActions({super.key, required this.dose, required this.onDone});

  final SearchDataForDosesModelResponse dose;
  final VoidCallback onDone;

  @override
  State<OwnDoseActions> createState() => _OwnDoseActionsState();
}

class _OwnDoseActionsState extends State<OwnDoseActions> {
  bool _busy = false;
  String? _error;

  Future<void> _edit() async {
    final kept = await _openDoseSheet(context, dose: widget.dose);
    if (kept == null || !mounted) return;
    _say(context, context.tr('Saved with your doses'));
    widget.onDone();
  }

  Future<void> _run(Future<void> Function() send, String done) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await send();
      if (!mounted) return;
      _say(context, context.tr(done));
      widget.onDone();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = centersErrorText(context, e);
      });
    }
  }

  Future<void> _delete() async {
    final sure = await askToDelete(
      context,
      title: context.tr('Delete this dose?'),
      message: context.tr(
        widget.dose.status == 'added'
            ? 'It leaves your doses. The one in the shared list stays.'
            : 'It leaves your doses for good.',
      ),
    );
    if (!sure || !mounted) return;
    await _run(() => sl<OwnDosesApi>().delete(widget.dose.id!), 'Dose deleted');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final dose = widget.dose;
    final canSuggest = dose.status != 'suggested' && dose.status != 'added';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          ownDoseStatus(context, dose)!,
          key: const ValueKey('own-dose-status'),
          style: AppText.secondary.copyWith(
            color: dose.status == 'sent_back' ? t.warningText : t.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (dose.reviewNote case final note? when note.trim().isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            '${context.tr("The reviewer's note")}: $note',
            key: const ValueKey('own-dose-note'),
            style: AppText.secondary.copyWith(color: t.ink),
          ),
        ],
        if (_error case final error?) ...[
          const SizedBox(height: 4),
          Text(error, style: AppText.secondary.copyWith(color: t.danger)),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            AppButton.secondary(
              key: const ValueKey('own-dose-edit'),
              icon: Icons.edit_outlined,
              label: context.tr(AppStrings.edit),
              onPressed: _busy ? null : _edit,
            ),
            if (canSuggest)
              AppButton.secondary(
                key: const ValueKey('own-dose-suggest'),
                icon: Icons.send_rounded,
                label: context.tr('Suggest for every doctor'),
                onPressed: _busy
                    ? null
                    : () => _run(
                        () => sl<OwnDosesApi>().suggest(dose.id!),
                        'Sent for medical review',
                      ),
              ),
            AppButton.secondary(
              key: const ValueKey('own-dose-delete'),
              icon: Icons.delete_outline_rounded,
              label: context.tr(AppStrings.delete),
              onPressed: _busy ? null : _delete,
            ),
          ],
        ),
      ],
    );
  }
}

/// Writes or changes a dose of the doctor's own.
class OwnDoseSheet extends StatefulWidget {
  const OwnDoseSheet({super.key, required this.api, this.dose, this.text = ''});

  final OwnDosesApi api;

  /// The dose to change; null writes a new one.
  final SearchDataForDosesModelResponse? dose;

  /// The name a new one starts with.
  final String text;

  @override
  State<OwnDoseSheet> createState() => _OwnDoseSheetState();
}

class _OwnDoseSheetState extends State<OwnDoseSheet> {
  /// The longest text the server takes.
  static const _short = 255;
  static const _long = 1000;

  late final _title = TextEditingController(
    text: widget.dose?.title ?? widget.text.trim(),
  );
  late final _dose = TextEditingController(text: widget.dose?.dose);
  late final _notes = TextEditingController(text: widget.dose?.description);
  late final _all = Listenable.merge([_title, _dose, _notes]);
  late final _atStart = _words;
  bool _sending = false;
  String? _error;

  DoseWords get _words => (
    title: _title.text.trim(),
    dose: _dose.text.trim(),
    description: _notes.text.trim(),
  );

  @override
  void initState() {
    super.initState();
    _atStart;
  }

  @override
  void dispose() {
    _title.dispose();
    _dose.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final id = widget.dose?.id;
      final kept = id == null
          ? await widget.api.add(_words)
          : await widget.api.update(id, _words);
      if (mounted) Navigator.of(context).pop(kept);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        // 422: what the server refused.
        _error =
            (e is PatientApiException
                ? e.errors.values.firstOrNull?.firstOrNull
                : null) ??
            centersErrorText(context, e);
      });
    }
  }

  Widget _field(
    String key,
    String label,
    TextEditingController controller, {
    int max = _short,
    bool required = false,
    String? hint,
  }) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: NLTextField(
      key: ValueKey(key),
      label: context.tr(label),
      required: required,
      hint: hint == null ? null : context.tr(hint),
      controller: controller,
      inputFormatters: [LengthLimitingTextInputFormatter(max)],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final sheet = SingleChildScrollView(
      key: const ValueKey('own-dose-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr(widget.dose == null ? 'Add a dose' : 'Edit the dose'),
            style: type.heading2.copyWith(fontSize: 18, color: c.text),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr(
              widget.dose == null && _writesSharedList()
                  ? 'Every doctor will see it.'
                  : 'Only you see it. You can suggest it for every doctor later.',
            ),
            style: type.small.copyWith(color: c.muted),
          ),
          _field('own-dose-title', 'Medicine', _title, required: true),
          _field(
            'own-dose-dose',
            'Dose',
            _dose,
            required: true,
            hint: 'Such as 500 mg every 12 hours',
          ),
          _field('own-dose-notes', 'Notes', _notes, max: _long),
          if (_error case final error?) ...[
            const SizedBox(height: 10),
            NLNotice(
              text: error,
              kind: NLNoticeKind.danger,
              icon: Icons.warning_amber_rounded,
            ),
          ],
          const SizedBox(height: 16),
          ListenableBuilder(
            listenable: _all,
            builder: (context, _) => NLPrimaryButton(
              key: const ValueKey('own-dose-save'),
              icon: Icons.check_rounded,
              arrow: false,
              label: context.tr(AppStrings.save),
              loading: _sending,
              missing: [
                if (_words.title.isEmpty) context.tr('Medicine'),
                if (_words.dose.isEmpty) context.tr('Dose'),
              ],
              onPressed: _save,
            ),
          ),
        ],
      ),
    );
    return ListenableBuilder(
      listenable: _all,
      builder: (context, child) => LeaveGuard(
        unsaved: _words != _atStart && !_sending,
        message: context.tr('What you wrote will be lost.'),
        child: child!,
      ),
      child: sheet,
    );
  }
}
