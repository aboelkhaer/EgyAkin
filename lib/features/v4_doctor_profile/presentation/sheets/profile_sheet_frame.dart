import 'dart:async';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../v4_centers/presentation/widgets/choice_row.dart';
import '../../data/doctor_profile_models.dart';
import '../widgets/profile_parts.dart';

/// Opens one of the profile's edit sheets; answers the saved profile, or
/// null when nothing was saved.
Future<DoctorProfile?> showProfileSheet(BuildContext context, Widget sheet) =>
    showCentersSheet<DoctorProfile>(
      context,
      builder: (_) => NewLookTheme(child: sheet),
    );

/// Asks before something that cannot be taken back, or before losing text.
Future<bool> askProfileQuestion(
  BuildContext context, {
  required String title,
  required String yes,
  required String no,
  String? message,
  bool destructive = false,
}) async {
  final answer = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionBuilder: nlDialogTransition,
    pageBuilder: (dialogContext, _, _) => NewLookTheme(
      child: NLDialog(
        key: const ValueKey('profile-question'),
        title: title,
        message: message,
        icon: destructive
            ? Icons.delete_outline_rounded
            : Icons.warning_amber_rounded,
        tone: destructive ? NLDialogTone.danger : NLDialogTone.warning,
        primaryKey: const ValueKey('profile-question-yes'),
        primaryLabel: yes,
        primaryDestructive: destructive,
        onPrimary: () => Navigator.of(dialogContext).pop(true),
        secondaryKey: const ValueKey('profile-question-no'),
        secondaryLabel: no,
        onSecondary: () => Navigator.of(dialogContext).pop(false),
      ),
    ),
  );
  return answer ?? false;
}

/// The frame of every edit sheet: title, scrolling body, the error of a
/// failed save and the Save button. Closes with what was saved, the whole
/// profile or list, and asks first when typed text would be lost.
class ProfileSheetFrame<T extends Object> extends StatefulWidget {
  const ProfileSheetFrame({
    super.key,
    required this.title,
    required this.child,
    required this.onSave,
    required this.isDirty,
    this.fields,
    this.missing,
    this.onDelete,
    this.deleteQuestion,
  });

  final String title;
  final Widget child;

  /// Null stops the save: a field is not valid yet and says so itself.
  final Future<T>? Function() onSave;
  final bool Function() isDirty;

  /// The required fields still empty. Save stays off and names them; read
  /// again whenever [fields] change.
  final List<String> Function()? missing;
  final Listenable? fields;

  /// Shows a Delete button under Save.
  final Future<T> Function()? onDelete;
  final String? deleteQuestion;

  @override
  State<ProfileSheetFrame<T>> createState() => _ProfileSheetFrameState<T>();
}

class _ProfileSheetFrameState<T extends Object>
    extends State<ProfileSheetFrame<T>> {
  bool _saving = false;
  String? _error;

  Future<void> _run(Future<T>? Function() action) async {
    if (_saving) return;
    final future = action();
    if (future == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    try {
      final saved = await future;
      if (mounted) navigator.pop(saved);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = profileErrorText(context, e);
      });
    }
  }

  Future<void> _delete() async {
    final sure = await askProfileQuestion(
      context,
      title: widget.deleteQuestion ?? context.tr('Delete this?'),
      yes: context.tr('Delete'),
      no: context.tr('Cancel'),
      destructive: true,
    );
    if (sure && mounted) await _run(widget.onDelete!);
  }

  Future<void> _askToLeave() async {
    if (_saving) return;
    final navigator = Navigator.of(context);
    final leave =
        !widget.isDirty() ||
        await askProfileQuestion(
          context,
          title: context.tr('Leave without saving?'),
          yes: context.tr('Leave'),
          no: context.tr('Keep editing'),
        );
    if (leave && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_askToLeave());
      },
      // A drag inside the form must not throw the sheet and its text away.
      child: GestureDetector(
        onVerticalDragUpdate: (_) {},
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  widget.title,
                  style: context.nlType.label.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  // Room for the ring of a focused field.
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 3,
                  ),
                  child: widget.child,
                ),
              ),
              if (_error != null)
                NLFieldMessage(
                  key: const ValueKey('profile-save-error'),
                  text: _error!,
                ),
              const SizedBox(height: 16),
              ListenableBuilder(
                listenable: widget.fields ?? const AlwaysStoppedAnimation(0),
                builder: (context, _) => NLPrimaryButton(
                  key: const ValueKey('profile-save'),
                  label: context.tr('Save'),
                  arrow: false,
                  loading: _saving,
                  missing: widget.missing?.call() ?? const [],
                  onPressed: () => _run(widget.onSave),
                ),
              ),
              if (widget.onDelete != null) ...[
                const SizedBox(height: 8),
                Center(
                  child: NLLink(
                    key: const ValueKey('profile-delete'),
                    label: context.tr('Delete'),
                    color: c.danger,
                    onTap: () {
                      if (!_saving) unawaited(_delete());
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A labelled text box with a "34/120" counter, in the look of
/// [NLTextField]. Grows up to [maxLines].
class ProfileTextArea extends StatefulWidget {
  const ProfileTextArea({
    super.key,
    required this.label,
    required this.controller,
    required this.limit,
    this.hint,
    this.minLines = 1,
    this.maxLines = 1,
  });

  final String label;
  final String? hint;
  final TextEditingController controller;
  final int limit;
  final int minLines;
  final int maxLines;

  @override
  State<ProfileTextArea> createState() => _ProfileTextAreaState();
}

class _ProfileTextAreaState extends State<ProfileTextArea> {
  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      borderSide: BorderSide(color: color),
    );
    final multiline = widget.maxLines > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                style: type.label.copyWith(color: c.text),
              ),
            ),
            Text(
              '${widget.controller.text.characters.length}/${widget.limit}',
              textDirection: TextDirection.ltr,
              style: type.small.copyWith(fontSize: 13, color: c.muted),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Semantics(
          label: widget.label,
          child: TextField(
            controller: widget.controller,
            autofocus: true,
            minLines: widget.minLines,
            maxLines: widget.maxLines,
            keyboardType: multiline
                ? TextInputType.multiline
                : TextInputType.text,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [
              LengthLimitingTextInputFormatter(widget.limit),
              if (!multiline) FilteringTextInputFormatter.singleLineFormatter,
            ],
            onChanged: (_) => setState(() {}),
            cursorColor: c.accent,
            style: type.body.copyWith(height: 1.45, color: c.text),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: c.field,
              hintText: widget.hint,
              hintMaxLines: 3,
              hintStyle: type.body.copyWith(height: 1.45, color: c.muted),
              contentPadding: const EdgeInsets.all(14),
              border: border(c.fieldBorder),
              enabledBorder: border(c.fieldBorder),
              focusedBorder: border(context.nlFocus),
            ),
          ),
        ),
      ],
    );
  }
}
