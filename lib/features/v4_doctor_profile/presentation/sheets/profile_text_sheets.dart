import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../data/doctor_profile_api.dart';
import '../../data/doctor_profile_models.dart';
import 'profile_sheet_frame.dart';

/// Edits the one line under my name.
class HeadlineSheet extends StatelessWidget {
  const HeadlineSheet({
    super.key,
    required this.api,
    this.initial,
    this.limit = 120,
  });

  final DoctorProfileApi api;
  final String? initial;
  final int limit;

  @override
  Widget build(BuildContext context) => _TextSheet(
    title: context.tr('Headline'),
    icon: Icons.short_text_rounded,
    label: context.tr('One line about what you do'),
    hint: context.tr('For example: Dialysis unit lead, Mansoura'),
    initial: initial,
    limit: limit,
    save: (text) => api.saveProfile(headline: text),
  );
}

/// Edits the text about me.
class AboutSheet extends StatelessWidget {
  const AboutSheet({
    super.key,
    required this.api,
    this.initial,
    this.limit = 2000,
  });

  final DoctorProfileApi api;
  final String? initial;
  final int limit;

  @override
  Widget build(BuildContext context) => _TextSheet(
    title: context.tr('About the doctor'),
    icon: Icons.notes_rounded,
    label: context.tr('Write about your work'),
    hint: context.tr(
      'What you treat, what you teach and what you are researching.',
    ),
    initial: initial,
    limit: limit,
    lines: 8,
    save: (text) => api.saveProfile(about: text),
  );
}

class _TextSheet extends StatefulWidget {
  const _TextSheet({
    required this.title,
    required this.icon,
    required this.label,
    required this.hint,
    required this.initial,
    required this.limit,
    required this.save,
    this.lines = 1,
  });

  final String title;
  final IconData icon;
  final String label;
  final String hint;
  final String? initial;
  final int limit;

  /// More than one makes it a text box.
  final int lines;

  /// An empty text clears it.
  final Future<DoctorProfile> Function(String text) save;

  @override
  State<_TextSheet> createState() => _TextSheetState();
}

class _TextSheetState extends State<_TextSheet> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ProfileSheetFrame(
    title: widget.title,
    icon: widget.icon,
    isDirty: () => _text.text.trim() != (widget.initial ?? ''),
    onSave: () => widget.save(_text.text),
    child: ProfileTextArea(
      label: widget.label,
      hint: widget.hint,
      controller: _text,
      limit: widget.limit,
      minLines: widget.lines == 1 ? 1 : 5,
      maxLines: widget.lines,
    ),
  );
}
