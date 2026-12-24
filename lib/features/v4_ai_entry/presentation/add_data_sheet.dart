import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../app/shared/functions/clean_old_temp_files.dart';
import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../data/ai_draft_api.dart';
import '../data/ai_inputs.dart';
import '../data/pending_ai_draft.dart';
import '../domain/ai_draft.dart';
import 'ai_draft_review_cubit.dart';
import 'recording_panel.dart';

enum AddDataOption { paste, record, photos, files }

/// An episode the draft can go to.
typedef AiEpisodeChoice = ({String id, String name});

const int kAiMaxFiles = 10;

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
  AiRecorder Function()? recorder,
  AiFilePicker? picker,
  AiTrack track = _noTrack,
  VoidCallback? onGuided,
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
    recorder: recorder ?? PluginAiRecorder.new,
    picker: picker ?? const PluginAiFilePicker(),
    track: track,
    onGuided: onGuided,
  ),
);

void _noTrack(String event, Map<String, Object> props) {}

enum _Step { menu, paste, record, files, sending, failed }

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
    this.track = _noTrack,
    this.onGuided,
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
  final AiRecorder Function() recorder;
  final AiFilePicker picker;
  final AiTrack track;

  /// Guided discharge (4.3); null hides the link.
  final VoidCallback? onGuided;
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
  bool _tooMany = false;
  double? _progress;
  String? _error;
  AiDraftInput? _last;

  /// Recordings and picked copies of this sheet, for the clean-up.
  final Set<File> _copies = {};
  bool _busy = false;

  /// Not before a retry could still need them, nor while they are being sent.
  void _dropCopies() {
    if (_busy) return;
    unawaited(widget.deleteCopies({..._copies}));
    _copies.clear();
  }

  @override
  void initState() {
    super.initState();
    final o = widget.option;
    if (o != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _choose(o);
      });
    }
  }

  @override
  void dispose() {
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
    if (!mounted) return _dropCopies();
    setState(() {
      final room = kAiMaxFiles - _files.length;
      _tooMany = picked.length > room;
      _files.addAll(picked.take(room < 0 ? 0 : room));
      if (_files.isNotEmpty) _step = _Step.files;
    });
  }

  Future<void> _send(AiDraftInput input) async {
    _last = input;
    _copies.addAll([?input.audio, ...input.files]);
    _busy = true;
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
      await store.write(patientId, draft.id);
      if (mounted) Navigator.of(context).pop(draft);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _step = _Step.failed;
        _error = centersErrorText(context, e);
      });
    } finally {
      _busy = false;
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
      ),
      _Step.files => _filesStep(context),
      _Step.sending => _sending(context),
      _Step.failed => Column(
        key: const ValueKey('add-data-failed'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLNotice(
            kind: NLNoticeKind.warning,
            text:
                _error ??
                context.tr("Couldn't read this. Nothing was changed."),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('Nothing was changed.'),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 16),
          NLPrimaryButton(
            key: const ValueKey('add-data-retry'),
            icon: Icons.refresh_rounded,
            label: context.tr('Try again'),
            onPressed: _last == null ? null : () => _send(_last!),
          ),
        ],
      ),
    };
    // The window's close button is beside the heading, so the heading stays
    // there; a phone keeps the room for the keyboard and scrolls it all.
    final pinned = context.isDesktopLayout;
    final heading = Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: _Heading(back: _back),
    );
    return Padding(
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
            context.tr('Episode'),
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
            onChanged: (v) => setState(() => _episodeId = v),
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
              widget.onGuided!();
            },
          ),
        ],
        const SizedBox(height: 12),
        _saveSwitch(context),
        const SizedBox(height: 10),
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
    _Step.paste || _Step.files || _Step.failed => () => setState(() {
      _files.clear();
      _tooMany = false;
      _step = _Step.menu;
    }),
    _ => null,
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
        const SizedBox(height: 16),
        NLPrimaryButton(
          key: const ValueKey('add-data-send'),
          icon: Icons.auto_awesome_rounded,
          label: context.tr('Read with AI'),
          missing: [if (_text.text.trim().isEmpty) context.tr('Note')],
          onPressed: () => _send(_input(text: _text.text)),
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
          Row(
            key: ValueKey('add-data-file-$i'),
            children: [
              Icon(Icons.insert_drive_file_outlined, color: c.muted, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  LocalFiles.name(_files[i]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.body.copyWith(color: c.text),
                ),
              ),
              IconButton(
                key: ValueKey('add-data-remove-$i'),
                tooltip: context.tr('Remove'),
                icon: Icon(Icons.close_rounded, color: c.muted, size: 18),
                onPressed: () => setState(() {
                  _files.removeAt(i);
                  _tooMany = false;
                  if (_files.isEmpty) _step = _Step.menu;
                }),
              ),
            ],
          ),
        if (_tooMany) ...[
          const SizedBox(height: 4),
          NLNotice(
            key: const ValueKey('add-data-too-many'),
            kind: NLNoticeKind.warning,
            text: context.tr('Up to 10 files at a time.'),
          ),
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
        NLPrimaryButton(
          key: const ValueKey('add-data-send'),
          icon: Icons.auto_awesome_rounded,
          label: context.tr('Read with AI'),
          onPressed: () => _send(_input(files: List.of(_files))),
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
  const _Heading({this.back});

  final VoidCallback? back;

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
                  context.tr('Give it the case and AI fills the form.'),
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
