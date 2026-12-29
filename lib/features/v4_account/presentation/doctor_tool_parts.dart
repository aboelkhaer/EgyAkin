import 'dart:math' as math;

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// The mark at the start of a doctor tool.
class DoctorToolIcon extends StatelessWidget {
  const DoctorToolIcon(this.icon, {super.key, this.size = 40});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.accent.withValues(alpha: c.isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: size / 2, color: c.accent),
    );
  }
}

/// A doctor tool's card: its mark and name over its content.
class DoctorToolCard extends StatelessWidget {
  const DoctorToolCard({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return NLCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              DoctorToolIcon(icon),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: context.nlType.label.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                ),
              ),
              if (trailing case final trailing?) ...[
                const SizedBox(width: 8),
                trailing,
              ],
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

/// A small tile that opens a doctor tool.
class DoctorToolTile extends StatelessWidget {
  const DoctorToolTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.detail,
    this.tapKey,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final VoidCallback onTap;
  final Key? tapKey;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Semantics(
      button: true,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
          side: BorderSide(color: c.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: tapKey,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    DoctorToolIcon(icon),
                    const Spacer(),
                    Icon(Icons.arrow_forward_rounded, size: 18, color: c.muted),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: type.label.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                if (detail case final detail?) ...[
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: type.small.copyWith(fontSize: 13, color: c.muted),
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

/// Lays doctor tools out one under another, with [gap] only between those
/// that show. With [sideBySide] they share one row of equal heights.
class DoctorToolsLayout extends MultiChildRenderObjectWidget {
  const DoctorToolsLayout({
    super.key,
    required super.children,
    this.gap = 14,
    this.sideBySide = false,
  });

  final double gap;
  final bool sideBySide;

  @override
  RenderDoctorToolsLayout createRenderObject(BuildContext context) =>
      RenderDoctorToolsLayout(gap, sideBySide, Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    RenderDoctorToolsLayout renderObject,
  ) => renderObject.update(gap, sideBySide, Directionality.of(context));
}

class _ToolsParentData extends ContainerBoxParentData<RenderBox> {}

class RenderDoctorToolsLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ToolsParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ToolsParentData> {
  RenderDoctorToolsLayout(this._gap, this._sideBySide, this._direction);

  double _gap;
  bool _sideBySide;
  TextDirection _direction;

  void update(double gap, bool sideBySide, TextDirection direction) {
    if (gap == _gap && sideBySide == _sideBySide && direction == _direction) {
      return;
    }
    _gap = gap;
    _sideBySide = sideBySide;
    _direction = direction;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ToolsParentData) {
      child.parentData = _ToolsParentData();
    }
  }

  void _place(RenderBox child, Offset offset) =>
      (child.parentData! as _ToolsParentData).offset = offset;

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final all = getChildrenAsList();
    final shown = <RenderBox>[];
    for (final child in all) {
      child.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      _place(child, Offset.zero);
      if (child.size.height > 0) shown.add(child);
    }
    if (shown.isEmpty) {
      size = constraints.constrain(Size(width, 0));
      return;
    }
    if (_sideBySide && shown.length > 1) {
      final each = (width - _gap * (shown.length - 1)) / shown.length;
      var height = 0.0;
      for (final child in shown) {
        child.layout(
          BoxConstraints.tightFor(width: each),
          parentUsesSize: true,
        );
        height = math.max(height, child.size.height);
      }
      for (final (i, child) in shown.indexed) {
        child.layout(
          BoxConstraints.tightFor(width: each, height: height),
          parentUsesSize: true,
        );
        final start = i * (each + _gap);
        _place(
          child,
          Offset(
            _direction == TextDirection.rtl ? width - start - each : start,
            0,
          ),
        );
      }
      size = constraints.constrain(Size(width, height));
      return;
    }
    var y = 0.0;
    for (final (i, child) in shown.indexed) {
      if (i > 0) y += _gap;
      _place(child, Offset(0, y));
      y += child.size.height;
    }
    size = constraints.constrain(Size(width, y));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
