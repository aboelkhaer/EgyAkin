import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../../v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show PatientPanel, panelGlass;
import 'consult_look.dart';

class SendConsultationBottomCta extends StatelessWidget {
  final bool isDark;
  final int selectedCount;
  final String label;
  final String readyTitle;
  final VoidCallback onPressed;

  const SendConsultationBottomCta({
    super.key,
    required this.isDark,
    required this.selectedCount,
    required this.label,
    required this.readyTitle,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final c = consultColors(isDark);
    final type = context.nlType;
    final hasSelection = selectedCount > 0;
    final radius = BorderRadius.circular(22);
    final ink = hasSelection ? c.paperText : c.panelMuted;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : c.primary).withValues(
                  alpha: isDark ? .4 : .25,
                ),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: PatientPanel(
            borderRadius: radius,
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 10, 10),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: hasSelection
                      ? BoxDecoration(
                          color: c.paper,
                          borderRadius: BorderRadius.circular(13),
                        )
                      : panelGlass(radius: 13),
                  child: hasSelection
                      ? Text(
                          '$selectedCount',
                          style: type.label.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: c.paperText,
                          ),
                        )
                      : Icon(
                          Icons.groups_2_outlined,
                          size: 21,
                          color: c.panelText,
                        ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        hasSelection
                            ? readyTitle
                            : context.tr(AppStrings.selectDoctors),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.label.copyWith(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: c.panelText,
                        ),
                      ),
                      Text(
                        hasSelection
                            ? context.trCount(
                                '{n} doctors chosen',
                                selectedCount,
                              )
                            : context.tr(AppStrings.chooseAtLeastOneDoctor),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: type.small.copyWith(
                          fontSize: 12,
                          color: c.panelMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: hasSelection
                      ? c.paper
                      : Colors.white.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(15),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: hasSelection ? onPressed : null,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        14,
                        8,
                        8,
                        8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            style: type.button.copyWith(
                              fontSize: 14.5,
                              color: ink,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: hasSelection ? c.primaryGradient : null,
                              color: hasSelection
                                  ? null
                                  : Colors.white.withValues(alpha: .08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              size: 17,
                              color: hasSelection ? c.onPrimary : ink,
                              textDirection: Directionality.of(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
