import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/counted_text.dart';

import '../../../../exports.dart';

/// Phone: the page's name, whose file it is and how many comments there are.
class PatientCommentsHeader extends StatelessWidget {
  const PatientCommentsHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.patientNameTooltip,
    required this.commentCount,
    required this.onBack,
    this.onPatientNameTap,
  });

  final String title;
  final String subtitle;
  final String? patientNameTooltip;
  final int commentCount;
  final VoidCallback onBack;

  /// Opens the patient's file.
  final VoidCallback? onPatientNameTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final open = subtitle.trim().isEmpty ? null : onPatientNameTap;
    final name = NLOwnText(
      subtitle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: type.small.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: open == null ? c.panelMuted : c.panelText,
      ),
    );
    return NLWineHeader(
      title: title,
      onBack: onBack,
      titleWidget: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          PageFromLine(
            name: title,
            color: c.panelMuted,
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.label.copyWith(
                  fontSize: 18,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: c.panelText,
                ),
              ),
            ),
          ),
          if (open == null)
            name
          else
            Tooltip(
              message: patientNameTooltip ?? subtitle,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: open,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.person_outline_rounded,
                          size: 16,
                          color: c.panelAccent,
                        ),
                        const SizedBox(width: 4),
                        Flexible(child: name),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: c.panelAccent,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      actions: [
        if (commentCount > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: nlWineGlass(radius: NewLookMetrics.pillRadius),
            child: Text(
              context.trCount('{n} comments', commentCount),
              style: type.small.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.panelText,
              ),
            ),
          ),
      ],
    );
  }
}
