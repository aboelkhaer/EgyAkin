import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../data/case_team_api.dart';
import 'case_requests_page.dart';

/// In Patients: a colleague waits for the doctor's answer about a case.
/// Nothing at all when nobody does, or when the server can't be asked.
class CaseRequestsNotice extends StatefulWidget {
  const CaseRequestsNotice({
    super.key,
    this.api,
    this.open = openCaseRequests,
    this.padding = EdgeInsets.zero,
  });

  final CaseTeamApi? api;
  final Future<void> Function(BuildContext context) open;
  final EdgeInsetsGeometry padding;

  @override
  State<CaseRequestsNotice> createState() => _CaseRequestsNoticeState();
}

class _CaseRequestsNoticeState extends State<CaseRequestsNotice> {
  int _waiting = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final api =
        widget.api ??
        (sl.isRegistered<CaseTeamApi>() ? sl<CaseTeamApi>() : null);
    if (api == null) return;
    try {
      final waiting = (await api.requests()).waiting.length;
      if (mounted) setState(() => _waiting = waiting);
    } catch (_) {
      // The notification says it too.
    }
  }

  Future<void> _open() async {
    await widget.open(context);
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_waiting == 0) return const SizedBox.shrink();
    return Padding(
      padding: widget.padding,
      child: NewLookTheme(
        child: Builder(
          builder: (context) {
            final c = context.nl;
            return Material(
              color: c.infoFill,
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
              child: InkWell(
                key: const ValueKey('case-requests-notice'),
                borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                onTap: _open,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.group_add_outlined, size: 20, color: c.info),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _waiting == 1
                              ? context.tr(
                                  'A colleague waits for your answer about a case',
                                )
                              : context
                                    .tr(
                                      '{n} requests about cases wait for your answer',
                                    )
                                    .replaceAll('{n}', '$_waiting'),
                          style: context.nlType.small.copyWith(color: c.text),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.chevron_left_rounded
                            : Icons.chevron_right_rounded,
                        color: c.info,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
