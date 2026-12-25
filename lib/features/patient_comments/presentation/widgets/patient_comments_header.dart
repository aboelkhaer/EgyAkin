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
        fontWeight: FontWeight.w600,
        color: open == null ? c.muted : c.accent,
      ),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: c.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(bottom: BorderSide(color: c.hairline)),
        ),
        padding: EdgeInsetsDirectional.fromSTEB(
          4,
          MediaQuery.paddingOf(context).top + 6,
          16,
          8,
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: onBack,
              icon: Icon(Icons.arrow_back_rounded, size: 22, color: c.text),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageFromLine(
                    name: title,
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.heading2.copyWith(color: c.text),
                      ),
                    ),
                  ),
                  if (open == null)
                    name
                  else
                    Tooltip(
                      message: patientNameTooltip ?? subtitle,
                      child: InkWell(
                        onTap: open,
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.person_outline_rounded,
                                size: 16,
                                color: c.accent,
                              ),
                              const SizedBox(width: 4),
                              Flexible(child: name),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                                color: c.accent,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (commentCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: c.segmentTrack,
                  borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
                ),
                child: Text(
                  context.trCount('{n} comments', commentCount),
                  style: type.small.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.text,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
