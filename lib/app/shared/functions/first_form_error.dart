import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';

/// Scrolls to the first field under [context] that shows an error. Fields
/// that are not drawn are passed over. Answers false when there is none.
bool showFirstFormError(BuildContext context) {
  BuildContext? first;
  void visit(Element element) {
    if (first != null) return;
    if (element is StatefulElement && element.state is FormFieldState) {
      final box = element.findRenderObject();
      if ((element.state as FormFieldState).hasError &&
          box is RenderBox &&
          box.hasSize &&
          !box.size.isEmpty) {
        first = element;
        return;
      }
    }
    element.visitChildElements(visit);
  }

  context.visitChildElements(visit);
  final field = first;
  if (field == null) return false;
  Scrollable.ensureVisible(
    field,
    alignment: .2,
    duration: NewLookMetrics.reduceMotion(context)
        ? Duration.zero
        : NewLookMetrics.page,
    curve: Curves.easeOutCubic,
  );
  return true;
}
