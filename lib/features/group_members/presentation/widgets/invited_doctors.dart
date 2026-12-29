import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_api.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart'
    show HomeSurface;
import 'package:egy_akin/features/v4_centers/presentation/widgets/choice_row.dart';

/// The doctors the owner invited who did not answer yet, each with Cancel.
/// Draws nothing when there is none, and for anyone but the owner.
class InvitedDoctors extends StatefulWidget {
  const InvitedDoctors({
    super.key,
    required this.groupId,
    required this.onOpen,
    this.api,
    this.padding = EdgeInsets.zero,
    this.raised = false,
  });

  final String groupId;
  final ValueChanged<DoctorModel> onOpen;
  final CommunityApi? api;

  /// Kept only while the list is drawn.
  final EdgeInsetsGeometry padding;

  /// Drawn as a card, for the phone's members sheet.
  final bool raised;

  @override
  State<InvitedDoctors> createState() => _InvitedDoctorsState();
}

class _InvitedDoctorsState extends State<InvitedDoctors> {
  List<DoctorModel> _invited = const [];
  int? _cancelling;

  CommunityApi? get _api =>
      widget.api ??
      (sl.isRegistered<CommunityApi>() ? sl<CommunityApi>() : null);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final invited = await _api?.invited(widget.groupId);
      if (mounted && invited != null) setState(() => _invited = invited);
    } catch (_) {
      // The members above are still right; the list comes with the next visit.
    }
  }

  Future<void> _cancel(DoctorModel doctor) async {
    if (_cancelling != null) return;
    setState(() => _cancelling = doctor.id);
    try {
      await _api?.cancelInvitation(widget.groupId, '${doctor.id}');
      if (!mounted) return;
      setState(
        () => _invited = [
          for (final other in _invited)
            if (other.id != doctor.id) other,
        ],
      );
      customSnackBar(
        context: context,
        message: context.tr('The invitation was cancelled.'),
      );
    } catch (e) {
      if (!mounted) return;
      customSnackBar(context: context, message: centersErrorText(context, e));
    } finally {
      if (mounted) setState(() => _cancelling = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_invited.isEmpty) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    if (widget.raised) {
      return Padding(
        padding: widget.padding,
        child: Column(
          key: const ValueKey('invited-doctors'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: c.info.withValues(alpha: c.isDark ? .18 : .1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.mail_outline_rounded,
                    size: 15,
                    color: c.info,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '${context.tr('Invited')} · ${_invited.length}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.label.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            HomeSurface(
              radius: 18,
              child: Column(
                children: [
                  for (final (i, doctor) in _invited.indexed) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        thickness: 1,
                        indent: 12,
                        endIndent: 12,
                        color: c.hairline.withValues(alpha: .8),
                      ),
                    InkWell(
                      onTap: () => widget.onOpen(doctor),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppDoctorName(doctor: doctor),
                            const SizedBox(height: 10),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: AppButton.secondary(
                                key: ValueKey('cancel-invitation-${doctor.id}'),
                                label: context.tr('Cancel invitation'),
                                icon: Icons.close_rounded,
                                size: AppButtonSize.small,
                                isLoading: _cancelling == doctor.id,
                                onPressed: () => _cancel(doctor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: widget.padding,
      child: Column(
        key: const ValueKey('invited-doctors'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 4),
            child: Text(
              '${context.tr('Invited')} · ${_invited.length}',
              style: type.label.copyWith(color: c.muted),
            ),
          ),
          for (final doctor in _invited)
            InkWell(
              onTap: () => widget.onOpen(doctor),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(child: AppDoctorName(doctor: doctor)),
                    const SizedBox(width: 8),
                    AppButton.secondary(
                      key: ValueKey('cancel-invitation-${doctor.id}'),
                      label: context.tr('Cancel invitation'),
                      icon: Icons.close_rounded,
                      size: AppButtonSize.small,
                      isLoading: _cancelling == doctor.id,
                      onPressed: () => _cancel(doctor),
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
