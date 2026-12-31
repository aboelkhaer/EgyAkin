import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart'
    show homeShadow;
import 'package:flutter/material.dart';

import '../new_look_theme.dart';

/// A search box over a list, in the look of the search on Home.
class NLSearchBox extends StatefulWidget {
  const NLSearchBox({
    super.key,
    required this.query,
    required this.hint,
    required this.onChanged,
    this.clearKey,
  });

  final String query;
  final String hint;
  final Key? clearKey;
  final ValueChanged<String> onChanged;

  @override
  State<NLSearchBox> createState() => _NLSearchBoxState();
}

class _NLSearchBoxState extends State<NLSearchBox> {
  late final _text = TextEditingController(text: widget.query);
  final _focus = FocusNode();

  @override
  void didUpdateWidget(NLSearchBox old) {
    super.didUpdateWidget(old);
    // The screen can empty the search too.
    if (widget.query != old.query && widget.query != _text.text) {
      _text.text = widget.query;
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    widget.onChanged('');
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final radius = BorderRadius.circular(18);
    return ListenableBuilder(
      listenable: Listenable.merge([_text, _focus]),
      builder: (context, field) {
        final active = _focus.hasFocus;
        return AnimatedContainer(
          duration: NewLookMetrics.reduceMotion(context)
              ? Duration.zero
              : NewLookMetrics.tap,
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsetsDirectional.only(start: 9, end: 5),
          decoration: BoxDecoration(
            color: c.field,
            borderRadius: radius,
            border: Border.all(
              width: 1.5,
              color: active ? context.nlFocus : c.hairline,
            ),
            boxShadow: homeShadow(c),
          ),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: c.accent.withValues(alpha: c.isDark ? .2 : .09),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.search_rounded, size: 20, color: c.accent),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(child: field!),
              if (_text.text.isNotEmpty)
                IconButton(
                  key: widget.clearKey,
                  tooltip: context.tr('Clear'),
                  onPressed: _clear,
                  icon: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: c.segmentTrack,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close_rounded, size: 15, color: c.text),
                  ),
                )
              else
                const SizedBox(width: 9),
            ],
          ),
        );
      },
      child: Semantics(
        label: context.tr('Search'),
        child: TextFormField(
          controller: _text,
          focusNode: _focus,
          onChanged: widget.onChanged,
          textInputAction: TextInputAction.search,
          autocorrect: false,
          cursorColor: c.accent,
          style: type.body.copyWith(height: 1.3, color: c.text),
          decoration: InputDecoration(
            isDense: true,
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
            hintText: widget.hint,
            hintMaxLines: 1,
            hintStyle: type.body.copyWith(
              fontSize: 14.5,
              height: 1.3,
              color: c.muted,
            ),
          ),
        ),
      ),
    );
  }
}
