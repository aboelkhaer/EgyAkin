import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_doctor_profile/presentation/widgets/profile_parts.dart';
import '../data/case_team_api.dart';

/// Finds doctors by name, phone or e-mail.
typedef FindColleagues = Future<List<CaseColleague>> Function(String text);

/// The search the consultations use: only doctors whose card is checked.
Future<List<CaseColleague>> findColleagues(String text) async {
  final result = await sl<GetConsultationSearchUsecase>().execute(
    GetConsultationSearchUsecaseInput(searchContent: text),
  );
  return result.fold(
    (failure) => throw failure,
    (found) => [
      for (final d in found.data ?? const [])
        if (d.id != null && d.isInvited != true)
          CaseColleague(
            id: '${d.id}',
            name: '${d.firstName ?? ''} ${d.lastName ?? ''}'.trim(),
            image: d.image,
            specialty: d.specialty,
            workplace: d.workingplace,
          ),
    ],
  );
}

/// Picks one doctor. [about] says what the choice does; [without] are the
/// doctors it makes no sense to pick (already on the team). Null when closed.
Future<CaseColleague?> pickColleague(
  BuildContext context, {
  required String title,
  required String about,
  required String action,
  required IconData actionIcon,
  Set<String> without = const {},
  FindColleagues find = findColleagues,
}) => showCentersSheet<CaseColleague>(
  context,
  titleBesideClose: true,
  builder: (_) => _PickColleague(
    title: title,
    about: about,
    action: action,
    actionIcon: actionIcon,
    without: without,
    find: find,
  ),
);

class _PickColleague extends StatefulWidget {
  const _PickColleague({
    required this.title,
    required this.about,
    required this.action,
    required this.actionIcon,
    required this.without,
    required this.find,
  });

  final String title;
  final String about;
  final String action;
  final IconData actionIcon;
  final Set<String> without;
  final FindColleagues find;

  @override
  State<_PickColleague> createState() => _PickColleagueState();
}

class _PickColleagueState extends State<_PickColleague> {
  static const _debounce = Duration(milliseconds: 400);

  Timer? _timer;
  int _asked = 0;
  String _text = '';
  bool _searching = false;
  bool _failed = false;
  List<CaseColleague>? _found;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _type(String value) {
    _text = value.trim();
    _timer?.cancel();
    _asked++;
    if (_text.length < 2) {
      setState(() {
        _found = null;
        _searching = _failed = false;
      });
      return;
    }
    setState(() => _searching = true);
    _timer = Timer(_debounce, _search);
  }

  Future<void> _search() async {
    final asked = ++_asked;
    setState(() {
      _searching = true;
      _failed = false;
    });
    List<CaseColleague>? found;
    try {
      found = await widget.find(_text);
    } catch (_) {
      // Shown below with a retry.
    }
    if (!mounted || asked != _asked) return;
    setState(() {
      _searching = false;
      _failed = found == null;
      _found = [
        for (final d in found ?? const <CaseColleague>[])
          if (!widget.without.contains(d.id) && d.name.isNotEmpty) d,
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final found = _found;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              end: NLSheetSpace.close(context),
            ),
            child: Text(
              context.tr(widget.title),
              style: type.heading2.copyWith(fontSize: 18, color: c.text),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr(widget.about),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 14),
          NLTextField(
            key: const ValueKey('colleague-search'),
            label: context.tr('Doctor’s name, phone or e-mail'),
            autofocus: true,
            enableSuggestions: false,
            textInputAction: TextInputAction.search,
            onChanged: _type,
          ),
          const SizedBox(height: 10),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_searching)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    )
                  else if (_failed) ...[
                    NLNotice(
                      text: context.tr("Couldn't load. Try again."),
                      icon: Icons.warning_amber_rounded,
                    ),
                    const SizedBox(height: 10),
                    NLSecondaryButton(
                      key: const ValueKey('colleague-retry'),
                      label: context.tr(AppStrings.tryAgain),
                      icon: Icons.refresh_rounded,
                      height: 44,
                      onPressed: _search,
                    ),
                  ] else if (found != null && found.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        context.tr(
                          'No doctor found. Only doctors whose syndicate card is checked show here.',
                        ),
                        key: const ValueKey('colleague-none'),
                        style: type.small.copyWith(color: c.muted),
                      ),
                    )
                  else
                    for (final d in found ?? const <CaseColleague>[])
                      _ColleagueRow(
                        colleague: d,
                        action: context.tr(widget.action),
                        icon: widget.actionIcon,
                        onPick: () => Navigator.of(context).pop(d),
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColleagueRow extends StatelessWidget {
  const _ColleagueRow({
    required this.colleague,
    required this.action,
    required this.icon,
    required this.onPick,
  });

  final CaseColleague colleague;
  final String action;
  final IconData icon;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ProfileAvatar(name: colleague.name, image: colleague.image, size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  colleague.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.label.copyWith(color: c.text),
                ),
                if (colleague.detail.isNotEmpty)
                  Text(
                    colleague.detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.small.copyWith(color: c.muted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IntrinsicWidth(
            child: NLSecondaryButton(
              key: ValueKey('colleague-pick-${colleague.id}'),
              label: action,
              icon: icon,
              height: NewLookMetrics.denseButtonHeight,
              fontSize: 14,
              onPressed: onPick,
            ),
          ),
        ],
      ),
    );
  }
}
