import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_api.dart';
import 'package:egy_akin/features/v4_centers/presentation/widgets/choice_row.dart';

/// The owner picks a member and hands the group over. Answers the new owner,
/// or null when nothing changed.
Future<DoctorModel?> showHandOverGroupSheet(
  BuildContext context, {
  required GroupModel group,
  CommunityApi? api,
}) => showCentersSheet<DoctorModel>(
  context,
  builder: (_) => HandOverGroupSheet(
    group: group,
    api: api ?? sl<CommunityApi>(),
  ),
);

class HandOverGroupSheet extends StatefulWidget {
  const HandOverGroupSheet({super.key, required this.group, required this.api});

  final GroupModel group;
  final CommunityApi api;

  @override
  State<HandOverGroupSheet> createState() => _HandOverGroupSheetState();
}

class _HandOverGroupSheetState extends State<HandOverGroupSheet> {
  List<DoctorModel>? _members;
  DoctorModel? _picked;
  Object? _problem;
  bool _saving = false;
  Timer? _typing;
  int _request = 0;

  String get _groupId => '${widget.group.id}';

  @override
  void initState() {
    super.initState();
    _load('');
  }

  @override
  void dispose() {
    _typing?.cancel();
    super.dispose();
  }

  Future<void> _load(String query) async {
    final request = ++_request;
    try {
      final members = await widget.api.members(_groupId, query: query);
      if (!mounted || request != _request) return;
      final owner = widget.group.ownerId ?? widget.group.owner?.id;
      setState(() {
        _members = [
          for (final member in members)
            if (member.id != owner) member,
        ];
        _problem = null;
      });
    } catch (e) {
      if (!mounted || request != _request) return;
      setState(() => _problem = e);
    }
  }

  void _search(String typed) {
    _typing?.cancel();
    _typing = Timer(
      const Duration(milliseconds: 350),
      () => _load(typed.trim()),
    );
  }

  Future<void> _handOver() async {
    final picked = _picked;
    if (picked == null || _saving) return;
    final name = doctorDisplayName(picked);
    final sure = await askNLQuestion(
      context,
      title: context
          .tr('Hand the group over to {name}?')
          .replaceAll('{name}', name),
      message: context.tr(
        'They become the owner now and get a notice. You stay a member, and only they can give it back.',
      ),
      yes: context.tr('Hand over'),
      yesIcon: Icons.swap_horiz_rounded,
      no: context.tr(AppStrings.cancel),
    );
    if (!sure || !mounted) return;
    setState(() => _saving = true);
    try {
      await widget.api.handOverGroup(_groupId, '${picked.id}');
      if (mounted) Navigator.of(context).pop(picked);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _problem = e;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final members = _members;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              context.tr('Hand over to a member'),
              style: type.heading2.copyWith(color: c.text),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr(
              'The new owner can change the group, invite doctors and delete it.',
            ),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 14),
          NLTextField(
            label: context.tr('Search the members'),
            key: const ValueKey('hand-over-search'),
            textInputAction: TextInputAction.search,
            onChanged: _search,
          ),
          const SizedBox(height: 12),
          Flexible(
            child: members == null
                ? (_problem == null
                      ? const NLSkeleton(
                          kind: NLSkeletonKind.people,
                          count: 3,
                          padding: EdgeInsets.zero,
                        )
                      : const SizedBox.shrink())
                : members.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      context.tr('No other member found.'),
                      style: type.small.copyWith(color: c.muted),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: members.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, i) => ChoiceRow(
                      key: ValueKey('new-owner-${members[i].id}'),
                      title: doctorDisplayName(members[i]),
                      selected: _picked?.id == members[i].id,
                      onTap: _saving
                          ? null
                          : () => setState(() => _picked = members[i]),
                    ),
                  ),
          ),
          if (_problem case final problem?) ...[
            const SizedBox(height: 10),
            Text(
              centersErrorText(context, problem),
              style: type.small.copyWith(color: c.danger),
            ),
          ],
          const SizedBox(height: 14),
          NLPrimaryButton(
            key: const ValueKey('hand-over'),
            label: context.tr('Hand over'),
            icon: Icons.swap_horiz_rounded,
            arrow: false,
            height: 50,
            loading: _saving,
            onPressed: _picked == null || _saving ? null : _handOver,
          ),
        ],
      ),
    );
  }
}
