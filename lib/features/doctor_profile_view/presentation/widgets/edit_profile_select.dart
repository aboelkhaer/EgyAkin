import 'dart:math' as math;

import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import 'edit_profile_parts.dart';

/// A choice from a list, in the box of the other fields. Its options open
/// in a card beside it.
class EditProfileSelect extends FormField<String> {
  EditProfileSelect({
    super.key,
    required String fieldKey,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
    required FormFieldValidator<String> super.validator,
    String Function(String option)? labelOf,
  }) : super(
         initialValue: (value ?? '').isEmpty ? null : value,
         builder: (field) => _SelectBox(
           fieldKey: fieldKey,
           field: field,
           options: options,
           labelOf: labelOf ?? (o) => o,
           onChanged: onChanged,
         ),
       );

  @override
  FormFieldState<String> createState() => _SelectState();
}

class _SelectState extends FormFieldState<String> {
  @override
  void didUpdateWidget(EditProfileSelect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      setValue(widget.initialValue);
    }
  }
}

class _SelectBox extends StatefulWidget {
  const _SelectBox({
    required this.fieldKey,
    required this.field,
    required this.options,
    required this.labelOf,
    required this.onChanged,
  });

  final String fieldKey;
  final FormFieldState<String> field;
  final List<String> options;
  final String Function(String) labelOf;
  final ValueChanged<String?> onChanged;

  @override
  State<_SelectBox> createState() => _SelectBoxState();
}

class _SelectBoxState extends State<_SelectBox> {
  bool _open = false;

  Future<void> _show() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final navigator = Navigator.of(context);
    final box = context.findRenderObject()! as RenderBox;
    final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
    final anchor = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
    final title =
        context.findAncestorWidgetOfExactType<EditProfileField>()?.label ??
        context.tr(AppStrings.choose);
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    final direction = Directionality.of(context);
    final isDark = context.nl.isDark;
    final choices = [
      for (final option in widget.options)
        (value: option, label: widget.labelOf(option)),
    ];
    final selected = widget.field.value;
    final icon = editProfileIconOf(widget.fieldKey);

    setState(() => _open = true);
    final picked = await navigator.push(
      _SelectRoute(
        anchor: anchor,
        barrierLabel: MaterialLocalizations.of(
          context,
        ).modalBarrierDismissLabel,
        builder: (context) => themes.wrap(
          Directionality(
            textDirection: direction,
            child: NewLookTheme(
              isDark: isDark,
              child: _SelectMenu(
                title: title,
                icon: icon,
                choices: choices,
                selected: selected,
              ),
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _open = false);
    if (picked == null) return;
    widget.field.didChange(picked);
    widget.onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final style = NewLookFields.textStyle(context);
    final value = widget.field.value;
    final enabled = widget.options.isNotEmpty;
    return Semantics(
      button: true,
      enabled: enabled,
      expanded: _open,
      child: InkWell(
        onTap: enabled ? _show : null,
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          isFocused: _open,
          isEmpty: value == null,
          decoration:
              NewLookFields.decoration(
                context,
                hint: context.tr(AppStrings.choose),
                prefix: EditProfileFieldIcon(widget.fieldKey),
                suffix: AnimatedRotation(
                  turns: _open ? .5 : 0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: _open ? c.accent : c.muted,
                  ),
                ),
              ).copyWith(
                enabled: enabled,
                errorText: widget.field.errorText,
                contentPadding: const EdgeInsetsDirectional.fromSTEB(
                  14,
                  12,
                  4,
                  12,
                ),
              ),
          child: Text(
            value == null ? '' : widget.labelOf(value),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ),
    );
  }
}

class _SelectRoute extends PopupRoute<String> {
  _SelectRoute({
    required this.anchor,
    required this.builder,
    required this.barrierLabel,
  });

  final Rect anchor;
  final WidgetBuilder builder;

  @override
  final String barrierLabel;

  @override
  Color get barrierColor => Colors.black.withValues(alpha: .12);

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 220);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 150);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final media = MediaQuery.of(context);
    final screen = media.size;
    const gap = 8.0;
    const edge = 12.0;
    final top = media.padding.top + edge;
    final bottom =
        screen.height -
        math.max(media.padding.bottom, media.viewInsets.bottom) -
        edge;
    final below = bottom - anchor.bottom - gap;
    final over = anchor.top - gap - top;
    final above = below < 280 && over > below;
    final room = math.max(160.0, math.min(380.0, above ? over : below));
    final width = math.min(
      math.max(anchor.width, 240.0),
      screen.width - edge * 2,
    );
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final left = (rtl ? anchor.right - width : anchor.left)
        .clamp(edge, math.max(edge, screen.width - width - edge))
        .toDouble();
    final curve = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return Stack(
      children: [
        Positioned(
          left: left,
          width: width,
          top: above ? null : anchor.bottom + gap,
          bottom: above ? screen.height - anchor.top + gap : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: room),
            child: FadeTransition(
              opacity: curve,
              child: ScaleTransition(
                scale: Tween(begin: .94, end: 1.0).animate(curve),
                alignment: above ? Alignment.bottomCenter : Alignment.topCenter,
                child: builder(context),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

typedef _Choice = ({String value, String label});

class _SelectMenu extends StatefulWidget {
  const _SelectMenu({
    required this.title,
    required this.icon,
    required this.choices,
    required this.selected,
  });

  final String title;
  final IconData icon;
  final List<_Choice> choices;
  final String? selected;

  @override
  State<_SelectMenu> createState() => _SelectMenuState();
}

class _SelectMenuState extends State<_SelectMenu> {
  static const _row = 50.0;
  late final _scroll = ScrollController(
    initialScrollOffset: math.max(
      0,
      (widget.choices.indexWhere((o) => o.value == widget.selected) - 1) * _row,
    ),
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final radius = BorderRadius.circular(18);
    return DecoratedBox(
      key: const ValueKey('edit-profile-options'),
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: (c.isDark ? Colors.black : c.primary).withValues(
              alpha: c.isDark ? .45 : .16,
            ),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: c.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Row(
                children: [
                  NLIconTile(widget.icon, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.label.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: c.hairline),
            Flexible(
              child: ListView.builder(
                controller: _scroll,
                shrinkWrap: true,
                padding: const EdgeInsets.all(6),
                itemCount: widget.choices.length,
                itemBuilder: (context, i) => _Option(
                  choice: widget.choices[i],
                  selected: widget.choices[i].value == widget.selected,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.choice, required this.selected});

  final _Choice choice;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final ink = c.isDark ? c.accent : c.primary;
    final radius = BorderRadius.circular(12);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected
              ? c.accent.withValues(alpha: c.isDark ? .14 : .07)
              : Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            key: ValueKey('edit-profile-option-${choice.value}'),
            borderRadius: radius,
            onTap: () => Navigator.of(context).pop(choice.value),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        choice.label,
                        style: context.nlType.body.copyWith(
                          fontSize: 14.5,
                          height: 1.3,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: selected ? ink : c.text,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: selected ? c.primaryGradient : null,
                        border: selected
                            ? null
                            : Border.all(color: c.border, width: 1.5),
                      ),
                      child: selected
                          ? Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: c.onPrimary,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
