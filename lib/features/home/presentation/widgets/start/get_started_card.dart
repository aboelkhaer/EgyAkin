import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_email_verification_banner.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_syndicate_card_banner.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../../../exports.dart';

/// What is still to do before a doctor can work: the e-mail, the syndicate
/// card, the first patient. Null from [of] once all of it is done.
class GetStarted {
  const GetStarted({
    required this.emailVerified,
    required this.cardStatus,
    required this.hasPatient,
    this.addsPatients = true,
    this.refusal,
  });

  /// [home] of an account that sees patients; null for the others and once
  /// nothing is left.
  static GetStarted? of(HomeModelResponse home, DoctorModel doctor) {
    if (!isResearchMember(home, doctor: doctor)) return null;
    final start = GetStarted(
      emailVerified: isDoctorEmailVerified(doctor: doctor, homeData: home),
      cardStatus: home.isSyndicateCardRequired,
      refusal: home.syndicateCardRejectionReason,
      hasPatient: (int.tryParse(home.doctorPatientCount ?? '') ?? 0) > 0,
      addsPatients: home.dataAssistant != true && home.limited != true,
    );
    return start.isDone ? null : start;
  }

  final bool emailVerified;
  final String? cardStatus;
  final String? refusal;
  final bool hasPatient;

  /// False for a data assistant and a limited account: two steps only.
  final bool addsPatients;

  bool get cardApproved => isVerifiedUser(cardStatus);
  bool get cardWaiting =>
      cardStatus == VerificationBySyndicateCard.Pending.name;
  bool get cardRefused => !cardApproved && !cardWaiting && refusal != null;
  List<bool> get steps => [
    emailVerified,
    cardApproved,
    if (addsPatients) hasPatient,
  ];
  bool get isDone => steps.every((done) => done);
  int get doneCount => steps.where((done) => done).length;

  /// Nothing of the doctor's on Home yet: the card stands in place of its
  /// zeros and empty lists.
  bool standsAlone(HomeModelResponse home) {
    final data = home.data;
    return addsPatients &&
        !hasPatient &&
        (data?.currentPatients ?? const []).isEmpty &&
        (data?.allPatients ?? const []).isEmpty &&
        (data?.pendingConsultations ?? const []).isEmpty &&
        (data?.pendingOutcomes ?? const []).isEmpty &&
        (data?.followUpDue ?? const []).isEmpty &&
        (home.criticalCases ?? const []).isEmpty;
  }
}

/// What the doctor's patients wait for, in words; null when nothing of the
/// account keeps them closed.
String? patientsWaitFor(BuildContext context) {
  if (!sl.isRegistered<HomeCubit>()) return null;
  final cubit = resolveHomeCubit();
  final start = GetStarted.of(cubit.homeDataModel, cubit.currentDoctorModel);
  if (start == null || (start.emailVerified && start.cardApproved)) return null;
  return context.tr(
    start.emailVerified
        ? 'Your patients open after your syndicate card is approved.'
        : 'Verify your e-mail first. Your patients open after that.',
  );
}

/// The first steps on Home, each with where it stands and its button. It has
/// no close button: it goes when the last step is done.
class GetStartedCard extends StatelessWidget {
  const GetStartedCard({
    super.key,
    required this.start,
    required this.onVerifyEmail,
    required this.onCard,
    required this.onAddPatient,
    this.email,
  });

  final GetStarted start;
  final String? email;
  final VoidCallback onVerifyEmail;
  final VoidCallback onCard;
  final VoidCallback onAddPatient;

  @override
  Widget build(BuildContext context) => NewLookTheme(
    child: Builder(
      builder: (context) {
        final c = context.nl;
        final type = context.nlType;
        final canAdd = start.emailVerified && start.cardApproved;
        // The step to take now has the filled button.
        final next = !start.emailVerified
            ? 1
            : !start.cardApproved && !start.cardWaiting
            ? 2
            : canAdd
            ? 3
            : 0;
        return HomeSurface(
          key: const ValueKey('get-started'),
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const NLIconTile(Icons.flag_outlined, size: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('Get started'),
                          style: type.heading2.copyWith(
                            fontSize: 16,
                            color: c.text,
                          ),
                        ),
                        Text(
                          context
                              .tr('{done} of {all} done')
                              .replaceAll('{done}', '${start.doneCount}')
                              .replaceAll('{all}', '${start.steps.length}'),
                          style: type.small.copyWith(
                            fontSize: 12,
                            color: c.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _ProgressRing(share: start.doneCount / start.steps.length),
                ],
              ),
              const SizedBox(height: 14),
              _Step(
                id: 'email',
                number: 1,
                done: start.emailVerified,
                title: context.tr('Verify your e-mail'),
                text: start.emailVerified
                    ? null
                    : (email ?? '').isEmpty
                    ? context.tr('We send you a code to write here.')
                    : '${context.tr('We send a code to')} \u2066$email\u2069',
                button: context.tr('Verify'),
                icon: Icons.mark_email_read_outlined,
                filled: next == 1,
                onPressed: onVerifyEmail,
              ),
              const SizedBox(height: 6),
              _Step(
                id: 'card',
                number: 2,
                done: start.cardApproved,
                waiting: start.cardWaiting,
                refused: start.cardRefused,
                title: context.tr('Send your syndicate card'),
                text: start.cardApproved
                    ? null
                    : start.cardWaiting
                    ? context.tr(
                        'We are checking your card. It takes up to two days.',
                      )
                    : start.cardRefused
                    ? (start.refusal!.trim().isEmpty
                          ? context.tr(
                              'We could not approve the card you sent. Send a new picture.',
                            )
                          : '${context.tr('We could not approve the card you sent:')} ${start.refusal!.trim()}')
                    : context.tr(
                        'Patients open after we check it, up to two days.',
                      ),
                button: context.tr(
                  start.cardWaiting
                      ? 'See the card'
                      : start.cardRefused
                      ? 'Send a new picture'
                      : 'Send the card',
                ),
                icon: start.cardWaiting
                    ? Icons.visibility_outlined
                    : Icons.upload_rounded,
                filled: next == 2,
                onPressed: onCard,
              ),
              if (start.addsPatients) ...[
                const SizedBox(height: 6),
                _Step(
                  id: 'patient',
                  number: 3,
                  done: start.hasPatient,
                  title: context.tr('Add your first patient'),
                  text: start.hasPatient
                      ? null
                      : context.tr(
                          canAdd
                              ? 'Start with the history. You can stop and come back at any time.'
                              : 'Opens after the first two steps.',
                        ),
                  button: context.tr('Add patient'),
                  icon: Icons.person_add_alt_1_outlined,
                  filled: next == 3,
                  onPressed: canAdd ? onAddPatient : null,
                ),
              ],
            ],
          ),
        );
      },
    ),
  );
}

class _Step extends StatelessWidget {
  const _Step({
    required this.id,
    required this.number,
    required this.done,
    required this.title,
    required this.text,
    required this.button,
    required this.icon,
    required this.filled,
    required this.onPressed,
    this.waiting = false,
    this.refused = false,
  });

  final String id;
  final int number;
  final bool done;
  final bool waiting;
  final bool refused;
  final String title;
  final String? text;
  final String button;
  final IconData icon;
  final bool filled;

  /// Null while an earlier step is open: no button then.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final (mark, color, fill) = done
        ? (Icons.check_rounded, c.success, c.successFill)
        : waiting
        ? (Icons.hourglass_top_rounded, c.warning, c.warningFill)
        : refused
        ? (Icons.priority_high_rounded, c.danger, c.dangerFill)
        : filled
        ? (null, c.onPrimary, c.primary)
        : (null, c.muted, c.segmentTrack);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: type.label.copyWith(
            fontSize: 13.5,
            color: done ? c.muted : c.text,
          ),
        ),
        if (text != null) ...[
          const SizedBox(height: 2),
          Text(
            text!,
            style: type.small.copyWith(
              fontSize: 12,
              height: 1.4,
              color: refused ? c.danger : c.muted,
            ),
          ),
        ],
      ],
    );
    final action = done || onPressed == null
        ? null
        : filled
        ? NLPrimaryButton(
            key: ValueKey('get-started-$id'),
            label: button,
            icon: icon,
            height: 38,
            fontSize: 13,
            arrow: false,
            expand: false,
            onPressed: onPressed,
          )
        : NLSecondaryButton(
            key: ValueKey('get-started-$id'),
            label: button,
            icon: icon,
            height: 38,
            fontSize: 13,
            onPressed: onPressed,
          );
    return Container(
      key: ValueKey('get-started-step-$id'),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: done ? 4 : 12),
      decoration: done
          ? null
          : BoxDecoration(
              color: filled
                  ? c.accent.withValues(alpha: c.isDark ? .08 : .04)
                  : c.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: filled
                    ? c.accent.withValues(alpha: c.isDark ? .22 : .14)
                    : c.hairline.withValues(alpha: .7),
              ),
            ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill,
              gradient: filled && mark == null ? c.primaryGradient : null,
            ),
            child: mark == null
                ? Text(
                    '$number',
                    style: type.label.copyWith(fontSize: 12, color: color),
                  )
                : Icon(
                    mark,
                    size: 15,
                    color: color,
                    semanticLabel: done ? context.tr('Done') : null,
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => action == null
                  ? ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 26),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: words,
                      ),
                    )
                  : box.maxWidth >= 480
                  ? Row(
                      children: [
                        Expanded(child: words),
                        const SizedBox(width: 16),
                        IntrinsicWidth(child: action),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        words,
                        const SizedBox(height: 10),
                        IntrinsicWidth(child: action),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.share});

  final double share;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 44,
        child: HomeEase(
          value: share,
          builder: (context, shown) => Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: shown,
                strokeWidth: 4,
                strokeCap: StrokeCap.round,
                backgroundColor: c.segmentTrack,
                color: c.accent,
              ),
              Center(
                child: FittedBox(
                  child: Text(
                    '${(shown * 100).round()}%',
                    style: context.nlType.label.copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
