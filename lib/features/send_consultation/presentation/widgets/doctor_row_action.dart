import 'package:flutter/material.dart';

/// What a doctor's row offers when it can't be ticked: remove them from the
/// consultation, or open the one that already asks them.
class DoctorRowAction {
  const DoctorRowAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.note,
  });

  final String label;
  final IconData icon;

  /// Null shows no button, only [note].
  final VoidCallback? onTap;

  /// Why the row can't be ticked.
  final String? note;
}
