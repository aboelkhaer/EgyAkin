import 'dart:math' as math;

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// The mark at the start of a doctor tool.
typedef DoctorToolIcon = NLIconTile;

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

/// On the doctor tools page, a tool holds its place while it loads.
class DoctorToolsLoading extends InheritedWidget {
  const DoctorToolsLoading({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DoctorToolsLoading>() != null;

  @override
  bool updateShouldNotify(DoctorToolsLoading oldWidget) => false;
}

enum DoctorToolShape { banner, tile, certificate, research }

/// The outline of a doctor tool while it loads. Elsewhere it takes no room.
class DoctorToolSkeleton extends StatefulWidget {
  const DoctorToolSkeleton(this.shape, {super.key});

  final DoctorToolShape shape;

  @override
  State<DoctorToolSkeleton> createState() => _DoctorToolSkeletonState();
}

class _DoctorToolSkeletonState extends State<DoctorToolSkeleton>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (DoctorToolsLoading.of(context) &&
        !NewLookMetrics.reduceMotion(context)) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!DoctorToolsLoading.of(context)) return const SizedBox.shrink();
    final c = context.nl;
    final banner = widget.shape == DoctorToolShape.banner;
    final fill = banner ? c.onPrimary.withValues(alpha: 0.18) : c.segmentTrack;

    Widget block(double? w, double h, {double r = 6}) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(r),
      ),
    );
    Widget line(double share, double h) => FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: share,
      child: block(null, h),
    );
    final head = Row(
      children: [
        block(40, 40, r: 12),
        const SizedBox(width: 12),
        Expanded(child: line(0.5, 14)),
      ],
    );
    Widget field() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line(0.45, 12),
        const SizedBox(height: 10),
        block(null, 50, r: 10),
      ],
    );

    final List<Widget> parts = switch (widget.shape) {
      DoctorToolShape.banner => [
        Row(
          children: [
            block(44, 44, r: 13),
            const SizedBox(width: 12),
            Expanded(child: line(0.35, 12)),
          ],
        ),
        const SizedBox(height: 20),
        line(0.55, 18),
        const SizedBox(height: 4),
      ],
      DoctorToolShape.tile => [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: block(40, 40, r: 12),
        ),
        const SizedBox(height: 18),
        line(0.85, 14),
        const SizedBox(height: 10),
        line(0.6, 11),
        const SizedBox(height: 4),
      ],
      DoctorToolShape.certificate => [
        head,
        const SizedBox(height: 16),
        block(null, 98, r: 14),
      ],
      DoctorToolShape.research => [
        head,
        const SizedBox(height: 20),
        field(),
        const SizedBox(height: 40),
        field(),
        const SizedBox(height: 18),
        block(null, 48, r: 10),
      ],
    };
    final content = FadeTransition(
      opacity: _pulse,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: parts,
      ),
    );
    return ExcludeSemantics(
      child: banner
          ? Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: c.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: content,
            )
          : NLCard(
              padding: EdgeInsets.all(
                widget.shape == DoctorToolShape.tile ? 16 : 18,
              ),
              child: content,
            ),
    );
  }
}
