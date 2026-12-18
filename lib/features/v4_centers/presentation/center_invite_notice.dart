import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../../v4_patient_api/patient_api_models.dart' as v4;
import '../data/centers_api.dart';

/// Sign-up from a center invite (spec 2.16): the center shown filled and
/// locked, with "Invited by …". An expired invite says so and calls
/// [onExpired] so the token is dropped. Any other failure keeps the token
/// and shows a plain line; the server checks it at sign-up anyway.
class CenterInviteNotice extends StatefulWidget {
  const CenterInviteNotice({
    super.key,
    required this.api,
    required this.token,
    this.onExpired,
  });

  final CentersApi api;
  final String token;
  final VoidCallback? onExpired;

  @override
  State<CenterInviteNotice> createState() => _CenterInviteNoticeState();
}

enum _InviteLoad { loading, ready, expired, unknown }

class _CenterInviteNoticeState extends State<CenterInviteNotice> {
  _InviteLoad _load = _InviteLoad.loading;
  v4.CenterInvite? _invite;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  Future<void> _resolve() async {
    try {
      final invite = await widget.api.centerInvite(widget.token);
      if (!mounted) return;
      final expired =
          invite.expired ||
          (invite.expiresAt != null &&
              invite.expiresAt!.isBefore(DateTime.now()));
      setState(() {
        _invite = invite;
        _load = expired ? _InviteLoad.expired : _InviteLoad.ready;
      });
      if (expired) widget.onExpired?.call();
    } on PatientApiException catch (e) {
      if (!mounted) return;
      final expired = e.failure == PatientApiFailure.notFound;
      setState(
        () => _load = expired ? _InviteLoad.expired : _InviteLoad.unknown,
      );
      if (expired) widget.onExpired?.call();
    } catch (_) {
      if (mounted) setState(() => _load = _InviteLoad.unknown);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    switch (_load) {
      case _InviteLoad.loading:
        return const SizedBox(height: 0, key: ValueKey('center-invite-loading'));
      case _InviteLoad.expired:
        return NLNotice(
          key: const ValueKey('center-invite-expired'),
          kind: NLNoticeKind.warning,
          icon: Icons.link_off_rounded,
          text: context.tr(
            'This invite has expired. Ask the center lead for a new link.',
          ),
        );
      case _InviteLoad.unknown:
        return NLNotice(
          key: const ValueKey('center-invite-generic'),
          kind: NLNoticeKind.info,
          icon: Icons.apartment_rounded,
          text: context.tr('You are joining a center from an invite.'),
        );
      case _InviteLoad.ready:
        final invite = _invite!;
        final center = invite.center;
        return Container(
          key: const ValueKey('center-invite'),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.infoFill,
            borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr('Center'),
                style: type.small.copyWith(color: c.muted),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.apartment_rounded, size: 18, color: c.info),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      center?.nameFor(lang) ??
                          context.tr('You are joining a center from an invite.'),
                      style: type.label.copyWith(color: c.text),
                    ),
                  ),
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: c.muted,
                    semanticLabel: context.tr('Set by the invite'),
                  ),
                ],
              ),
              if (invite.invitedBy != null) ...[
                const SizedBox(height: 6),
                Text(
                  context
                      .tr('Invited by {name}')
                      .replaceAll('{name}', invite.invitedBy!),
                  style: type.small.copyWith(color: c.info),
                ),
              ],
            ],
          ),
        );
    }
  }
}
