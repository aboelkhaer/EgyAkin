import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../../v4_patient_api/patient_api_models.dart' as v4;

/// "Mansoura · Dakahlia", or null when the center has no place.
String? centerPlace(v4.Center center) {
  final parts = {?center.city, ?center.governorate};
  return parts.isEmpty ? null : parts.join(' · ');
}

/// The chosen center (or doctor) as a field: a tap opens the list. Empty, it
/// says what to choose.
class PickBox extends StatelessWidget {
  const PickBox({
    super.key,
    required this.text,
    required this.onTap,
    this.detail,
    this.icon = Icons.local_hospital_outlined,
    this.placeholder = false,
    this.loading = false,
    this.waiting = false,
  });

  /// The box of [center]; [empty] and [emptyDetail] while there is none.
  factory PickBox.center({
    Key? key,
    required v4.Center? center,
    required String language,
    required String empty,
    String? emptyDetail,
    required VoidCallback? onTap,
    bool loading = false,
  }) => PickBox(
    key: key,
    text: center?.nameFor(language) ?? empty,
    detail: center == null ? emptyDetail : centerPlace(center),
    placeholder: center == null,
    waiting: center != null && !center.verified,
    loading: loading,
    onTap: onTap,
  );

  final String text;
  final String? detail;
  final IconData icon;
  final VoidCallback? onTap;
  final bool placeholder;
  final bool loading;

  /// An admin has not reviewed this center yet.
  final bool waiting;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    child: _Card(
      line: NLSoftFields.of(context)
          ? context.nl.border
          : context.nl.fieldBorder,
      fill: NLSoftFields.of(context)
          ? context.nl.background
          : context.nl.field,
      onTap: onTap,
      start: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: context.nl.segmentTrack,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: context.nlSelected.line),
      ),
      text: text,
      detail: detail,
      waiting: waiting,
      end: loading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : onTap == null
          ? null
          : placeholder
          ? Icon(Icons.expand_more_rounded, color: context.nl.muted)
          : Text(
              context.tr('Change'),
              style: context.nlType.small.copyWith(
                fontWeight: FontWeight.w600,
                color: context.nlSelected.line,
              ),
            ),
    ),
  );
}

/// One center of a list.
class CenterTile extends StatelessWidget {
  const CenterTile({
    super.key,
    required this.center,
    required this.language,
    required this.selected,
    required this.onTap,
    this.rich = false,
  });

  /// With a hospital mark and the choice at the end, for the picker.
  final bool rich;

  final v4.Center center;
  final String language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final chosen = context.nlSelected;
    if (rich) return _rich(context);
    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      child: _Card(
        line: selected ? chosen.line : context.nl.border,
        fill: selected ? chosen.fill : context.nl.surface,
        onTap: onTap,
        start: NLRadioMark(selected: selected),
        text: center.nameFor(language),
        detail: centerPlace(center),
        waiting: !center.verified,
      ),
    );
  }

  Widget _rich(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final chosen = context.nlSelected;
    final place = centerPlace(center);
    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? chosen.fill : c.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? chosen.line : c.hairline,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const NLIconTile(Icons.local_hospital_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        center.nameFor(language),
                        style: type.label.copyWith(
                          fontSize: 14.5,
                          height: 1.35,
                          color: c.text,
                        ),
                      ),
                      if (place != null) ...[
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: c.muted,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                place,
                                style: type.small.copyWith(
                                  fontSize: 13,
                                  color: c.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (!center.verified)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 14,
                                color: c.warning,
                              ),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  context.tr('Waiting for review'),
                                  style: type.small.copyWith(
                                    fontSize: 12.5,
                                    color: c.warning,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                NLRadioMark(selected: selected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.line,
    required this.fill,
    required this.onTap,
    required this.start,
    required this.text,
    required this.detail,
    required this.waiting,
    this.end,
  });

  final Color line;
  final Color fill;
  final VoidCallback? onTap;
  final Widget start;
  final String text;
  final String? detail;
  final bool waiting;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Material(
      color: fill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        side: BorderSide(color: line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              start,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(text, style: type.label.copyWith(color: c.text)),
                    if (detail case final detail?)
                      Text(detail, style: type.small.copyWith(color: c.muted)),
                    if (waiting)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Row(
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: c.muted,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                context.tr('Waiting for review'),
                                style: type.small.copyWith(
                                  fontSize: 13,
                                  color: c.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (end case final end?) ...[const SizedBox(width: 12), end],
            ],
          ),
        ),
      ),
    );
  }
}
