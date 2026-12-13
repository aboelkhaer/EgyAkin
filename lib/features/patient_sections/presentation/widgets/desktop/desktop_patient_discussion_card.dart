import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';

/// "Clinical discussion" card: the comment count, the latest comments and a
/// button to the comments page, where comments are written. Loads the same
/// comments the phone preview loads.
class DesktopPatientDiscussionCard extends StatefulWidget {
  const DesktopPatientDiscussionCard({
    super.key,
    required this.patientId,
    required this.onOpen,
  });

  final String patientId;
  final VoidCallback onOpen;

  @override
  State<DesktopPatientDiscussionCard> createState() =>
      _DesktopPatientDiscussionCardState();
}

class _DesktopPatientDiscussionCardState
    extends State<DesktopPatientDiscussionCard> {
  bool _loading = true;
  List<CommentModel> _latest = const [];
  int _total = 0;

  static const int _shown = 3;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await sl<GetPatientCommentsUsecase>().execute(
      widget.patientId,
    );
    if (!mounted) return;
    result.fold((_) => setState(() => _loading = false), (response) {
      final comments = response.data ?? <CommentModel>[];
      setState(() {
        _loading = false;
        _total = comments.length;
        _latest = comments.take(_shown).toList();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr(AppStrings.clinicalDiscussion),
                  style: AppText.cardTitle.copyWith(fontSize: 16, color: t.ink),
                ),
              ),
              if (_total > 0) AppCountBadge(count: _total),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpace.md),
              child: Center(
                child: SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (_latest.isEmpty)
            Text(
              context.tr(AppStrings.noCommentsYet),
              style: AppText.secondary.copyWith(color: t.muted),
            )
          else
            for (final comment in _latest) _CommentRow(comment: comment),
          const SizedBox(height: AppSpace.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton.secondary(
              label: context.tr(
                _total > 0 ? AppStrings.viewAllComments : AppStrings.comments,
              ),
              icon: Icons.mode_comment_outlined,
              size: AppButtonSize.small,
              onPressed: widget.onOpen,
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentRow extends StatelessWidget {
  const _CommentRow({required this.comment});

  final CommentModel comment;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final name = doctorDisplayName(comment.doctor);
    final when = desktopTimeAgo(context, comment.updatedAt);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [name, when].where((s) => s.trim().isNotEmpty).join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption.copyWith(
              color: t.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            (comment.content ?? '').trim(),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppText.secondary.copyWith(color: t.ink),
          ),
        ],
      ),
    );
  }
}
