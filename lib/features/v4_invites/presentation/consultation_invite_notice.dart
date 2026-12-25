import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/new_look/new_look.dart';
import '../../../app/utilities/translation_extension.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/consultation_invite_api.dart';

/// Sign-up or sign-in from a consultation's invitation: who invites and to
/// what. [onHaveAccount] leads to sign-in; leave it out there. A link that no
/// longer works says why and calls [onEnded], so it is dropped.
class ConsultationInviteNotice extends StatefulWidget {
  const ConsultationInviteNotice({
    super.key,
    required this.api,
    required this.token,
    this.onOpen,
    this.onEnded,
    this.onHaveAccount,
  });

  final ConsultationInviteApi api;
  final String token;
  final ValueChanged<ConsultationInvitation>? onOpen;
  final VoidCallback? onEnded;
  final VoidCallback? onHaveAccount;

  @override
  State<ConsultationInviteNotice> createState() =>
      _ConsultationInviteNoticeState();
}

class _ConsultationInviteNoticeState extends State<ConsultationInviteNotice> {
  ConsultationInvitation? _invitation;

  /// The server didn't answer. The link is kept: sign-up sends it anyway.
  bool _unknown = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    ConsultationInvitation? invitation;
    try {
      invitation = await widget.api.invitation(widget.token);
    } on PatientApiException catch (e) {
      if (e.failure == PatientApiFailure.notFound) {
        invitation = ConsultationInvitation(open: false, message: e.message);
      }
    }
    if (!mounted) return;
    setState(() {
      _invitation = invitation;
      _unknown = invitation == null;
    });
    if (invitation == null) return;
    invitation.open ? widget.onOpen?.call(invitation) : widget.onEnded?.call();
  }

  @override
  Widget build(BuildContext context) {
    final invitation = _invitation;
    if (invitation == null && !_unknown) return const SizedBox.shrink();

    if (invitation != null && !invitation.open) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: NLNotice(
          key: const ValueKey('consultation-invite-ended'),
          kind: NLNoticeKind.warning,
          icon: Icons.link_off_rounded,
          text: [
            invitation.message ??
                context.tr('This invitation is not valid any more.'),
            if (widget.onHaveAccount != null)
              context.tr('You can still create an account.'),
          ].join(' '),
        ),
      );
    }

    final c = context.nl;
    final type = context.nlType;
    final name = invitation?.inviterName;
    return Container(
      key: const ValueKey('consultation-invite'),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.infoFill,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.forum_outlined, size: 20, color: c.info),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name == null
                          ? context.tr(
                              'You were invited to give your opinion on a case',
                            )
                          : context
                                .tr('{name} invited you to give your opinion on a case')
                                .replaceAll('{name}', name),
                      style: type.label.copyWith(color: c.text),
                    ),
                    if (invitation?.inviterPlace case final place?)
                      Text(
                        place,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: type.small.copyWith(color: c.muted),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr(
                        widget.onHaveAccount == null
                            ? 'Sign in and the case opens for you to answer.'
                            : 'Create your account and the case opens for you to answer, before your syndicate card is checked.',
                      ),
                      style: type.small.copyWith(color: c.text),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.onHaveAccount case final onHaveAccount?) ...[
            const SizedBox(height: 10),
            NLSecondaryButton(
              key: const ValueKey('consultation-invite-sign-in'),
              label: context.tr('I have an account'),
              icon: Icons.login_rounded,
              height: 44,
              fontSize: 15,
              onPressed: onHaveAccount,
            ),
          ],
        ],
      ),
    );
  }
}
