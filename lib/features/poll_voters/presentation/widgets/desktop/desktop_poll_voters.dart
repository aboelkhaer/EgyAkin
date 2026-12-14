import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/poll_voters/presentation/cubit/poll_voters_state.dart';

/// Desktop list of who voted for a poll option, shown in a dialog.
class DesktopPollVoters extends StatelessWidget {
  const DesktopPollVoters({
    super.key,
    required this.state,
    required this.onOpen,
    required this.onRetry,
  });

  static const double dialogWidth = 420;

  final PollVotersState state;
  final ValueChanged<DoctorModel> onOpen;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppOverlayHeader(title: context.tr(AppStrings.voters)),
        Flexible(
          child: state.maybeWhen(
            orElse: () => const Padding(
              padding: EdgeInsets.all(AppSpace.xxl),
              child: Center(
                heightFactor: 1,
                child: CircularProgressIndicator(),
              ),
            ),
            error: (message) => AppEmptyState(
              message: message,
              actionLabel: context.tr(AppStrings.tryAgain),
              onAction: onRetry,
            ),
            loaded: (response, _, __, ___, ____) {
              final voters = response.data ?? const <DoctorModel>[];
              if (voters.isEmpty) {
                return AppEmptyState(
                  message: context.tr(AppStrings.nobodyHasVotedForThisOption),
                );
              }
              return ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                itemCount: voters.length,
                itemBuilder: (context, index) => InkWell(
                  onTap: () => onOpen(voters[index]),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Expanded(child: AppDoctorName(doctor: voters[index])),
                        Icon(
                          // Mirrors itself in Arabic.
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: t.muted,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
