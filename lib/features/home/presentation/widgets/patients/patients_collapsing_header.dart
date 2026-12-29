import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// The Patients header floating over its list. It slides up out of view
/// while the list scrolls down, as the Community header does, and the list
/// keeps its place underneath.
class PatientsChrome extends StatefulWidget {
  const PatientsChrome({
    super.key,
    required this.hidden,
    required this.header,
    required this.body,
  });

  final ValueListenable<bool> hidden;
  final Widget header;

  /// The list, given the height of the header to leave free at its top.
  final Widget Function(BuildContext context, double inset) body;

  @override
  State<PatientsChrome> createState() => _PatientsChromeState();
}

class _PatientsChromeState extends State<PatientsChrome>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
    value: widget.hidden.value ? 0 : 1,
  );

  @override
  void initState() {
    super.initState();
    widget.hidden.addListener(_follow);
  }

  @override
  void didUpdateWidget(PatientsChrome old) {
    super.didUpdateWidget(old);
    if (old.hidden == widget.hidden) return;
    old.hidden.removeListener(_follow);
    widget.hidden.addListener(_follow);
    _follow();
  }

  @override
  void dispose() {
    widget.hidden.removeListener(_follow);
    _controller.dispose();
    super.dispose();
  }

  void _follow() =>
      widget.hidden.value ? _controller.reverse() : _controller.forward();

  @override
  Widget build(BuildContext context) => ClipRect(
    child: _ChromeLayout(
      children: [
        LayoutBuilder(
          builder: (context, box) =>
              widget.body(context, (box as _InsetConstraints).inset),
        ),
        AnimatedBuilder(
          animation: _controller,
          child: RepaintBoundary(child: widget.header),
          builder: (context, child) {
            final t = Curves.easeOutCubic.transform(_controller.value);
            return IgnorePointer(
              ignoring: t < 0.05,
              child: ExcludeSemantics(
                excluding: widget.hidden.value,
                child: FractionalTranslation(
                  translation: Offset(0, t - 1),
                  child: child,
                ),
              ),
            );
          },
        ),
      ],
    ),
  );
}

/// The size of the list with the height of the header over it.
class _InsetConstraints extends BoxConstraints {
  _InsetConstraints(Size size, this.inset)
    : super(
        minWidth: size.width,
        maxWidth: size.width,
        minHeight: size.height,
        maxHeight: size.height,
      );

  final double inset;

  @override
  bool operator ==(Object other) =>
      other is _InsetConstraints && other.inset == inset && super == other;

  @override
  int get hashCode => Object.hash(super.hashCode, inset);
}

class _ChromeParentData extends ContainerBoxParentData<RenderBox> {}

class _ChromeLayout extends MultiChildRenderObjectWidget {
  const _ChromeLayout({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderChromeLayout();
}

/// Measures the header first, so the list starts below it on the first frame.
class _RenderChromeLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ChromeParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ChromeParentData> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ChromeParentData) {
      child.parentData = _ChromeParentData();
    }
  }

  @override
  void performLayout() {
    size = constraints.biggest;
    final body = firstChild!;
    final header = lastChild!;
    header.layout(
      BoxConstraints.tightFor(width: size.width),
      parentUsesSize: true,
    );
    body.layout(_InsetConstraints(size, header.size.height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
