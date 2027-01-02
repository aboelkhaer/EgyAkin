import 'package:egy_akin/app/network/page_reads.dart';
import 'package:egy_akin/app/shared/widgets/photo_or_letters.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_patient_file/domain/patient_overview.dart';
import '../data/case_team_api.dart';
import 'ask_for_case.dart';
import 'case_requests_page.dart';
import 'case_team_texts.dart';
import 'pick_colleague_sheet.dart';

/// Asks whom to invite to work on [file].
Future<CaseColleague?> pickCaseColleague(
  BuildContext context,
  PatientOverview file, {
  required String myId,
  FindColleagues find = findColleagues,
}) => pickColleague(
  context,
  title: 'Add a colleague to this case',
  about:
      'They join when they accept. Then they see the patient’s file, write in it and read the case chat. Only you submit the case.',
  action: 'Invite',
  actionIcon: Icons.person_add_alt_rounded,
  without: {for (final m in file.careTeam) m.id, myId},
  find: find,
);

/// The doctors of a case in its Care team card. Its doctor adds a colleague,
/// hands the case over or takes someone off; a colleague may leave. When the
/// case has no doctor, a colleague asks for it here.
class CareTeamMembers extends StatefulWidget {
  const CareTeamMembers({
    super.key,
    required this.api,
    required this.overview,
    required this.myId,
    required this.onChanged,
    required this.onLeft,
    this.find = findColleagues,
    this.openRequests = openCaseRequests,
  });

  final CaseTeamApi api;
  final PatientOverview overview;

  /// The signed-in doctor's id.
  final String myId;

  /// The team changed: the file is read again.
  final VoidCallback onChanged;

  /// The doctor left the team, so the file is closed to them now.
  final VoidCallback onLeft;
  final FindColleagues find;
  final Future<void> Function(BuildContext context) openRequests;

  @override
  State<CareTeamMembers> createState() => _CareTeamMembersState();
}

class _CareTeamMembersState extends State<CareTeamMembers>
    with StopsPageReads<CareTeamMembers> {
  List<TeamRequest> _waiting = const [];
  bool _busy = false;

  PatientOverview get _file => widget.overview;

  @override
  void initState() {
    super.initState();
    unawaited(_loadWaiting());
  }

  Future<void> _loadWaiting() async {
    if (!_file.canManageTeam) return;
    try {
      final waiting = await reading(() => widget.api.about(_file.id));
      if (mounted) setState(() => _waiting = waiting);
    } catch (_) {
      // Only an extra line of the card.
    }
  }

  Future<bool> _do(Future<String?> Function() send) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      final said = await send();
      if (mounted && said != null && said.isNotEmpty) {
        customSnackBar(context: context, message: said);
      }
      return true;
    } catch (e) {
      if (mounted) {
        customSnackBar(context: context, message: caseTeamError(context, e));
      }
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add() async {
    final colleague = await pickCaseColleague(
      context,
      _file,
      myId: widget.myId,
      find: widget.find,
    );
    if (colleague == null) return;
    await _do(
      () => widget.api.offer(
        _file.id,
        kind: TeamRequestKind.invite,
        colleagueId: colleague.id,
      ),
    );
    await _loadWaiting();
  }

  Future<void> _handOver() async {
    final colleague = await pickColleague(
      context,
      title: 'Hand the case to a colleague',
      about: 'They become the case’s doctor and you stay on its team.',
      action: 'Choose',
      actionIcon: Icons.check_rounded,
      without: {
        for (final m in _file.careTeam)
          if (m.isOwner || m.isAssistant) m.id,
        widget.myId,
      },
      find: widget.find,
    );
    if (colleague == null || !mounted) return;
    final onTeam = _file.careTeam.any((m) => m.id == colleague.id);
    final sure = await askNLQuestion(
      context,
      title: caseTeamText(context, 'Hand the case to {name}?', colleague.name),
      message: context.tr(
        onTeam
            ? 'They are on the team already, so the case becomes theirs at once. Only they can give it back.'
            : 'The case becomes theirs when they accept. After that only they can give it back.',
      ),
      icon: Icons.swap_horiz_rounded,
      yes: context.tr('Hand the case over'),
      yesIcon: Icons.swap_horiz_rounded,
      no: context.tr(AppStrings.cancel),
    );
    if (!sure) return;
    final sent = await _do(
      () => widget.api.offer(
        _file.id,
        kind: TeamRequestKind.handover,
        colleagueId: colleague.id,
      ),
    );
    if (sent && onTeam) {
      widget.onChanged();
    } else {
      await _loadWaiting();
    }
  }

  Future<void> _remove(CareMember member) async {
    final leaving = member.id == widget.myId;
    final sure = await askNLQuestion(
      context,
      title: leaving
          ? context.tr('Leave the team of this case?')
          : caseTeamText(
              context,
              'Take {name} off the team of this case?',
              member.name,
            ),
      message: context.tr(
        leaving
            ? 'You will not see the patient’s file any more. What you wrote stays, with your name.'
            : 'They will not see the patient’s file any more. What they wrote stays, with their name.',
      ),
      yes: context.tr(leaving ? 'Leave the team' : 'Take off the team'),
      yesIcon: leaving ? Icons.logout_rounded : Icons.person_remove_outlined,
      no: context.tr(AppStrings.cancel),
      destructive: true,
    );
    if (!sure) return;
    final done = await _do(() async {
      await widget.api.remove(_file.id, member.id);
      return null;
    });
    if (done) leaving ? widget.onLeft() : widget.onChanged();
  }

  Future<void> _cancel(TeamRequest r) async {
    await _do(() => widget.api.cancel(r.id));
    await _loadWaiting();
  }

  Future<void> _answer() async {
    await widget.openRequests(context);
    if (!mounted) return;
    widget.onChanged();
    await _loadWaiting();
  }

  @override
  Widget build(BuildContext context) {
    final me = _file.careTeam
        .where((m) => m.id == widget.myId && !m.isOwner)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final m in _file.careTeam) _member(context, m),
        for (final r in _waiting) _request(context, r),
        if (!_file.hasDoctor && !_file.canManageTeam) ...[
          const SizedBox(height: 6),
          AskForCase(
            patientId: _file.id,
            hasDoctor: false,
            asked: _file.hasAsked,
            api: widget.api,
          ),
          const SizedBox(height: 6),
        ],
        if (_file.canManageTeam)
          Wrap(
            spacing: 16,
            children: [
              NLLink(
                key: const ValueKey('care-team-add'),
                icon: Icons.person_add_alt_rounded,
                label: context.tr('Add a colleague'),
                onTap: () => unawaited(_add()),
              ),
              if (_file.isOwner)
                NLLink(
                  key: const ValueKey('care-team-hand-over'),
                  icon: Icons.swap_horiz_rounded,
                  label: context.tr('Hand the case over'),
                  onTap: () => unawaited(_handOver()),
                ),
            ],
          ),
        if (me != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: NLLink(
              key: const ValueKey('care-team-leave'),
              icon: Icons.logout_rounded,
              label: context.tr('Leave the team'),
              color: context.nl.danger,
              onTap: () => unawaited(_remove(me)),
            ),
          ),
      ],
    );
  }

  Widget _line(
    BuildContext context, {
    required Widget leading,
    required String label,
    required String detail,
    Widget? end,
    Key? key,
  }) {
    final c = context.nl;
    final type = context.nlType;
    return ConstrainedBox(
      key: key,
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: type.small.copyWith(
                      color: c.text,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    detail,
                    style: type.small.copyWith(fontSize: 12, color: c.muted),
                  ),
                ],
              ),
            ),
            ?end,
          ],
        ),
      ),
    );
  }

  Widget _member(BuildContext context, CareMember m) {
    final c = context.nl;
    return _line(
      context,
      leading: PhotoOrLetters(
        image: m.image,
        size: 32,
        letters: CircleAvatar(
          radius: 16,
          backgroundColor: c.primary,
          child: Text(
            m.name.isEmpty ? '?' : m.name.characters.first.toUpperCase(),
            style: context.nlType.label.copyWith(
              fontSize: 13,
              color: c.onPrimary,
            ),
          ),
        ),
      ),
      label: m.id == widget.myId
          ? '${m.name} (${context.tr('You')})'
          : m.name,
      detail: context.tr(careRole(m)),
      end: _file.canManageTeam && !m.isOwner && m.id != widget.myId
          ? IconButton(
              key: ValueKey('care-team-remove-${m.id}'),
              tooltip: context.tr('Take off the team'),
              icon: Icon(
                Icons.person_remove_outlined,
                size: 20,
                color: c.danger,
              ),
              onPressed: _busy ? null : () => unawaited(_remove(m)),
            )
          : null,
    );
  }

  Widget _request(BuildContext context, TeamRequest r) {
    final c = context.nl;
    final mine = r.from?.id == widget.myId;
    final asks =
        r.kind == TeamRequestKind.ask || r.kind == TeamRequestKind.takeover;
    return _line(
      context,
      key: ValueKey('care-team-request-${r.id}'),
      leading: SizedBox(
        width: 32,
        child: Icon(Icons.hourglass_top_rounded, size: 20, color: c.info),
      ),
      label: (asks ? r.from : r.to)?.name ?? '',
      detail: context.tr(switch (r.kind) {
        TeamRequestKind.invite => 'Invited, not answered yet',
        TeamRequestKind.handover =>
          'The case becomes theirs when they accept',
        TeamRequestKind.ask => 'Asks to join the team',
        TeamRequestKind.takeover => 'Asks to follow the case',
      }),
      end: asks && _file.isOwner
          ? NLLink(
              key: ValueKey('care-team-answer-${r.id}'),
              icon: Icons.reply_rounded,
              label: context.tr('Answer'),
              onTap: () => unawaited(_answer()),
            )
          : mine
          ? IconButton(
              key: ValueKey('care-team-cancel-${r.id}'),
              tooltip: context.tr('Take the request back'),
              icon: Icon(Icons.undo_rounded, size: 20, color: c.muted),
              onPressed: _busy ? null : () => unawaited(_cancel(r)),
            )
          : null,
    );
  }
}

/// The member's part in the case, as an English text to translate.
String careRole(CareMember m) => m.isOwner
    ? 'Owner'
    : m.isAssistant
    ? 'Data assistant'
    : 'Contributor';
