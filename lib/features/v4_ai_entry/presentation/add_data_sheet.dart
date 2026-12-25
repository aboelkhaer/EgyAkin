import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../app/shared/functions/clean_old_temp_files.dart';
import '../../../exports.dart';
import '../../v4_ai/data/ai_api.dart' show AiRefusal;
import '../../v4_ai/presentation/ai_credits_widgets.dart' show AiRefusalCard;
import '../../v4_centers/presentation/widgets/choice_row.dart'
    show showCentersSheet;
import '../../v4_files/domain/report_file_check.dart';
import '../../v4_files/presentation/file_error_text.dart';
import '../../v4_files/presentation/file_thumb.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/ai_activity.dart';
import '../data/ai_draft_api.dart';
import '../data/ai_inputs.dart';
import '../data/pending_ai_draft.dart';
import '../domain/ai_draft.dart';
import 'ai_draft_review_cubit.dart';
import 'ai_price_line.dart';
import 'nothing_found.dart';
import 'recording_panel.dart';

enum AddDataOption { paste, record, photos, files }

/// An episode the draft can go to.
typedef AiEpisodeChoice = ({String id, String name});

const int kAiMaxFiles = 10;

/// The longest note the server takes, in letters.
const int kAiMaxNote = 30000;

/// Opens the Add data sheet (spec 4.1). Returns the new draft once the AI
/// answered, or null when the doctor left or it failed.
Future<AiDraft?> showAddDataSheet(
  BuildContext context, {
  required AiDraftApi api,
  required String patientId,
  List<AiEpisodeChoice> episodes = const [],
  String? episodeId,
  AddDataOption? option,
  List<String> sectionIds = const [],
  PendingAiDraftStore? store,
  AiActivity? activity,
  AiRecorder Function()? recorder,
  AiFilePicker? picker,
  AiTrack track = _noTrack,
  ValueChanged<String?>? onGuided,
  VoidCallback? onKept,
}) => showCentersSheet<AiDraft>(
  context,
  titleBesideClose: true,
  builder: (_) => AddDataSheet(
    api: api,
    patientId: patientId,
    episodes: episodes,
    episodeId: episodeId,
    option: option,
    sectionIds: sectionIds,
    store: store ?? const PrefsPendingAiDraftStore(),
    activity: activity,
    recorder: recorder ?? PluginAiRecorder.new,
    picker: picker ?? const PluginAiFilePicker(),
    track: track,
    onGuided: onGuided,
    onKept: onKept,
  ),
);

void _noTrack(String event, Map<String, Object> props) {}

enum _Step { menu, paste, record, files, sending, failed, nothing }

class AddDataSheet extends StatefulWidget {
  const AddDataSheet({
    super.key,
    required this.api,
    required this.patientId,
    required this.store,
    required this.recorder,
    required this.picker,
    this.episodes = const [],
    this.episodeId,
    this.option,
    this.sectionIds = const [],
    this.activity,
    this.track = _noTrack,
    this.onGuided,
    this.onKept,
    this.deleteCopies = deleteTempCopies,
  });

  final AiDraftApi api;
  final String patientId;
  final List<AiEpisodeChoice> episodes;
  final String? episodeId;

  /// Opens straight on this option (quick buttons, section header).
  final AddDataOption? option;

  /// Only these sections (a section's own Record / Photo / File).
  final List<String> sectionIds;
  final PendingAiDraftStore store;

  /// Told what is being read, so the file can say it after this closes.
  final AiActivity? activity;
  final AiRecorder Function() recorder;
  final AiFilePicker picker;
  final AiTrack track;

  /// Guided discharge (4.3) for the episode chosen here; null hides the link.
  final ValueChanged<String?>? onGuided;

  /// Nothing was found and only the photos and files were kept.
  final VoidCallback? onKept;
  final Future<void> Function(Iterable<File> files) deleteCopies;

  @override
  State<AddDataSheet> createState() => _AddDataSheetState();
}

class _AddDataSheetState extends State<AddDataSheet> {
  _Step _step = _Step.menu;
  late String? _episodeId =
      widget.episodeId ??
      (widget.episodes.isEmpty ? null : widget.episodes.first.id);
  bool _saveFiles = true;
  final _text = TextEditingController();
  final List<File> _files = [];
  final Map<String, int> _sizes = {};

  /// Chosen files that are not going, each with the reason.
  final List<({String name, String reason})> _leftOut = [];
  double? _progress;
  Object? _error;
  AiDraftInput? _last;

  /// The answer that found nothing, until the doctor decides.
  AiDraft? _nothing;
  bool _keeping = false;

  /// Recordings and picked copies of this sheet, for the clean-up.
  final Set<File> _copies = {};
  bool _busy = false;

  /// What the next reading takes; null until the server said it.
  AiNextPrice? _next;

  /// Runs for a moment after sending: the second press of a double press
  /// falls on the close button or beside the window, and must not close it.
  Timer? _justSent;

  Future<void> _readPrice() async {
    final episode = _episodeId;
    try {
      final queue = await widget.api.waiting(
        widget.patientId,
        episodeId: episode,
      );
      if (mounted && episode == _episodeId) {
        setState(() => _next = queue.next);
      }
    } catch (_) {
      // Sending still works; the price is then not shown.
    }
  }

  /// Not before a retry could still need them, nor while they are being sent.
  void _dropCopies() {
    if (_busy) return;
    unawaited(widget.deleteCopies({..._copies}));
    _copies.clear();
  }

  @override
  void initState() {
    super.initState();
    unawaited(_readPrice());
    final o = widget.option;
    if (o != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _choose(o);
      });
    }
  }

  @override
  void dispose() {
    _justSent?.cancel();
    _dropNothing();
    _dropCopies();
    _text.dispose();
    super.dispose();
  }

  Future<void> _choose(AddDataOption o) async {
    switch (o) {
      case AddDataOption.paste:
        setState(() => _step = _Step.paste);
      case AddDataOption.record:
        setState(() => _step = _Step.record);
      case AddDataOption.photos:
        await _addFiles(() => widget.picker.photos());
      case AddDataOption.files:
        await _addFiles(widget.picker.files);
    }
  }

  Future<void> _addFiles(Future<List<File>> Function() pick) async {
    List<File> picked;
    try {
      picked = await pick();
    } catch (_) {
      picked = const [];
    }
    _copies.addAll(picked);
    final checked = [
      for (final f in picked)
        (
          file: f,
          problem: await checkReportFile(f),
          size: await reportFileSize(f),
        ),
    ];
    if (!mounted) return _dropCopies();
    setState(() {
      if (picked.isNotEmpty) _leftOut.clear();
      for (final (:file, :problem, :size) in checked) {
        final reason =
            problem?.message ??
            (_files.length >= kAiMaxFiles ? 'Up to 10 files at a time.' : null);
        if (reason != null) {
          _leftOut.add((name: LocalFiles.name(file), reason: reason));
          continue;
        }
        _files.add(file);
        if (size != null) _sizes[file.path] = size;
      }
      if (_files.isNotEmpty || _leftOut.isNotEmpty) _step = _Step.files;
    });
  }

  /// A draft with nothing in it is not left behind on the server.
  void _dropNothing() {
    final draft = _nothing;
    _nothing = null;
    if (draft == null) return;
    unawaited(
      widget.api.discard(widget.patientId, draft.id).catchError((_) {}),
    );
  }

  Future<void> _keepFiles() async {
    final draft = _nothing;
    if (draft == null) return;
    setState(() {
      _keeping = true;
      _error = null;
    });
    // The draft is closed by this, whether or not the sheet stays open.
    _nothing = null;
    try {
      await widget.api.apply(
        widget.patientId,
        draft.id,
        AiDraftDecision(files: draft.keptFiles),
      );
      if (!mounted) return;
      widget.onKept?.call();
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _nothing = draft;
        _keeping = false;
        _error = e;
      });
    }
  }

  Future<void> _send(AiDraftInput input) async {
    if (_busy) return;
    _busy = true;
    _justSent?.cancel();
    _justSent = Timer(const Duration(seconds: 1), () {
      if (mounted) setState(() {});
    });
    _last = input;
    _dropNothing();
    _copies.addAll([?input.audio, ...input.files]);
    final activity = widget.activity?..started();
    Object? unseen;
    setState(() {
      _step = _Step.sending;
      _progress = 0;
      _error = null;
    });
    widget.track('ai_draft_started', {
      'input_type': input.inputType,
      'files': input.files.length,
    });
    // The request carries on if the sheet closes: the draft id is kept so
    // the file can offer it again.
    final store = widget.store;
    final patientId = widget.patientId;
    try {
      final draft = await widget.api.create(
        patientId,
        input,
        onSendProgress: (sent, total) {
          if (mounted && total > 0) setState(() => _progress = sent / total);
        },
      );
      if (mounted && draft.foundNothing) {
        setState(() {
          _nothing = draft;
          _keeping = false;
          _step = _Step.nothing;
        });
        return;
      }
      await store.write(patientId, draft.id);
      if (mounted) Navigator.of(context).pop(draft);
    } catch (e) {
      if (!mounted) {
        unseen = e;
        return;
      }
      setState(() {
        _step = _Step.failed;
        _error = e;
      });
    } finally {
      _busy = false;
      activity?.finished(unseenFailure: unseen);
      if (!mounted) _dropCopies();
    }
  }

  AiDraftInput _input({String? text, File? audio, List<File>? files}) =>
      AiDraftInput(
        text: text,
        audio: audio,
        files: files ?? const [],
        episodeId: _episodeId,
        sectionIds: widget.sectionIds,
        language: context.currentLocale?.languageCode,
        saveFiles: _saveFiles,
      );

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final body = switch (_step) {
      _Step.menu => _menu(context),
      _Step.paste => _paste(context),
      _Step.record => RecordingPanel(
        key: const ValueKey('add-data-record'),
        recorder: widget.recorder,
        onDone: (file) => _send(_input(audio: file)),
        onPasteInstead: () => setState(() => _step = _Step.paste),
        price: AiPriceLine(next: _next),
      ),
      _Step.files => _filesStep(context),
      _Step.sending => _sending(context),
      _Step.nothing => NothingFound(
        draft: _nothing ?? const AiDraft(id: ''),
        canKeepFiles: _keeping || (_nothing?.keptFiles.isNotEmpty ?? false),
        keeping: _keeping,
        error: _error == null ? null : fileErrorText(context, _error!),
        onKeepFiles: _keepFiles,
        onSendAgain: () => _send(_last!),
        onChange: _change,
        changeLabel: switch (_origin) {
          _Step.record => 'Record again',
          _Step.files => 'Change the files',
          _ => 'Change the note',
        },
        changeIcon: switch (_origin) {
          _Step.record => Icons.mic_none_rounded,
          _Step.files => Icons.attach_file_rounded,
          _ => Icons.edit_outlined,
        },
      ),
      _Step.failed => Column(
        key: const ValueKey('add-data-failed'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final AiRefusal refusal)
            AiRefusalCard(refusal: refusal)
          else
            NLNotice(
              kind: NLNoticeKind.warning,
              text: fileErrorText(context, _error ?? ''),
            ),
          const SizedBox(height: 4),
          Text(
            context.tr('Nothing was changed.'),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 16),
          if (_canRetry)
            NLPrimaryButton(
              key: const ValueKey('add-data-retry'),
              icon: Icons.refresh_rounded,
              label: context.tr('Try again'),
              onPressed: _last == null ? null : () => _send(_last!),
            )
          else
            NLSecondaryButton(
              key: const ValueKey('add-data-change'),
              icon: Icons.arrow_back_rounded,
              label: context.tr('Go back'),
              onPressed: _change,
            ),
        ],
      ),
    };
    // The window's close button is beside the heading, so the heading stays
    // there; a phone keeps the room for the keyboard and scrolls it all.
    final pinned = context.isDesktopLayout;
    final heading = Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: _Heading(back: _back, oneSection: widget.sectionIds.isNotEmpty),
    );
    return PopScope<Object?>(
      canPop: !(_justSent?.isActive ?? false),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (pinned) heading,
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  key: const ValueKey('add-data-sheet'),
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [if (!pinned) heading, body],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menu(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final camera = !kIsWeb && (Platform.isAndroid || Platform.isIOS);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.episodes.length > 1) ...[
          Text(
            context.tr('Admission'),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 4),
          DropdownButtonFormField<String>(
            key: const ValueKey('add-data-episode'),
            initialValue: _episodeId,
            dropdownColor: c.surface,
            items: [
              for (final e in widget.episodes)
                DropdownMenuItem(
                  value: e.id,
                  child: Text(e.name, style: type.body.copyWith(color: c.text)),
                ),
            ],
            onChanged: (v) {
              setState(() => _episodeId = v);
              unawaited(_readPrice());
            },
          ),
          const SizedBox(height: 12),
        ],
        _OptionGrid(
          children: [
            _OptionCard(
              key: const ValueKey('add-data-record-option'),
              icon: Icons.mic_none_rounded,
              title: context.tr('Record'),
              hint: context.tr('Say the case in your own words'),
              onTap: () => _choose(AddDataOption.record),
            ),
            _OptionCard(
              key: const ValueKey('add-data-photos'),
              icon: Icons.add_photo_alternate_outlined,
              title: context.tr('Photos'),
              hint: context.tr('Lab reports, sonography, prescriptions'),
              onTap: () => _addFiles(() => widget.picker.photos()),
              trailing: camera
                  ? IconButton.outlined(
                      key: const ValueKey('add-data-camera'),
                      tooltip: context.tr('Take a photo'),
                      icon: Icon(Icons.photo_camera_outlined, color: c.accent),
                      onPressed: () =>
                          _addFiles(() => widget.picker.photos(camera: true)),
                    )
                  : null,
            ),
            _OptionCard(
              key: const ValueKey('add-data-paste'),
              icon: Icons.content_paste_rounded,
              title: context.tr('Paste text'),
              hint: context.tr('A discharge note or a summary'),
              onTap: () => _choose(AddDataOption.paste),
            ),
            _OptionCard(
              key: const ValueKey('add-data-files'),
              icon: Icons.attach_file_rounded,
              title: context.tr('Files'),
              hint: context.tr('PDF or images, up to 10'),
              onTap: () => _addFiles(widget.picker.files),
            ),
          ],
        ),
        if (widget.onGuided != null) ...[
          const SizedBox(height: 10),
          _OptionCard(
            key: const ValueKey('add-data-guided'),
            wide: true,
            icon: Icons.checklist_rounded,
            title: context.tr('Guided discharge'),
            hint: context.tr('A list of points to cover while you record'),
            onTap: () {
              Navigator.of(context).pop();
              widget.onGuided!(_episodeId);
            },
          ),
        ],
        if (_files.isNotEmpty) ...[
          const SizedBox(height: 10),
          _OptionCard(
            key: const ValueKey('add-data-chosen'),
            wide: true,
            icon: Icons.folder_open_rounded,
            title: context.tr('Your chosen files'),
            hint: _files.length == 1
                ? context.tr('1 file')
                : context.tr('{n} files').replaceAll('{n}', '${_files.length}'),
            onTap: () => setState(() => _step = _Step.files),
          ),
        ],
        const SizedBox(height: 12),
        AiPriceLine(next: _next),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.shield_outlined, size: 18, color: c.muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.tr(AppStrings.aiMenuNotice),
                style: type.small.copyWith(fontSize: 13, color: c.muted),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Back to the options from one that has not been sent; null hides it.
  VoidCallback? get _back => switch (_step) {
    _Step.paste || _Step.files => () => setState(() {
      _leftOut.clear();
      _step = _Step.menu;
    }),
    _Step.failed => _change,
    _ => null,
  };

  /// Where the last thing sent was put together.
  _Step get _origin => switch (_last) {
    AiDraftInput(audio: _?) => _Step.record,
    AiDraftInput(:final files) when files.isNotEmpty => _Step.files,
    _ => _Step.paste,
  };

  /// Back to it, with the note and the files as they were.
  void _change() {
    final failed = _step == _Step.failed;
    _dropNothing();
    setState(() {
      _error = null;
      // The microphone starts by itself, so after a failure it waits.
      _step = failed && _origin == _Step.record ? _Step.menu : _origin;
    });
  }

  /// Sending the same again can't help when the server refused it.
  bool get _canRetry => switch (_error) {
    AiRefusal() => false,
    PatientApiException(code: PatientApiException.tooLarge) => false,
    PatientApiException(:final failure) =>
      failure != PatientApiFailure.invalid &&
          failure != PatientApiFailure.forbidden,
    _ => true,
  };

  Widget _saveSwitch(BuildContext context) {
    final c = context.nl;
    return Row(
      children: [
        Icon(Icons.inventory_2_outlined, size: 20, color: c.muted),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            context.tr('Keep photos and files on the patient'),
            style: context.nlType.small.copyWith(color: c.text),
          ),
        ),
        Switch.adaptive(
          key: const ValueKey('add-data-save-files'),
          value: _saveFiles,
          onChanged: (v) => setState(() => _saveFiles = v),
        ),
      ],
    );
  }

  Widget _paste(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final tooLong = _text.text.trim().length > kAiMaxNote;
    return Column(
      key: const ValueKey('add-data-paste-step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('add-data-text'),
          controller: _text,
          minLines: 6,
          maxLines: 12,
          style: type.body.copyWith(color: c.text),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: '${context.tr('Paste the note here')} *',
            hintStyle: type.body.copyWith(color: c.muted),
            filled: true,
            fillColor: c.field,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
              borderSide: BorderSide(color: c.fieldBorder),
            ),
          ),
        ),
        if (tooLong)
          Padding(
            key: const ValueKey('add-data-too-long'),
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              context.tr('The note is too long. 30,000 letters at most.'),
              style: type.small.copyWith(color: c.danger),
            ),
          ),
        const SizedBox(height: 16),
        AiPriceLine(next: _next),
        NLPrimaryButton(
          key: const ValueKey('add-data-send'),
          icon: Icons.auto_awesome_rounded,
          label: context.tr('Read with AI'),
          missing: [if (_text.text.trim().isEmpty) context.tr('Note')],
          onPressed: tooLong ? null : () => _send(_input(text: _text.text)),
        ),
      ],
    );
  }

  Widget _filesStep(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      key: const ValueKey('add-data-files-step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _files.length; i++)
          Padding(
            key: ValueKey('add-data-file-$i'),
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                FileThumb(_files[i]),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NLOwnText(
                        LocalFiles.name(_files[i]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.body.copyWith(color: c.text),
                      ),
                      if (_sizes[_files[i].path] case final size?)
                        Text(
                          fileSizeText(size),
                          textDirection: TextDirection.ltr,
                          style: type.small.copyWith(
                            fontSize: 13,
                            color: c.muted,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  key: ValueKey('add-data-remove-$i'),
                  tooltip: context.tr('Remove'),
                  icon: Icon(Icons.close_rounded, color: c.muted, size: 18),
                  onPressed: () => setState(() {
                    _files.removeAt(i);
                    _leftOut.clear();
                    if (_files.isEmpty) _step = _Step.menu;
                  }),
                ),
              ],
            ),
          ),
        if (_leftOut.isNotEmpty) ...[
          const SizedBox(height: 4),
          _LeftOut(key: const ValueKey('add-data-left-out'), files: _leftOut),
        ],
        if (_files.length < kAiMaxFiles)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const ValueKey('add-data-more'),
              onPressed: () => _addFiles(widget.picker.files),
              icon: Icon(Icons.add_rounded, color: c.accent, size: 18),
              label: Text(
                context.tr('Add more'),
                style: type.body.copyWith(color: c.accent),
              ),
            ),
          ),
        _saveSwitch(context),
        const SizedBox(height: 12),
        AiPriceLine(next: _next),
        NLPrimaryButton(
          key: const ValueKey('add-data-send'),
          icon: Icons.auto_awesome_rounded,
          label: context.tr('Read with AI'),
          onPressed: _files.isEmpty
              ? null
              : () => _send(_input(files: List.of(_files))),
        ),
      ],
    );
  }

  Widget _sending(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final uploading = _progress != null && _progress! < 1;
    final pages = _last?.files.length ?? 0;
    return Column(
      key: const ValueKey('add-data-sending'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(
          value: uploading ? _progress : null,
          color: c.accent,
          backgroundColor: c.segmentTrack,
        ),
        const SizedBox(height: 12),
        Text(
          uploading
              ? context.tr('Uploading…')
              : pages > 0
              ? context
                    .tr('Reading {count} pages…')
                    .replaceAll('{count}', '$pages')
              : context.tr('The AI is reading…'),
          style: type.label.copyWith(color: c.text),
        ),
        const SizedBox(height: 4),
        Text(
          context.tr('You can leave. The draft is kept for you.'),
          style: type.small.copyWith(color: c.muted),
        ),
      ],
    );
  }
}

/// "Add with AI" and what it does; a back arrow inside one of the options.
class _Heading extends StatelessWidget {
  const _Heading({this.back, this.oneSection = false});

  final VoidCallback? back;
  final bool oneSection;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        top: context.isDesktopLayout ? 8 : 0,
        end: NLSheetSpace.close(context),
      ),
      child: Row(
        children: [
          if (back case final back?)
            IconButton(
              key: const ValueKey('add-data-back'),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: back,
              icon: Icon(Icons.arrow_back_rounded, color: c.text),
            )
          else
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: c.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                color: c.onPrimary,
                size: 22,
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Add with AI'),
                  style: type.heading2.copyWith(fontSize: 20, color: c.text),
                ),
                Text(
                  context.tr(
                    oneSection
                        ? 'AI fills this section only.'
                        : 'Give it the case and AI fills the form.',
                  ),
                  style: type.small.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Files the doctor chose that are not sent, and why.
class _LeftOut extends StatelessWidget {
  const _LeftOut({super.key, required this.files});

  final List<({String name, String reason})> files;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.warningFill,
          borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.warning_amber_rounded, size: 20, color: c.warning),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.tr('Not added:'),
                    style: type.label.copyWith(color: c.text),
                  ),
                  for (final f in files) ...[
                    const SizedBox(height: 4),
                    NLOwnText(
                      f.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.body.copyWith(color: c.text),
                    ),
                    Text(
                      context.tr(f.reason),
                      style: type.small.copyWith(color: c.muted),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two by two; one under the other where the text is large.
class _OptionGrid extends StatelessWidget {
  const _OptionGrid({required this.children});

  final List<Widget> children;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(16) > 21) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const SizedBox(height: _gap),
            child,
          ],
        ],
      );
    }
    return Column(
      children: [
        for (var i = 0; i < children.length; i += 2) ...[
          if (i > 0) const SizedBox(height: _gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: children[i]),
                const SizedBox(width: _gap),
                Expanded(child: children[i + 1]),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    required this.onTap,
    this.trailing,
    this.wide = false,
  });

  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback onTap;
  final Widget? trailing;

  /// The whole row, with the icon beside the text.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final mark = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: c.accent.withValues(alpha: c.isDark ? .18 : .08),
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      ),
      child: Icon(icon, color: c.accent, size: 22),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: type.label.copyWith(color: c.text)),
        Text(hint, style: type.small.copyWith(fontSize: 13, color: c.muted)),
      ],
    );
    return Material(
      color: c.field,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.hairline),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: wide
              ? Row(
                  children: [
                    mark,
                    const SizedBox(width: 12),
                    Expanded(child: text),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [mark, ?trailing],
                    ),
                    const SizedBox(height: 10),
                    text,
                  ],
                ),
        ),
      ),
    );
  }
}
