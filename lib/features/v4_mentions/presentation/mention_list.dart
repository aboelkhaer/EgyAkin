import 'package:flutter/material.dart';

import '../../../app/theme/new_look/new_look.dart';
import '../../../app/utilities/translation_extension.dart';
import '../../chat/data/mappers/chat_mappers.dart';
import '../../chat/data/models/chat_api_models.dart';
import '../../v4_doctor_profile/presentation/widgets/profile_parts.dart';
import 'mention_picker.dart';

/// The names offered by a [MentionPicker]; nothing while there are none.
class MentionList extends StatelessWidget {
  const MentionList({
    super.key,
    required this.picker,
    this.margin = EdgeInsets.zero,
  });

  final MentionPicker picker;
  final EdgeInsetsGeometry margin;

  static const _rowHeight = 52.0;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: picker,
    builder: (context, _) =>
        picker.isOpen ? _list(context) : const SizedBox.shrink(),
  );

  Widget _list(BuildContext context) {
    final people = picker.people;
    return NewLookTheme(
      child: Builder(
        builder: (context) {
          final c = context.nl;
          return Padding(
            padding: margin,
            // A tap here must not count as a tap outside the text field,
            // which would close the keyboard.
            child: TextFieldTapRegion(
              child: Material(
                key: const ValueKey('mention-list'),
                color: c.surface,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                  side: BorderSide(color: c.border),
                ),
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  label: context.tr('Doctors to mention'),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: _rowHeight * 3.5,
                    ),
                    child: ListView.builder(
                      // A new answer starts at the top.
                      key: ObjectKey(people),
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemExtent: _rowHeight,
                      itemCount: people.length,
                      itemBuilder: (context, i) => _Person(
                        person: people[i],
                        selected: i == picker.selected,
                        onTap: () => picker.pick(people[i]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Person extends StatefulWidget {
  const _Person({
    required this.person,
    required this.selected,
    required this.onTap,
  });

  final ChatUserModel person;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_Person> createState() => _PersonState();
}

class _PersonState extends State<_Person> {
  @override
  void didUpdateWidget(_Person old) {
    super.didUpdateWidget(old);
    // The arrow keys can walk past the rows in view.
    if (widget.selected && !old.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        for (final policy in const [
          ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        ]) {
          Scrollable.ensureVisible(context, alignmentPolicy: policy);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final person = widget.person;
    final about = [
      person.specialty,
      person.workingplace,
    ].map((v) => v?.trim() ?? '').where((v) => v.isNotEmpty).join(' · ');
    return Semantics(
      button: true,
      selected: widget.selected,
      child: InkWell(
        key: ValueKey('mention-${person.id}'),
        canRequestFocus: false,
        onTap: widget.onTap,
        child: Ink(
          color: widget.selected ? c.field : null,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              ProfileAvatar(
                name: ChatMappers.userDisplayName(person),
                image: person.image,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ChatMappers.userDisplayName(person),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.label.copyWith(color: c.text),
                    ),
                    if (about.isNotEmpty)
                      Text(
                        about,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.small.copyWith(color: c.muted),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
