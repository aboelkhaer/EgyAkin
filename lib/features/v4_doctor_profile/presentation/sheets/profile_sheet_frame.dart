import 'dart:async';

import 'package:egy_akin/app/shared/widgets/ask_first.dart';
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
    this.icon = Icons.edit_outlined,
    this.subtitle,
    this.headerBelow,
    this.pinned,
    this.fields,
    this.missing,
    this.onDelete,
    this.deleteQuestion,
  });

  final String title;
  final IconData icon;

  /// A quieter line under [title]; it makes room for the keyboard.
  final String? subtitle;

  /// Drawn on the wine head, under the title.
  final Widget? headerBelow;
  final Widget child;

  /// Stays above the scrolling [child], such as its search box.
  final Widget? pinned;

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

  @override
  void initState() {
    super.initState();
    widget.fields?.addListener(_clearError);
  }

  @override
  void didUpdateWidget(ProfileSheetFrame<T> old) {
    super.didUpdateWidget(old);
    if (identical(old.fields, widget.fields)) return;
    old.fields?.removeListener(_clearError);
    widget.fields?.addListener(_clearError);
  }

  @override
  void dispose() {
    widget.fields?.removeListener(_clearError);
    super.dispose();
  }

  /// What the last save was told no longer fits what is written now.
  void _clearError() {
    if (_error != null && !_saving) setState(() => _error = null);
  }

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
    if (_saving) return;
    final sure = await askToDelete(
      context,
      title: widget.deleteQuestion ?? context.tr('Delete this?'),
      message: context.tr('It leaves your profile. This cannot be undone.'),
    );
    if (sure && mounted) await _run(widget.onDelete!);
  }

  Future<void> _askToLeave() async {
    if (_saving) return;
    final navigator = Navigator.of(context);
    final leave =
        !widget.isDirty() ||
        await askToLeave(
          context,
          message: context.tr('What you wrote here is lost.'),
        );
    if (leave && mounted) navigator.pop();
  }

  static const _side = 16.0;

  Widget _inset(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _side),
    child: child,
  );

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
        child: _SaveOnEnter(
          save: () {
            if ((widget.missing?.call() ?? const []).isEmpty) {
              unawaited(_run(widget.onSave));
            }
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _inset(
                  _SheetHead(
                    icon: widget.icon,
                    title: widget.title,
                    subtitle: widget.subtitle,
                    below: widget.headerBelow,
                  ),
                ),
                const SizedBox(height: 14),
                if (widget.pinned case final pinned?) _inset(pinned),
                Flexible(
                  child: SingleChildScrollView(
                    // As wide as the sheet, so that the scroll bar is beside
                    // the fields; 3 above for the ring of a focused one.
                    padding: const EdgeInsets.symmetric(
                      horizontal: _side,
                      vertical: 3,
                    ),
                    child: widget.child,
                  ),
                ),
                if (_error != null)
                  _inset(
                    NLFieldMessage(
                      key: const ValueKey('profile-save-error'),
                      text: _error!,
                    ),
                  ),
                const SizedBox(height: 10),
                Divider(height: 1, color: c.hairline),
                const SizedBox(height: 12),
                _inset(
                  ListenableBuilder(
                    listenable:
                        widget.fields ?? const AlwaysStoppedAnimation(0),
                    builder: (context, _) {
                      final missing =
                          widget.missing?.call() ?? const <String>[];
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!_saving && missing.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: c.background,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    size: 16,
                                    color: c.muted,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(child: NLMissingLine(missing)),
                                ],
                              ),
                            ),
                          NLPrimaryButton(
                            key: const ValueKey('profile-save'),
                            label: context.tr('Save'),
                            icon: Icons.check_rounded,
                            arrow: false,
                            height: 52,
                            fontSize: 16,
                            radius: 16,
                            loading: _saving,
                            missing: missing,
                            showMissingLine: false,
                            onPressed: () => _run(widget.onSave),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                if (widget.onDelete != null) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: NLLink(
                      key: const ValueKey('profile-delete'),
                      icon: Icons.delete_outline_rounded,
                      label: context.tr('Delete'),
                      color: c.danger,
                      onTap: () {
                        unawaited(_delete());
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The wine head of an edit sheet.
class _SheetHead extends StatelessWidget {
  const _SheetHead({
    required this.icon,
    required this.title,
    this.subtitle,
    this.below,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final line = typing ? null : subtitle;
    return NLWinePanel(
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: nlWineGlass(radius: 14),
                child: Icon(icon, size: 22, color: c.panelText),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: type.heading2.copyWith(
                          fontSize: 18,
                          height: 1.25,
                          color: c.panelText,
                        ),
                      ),
                    ),
                    if (line != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        line,
                        style: type.small.copyWith(
                          fontSize: 13,
                          height: 1.4,
                          color: c.panelMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (below != null) ...[const SizedBox(height: 12), below!],
        ],
      ),
    );
  }
}

/// Lets a field of one line save its sheet with Enter.
class _SaveOnEnter extends InheritedWidget {
  const _SaveOnEnter({required this.save, required super.child});

  final VoidCallback save;

  @override
  bool updateShouldNotify(_SaveOnEnter old) => false;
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
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );
    final multiline = widget.maxLines > 1;
    final used = widget.controller.text.characters.length;
    final near = used >= widget.limit * 0.9;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
            textInputAction: multiline ? null : TextInputAction.done,
            onSubmitted: multiline
                ? null
                : (_) => context
                      .getInheritedWidgetOfExactType<_SaveOnEnter>()
                      ?.save(),
            cursorColor: c.accent,
            style: type.body.copyWith(height: 1.45, color: c.text),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: c.background,
              hintText: widget.hint,
              hintMaxLines: 3,
              hintStyle: type.body.copyWith(
                fontSize: 15,
                height: 1.45,
                color: c.muted,
              ),
              contentPadding: const EdgeInsets.all(16),
              border: border(c.fieldBorder),
              enabledBorder: border(c.fieldBorder),
              focusedBorder: border(context.nlFocus, 1.5),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: ExcludeSemantics(
                child: Text(
                  widget.label,
                  style: type.small.copyWith(fontSize: 12.5, color: c.muted),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: near ? c.warningFill : c.segmentTrack,
                borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
              ),
              child: Text(
                '$used/${widget.limit}',
                textDirection: TextDirection.ltr,
                style: type.small.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: near ? c.warning : c.muted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
