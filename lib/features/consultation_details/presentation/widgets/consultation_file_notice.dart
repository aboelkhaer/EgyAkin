import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/consultation_details/data/models/get_consultation_details_model_response.dart';

/// After a consultation is closed: until when the patient's file still opens
/// for the doctor who was asked, or that it no longer does. Nothing while the
/// doctor may open the file for another reason.
class ConsultationFileNotice extends StatelessWidget {
  const ConsultationFileNotice({super.key, required this.details});

  final GetConsultationDetailsModelResponse details;

  @override
  Widget build(BuildContext context) {
    final until = DateTime.tryParse(details.fileOpenUntil ?? '');
    final closed = details.fileOpen == false;
    if (!closed && until == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NewLookTheme(
        child: NLNotice(
          key: const ValueKey('consultation-file-notice'),
          kind: NLNoticeKind.info,
          icon: closed ? Icons.lock_outline_rounded : Icons.lock_clock_outlined,
          text: closed
              ? context.tr(
                  "This consultation is closed, so the patient's file no longer opens. What was written here stays.",
                )
              : context
                    .tr(
                      "This consultation is closed. You can open the patient's file until {date}.",
                    )
                    .replaceAll('{date}', context.nlDates().format(until!)),
        ),
      ),
    );
  }
}
