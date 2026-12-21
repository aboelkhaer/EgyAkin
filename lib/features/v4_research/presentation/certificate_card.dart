import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:intl/intl.dart' as intl;
import 'package:share_plus/share_plus.dart';

import '../../../exports.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/research_me_api.dart';

typedef CertificateTrack =
    void Function(String event, Map<String, Object> props);

/// My certificate (spec 5.7): progress to the rule, or the earned
/// certificate with Download PDF, Share link and the public check URL.
/// Revoked shows muted. Hidden until (or unless) the status loads.
class CertificateCard extends StatefulWidget {
  const CertificateCard({
    super.key,
    required this.api,
    this.openUrl,
    this.shareText,
    this.track,
    this.showOptIn = true,
  });

  final ResearchMeApi api;
  final ValueChanged<String>? openUrl;
  final Future<void> Function(String text)? shareText;
  final CertificateTrack? track;

  /// The "Show my name on the public contributors page" switch.
  final bool showOptIn;

  @override
  State<CertificateCard> createState() => _CertificateCardState();
}

class _CertificateCardState extends State<CertificateCard> {
  CertificateStatus? _status;
  bool _requesting = false;
  bool _savingOptIn = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final s = await widget.api.certificates();
      if (mounted) setState(() => _status = s);
    } catch (_) {
      // Hidden when the server has no certificates yet.
    }
  }

  void _track(String event, Map<String, Object> props) =>
      (widget.track ?? (e, p) => unawaited(AppAnalytics.track(e, p)))(
        event,
        props,
      );

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _request() async {
    setState(() => _requesting = true);
    final failed = context.tr("Couldn't save. Try again.");
    try {
      final cert = await widget.api.requestCertificate();
      if (!mounted) return;
      if (cert != null) {
        setState(
          () => _status = _status!.copyWith(
            // 200 for the same period returns the one already issued.
            certificates: [
              cert,
              for (final c in _status!.certificates)
                if (c.code != cert.code) c,
            ],
            eligible: false,
          ),
        );
      } else {
        await _load();
      }
    } catch (e) {
      // 422: the rule is not met yet; the server says so and the progress
      // is read again.
      if (e is PatientApiException && e.failure == PatientApiFailure.invalid) {
        if (mounted) _snack(e.message ?? failed);
        await _load();
      } else if (mounted) {
        _snack(failed);
      }
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }

  void _download(Certificate cert) {
    final url = cert.pdfUrl;
    if (url == null) return;
    _track('certificate_downloaded', {'kind': cert.kind ?? 'contributor'});
    final open =
        widget.openUrl ??
        (u) {
          final uri = Uri.tryParse(u);
          if (uri != null) {
            unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
          }
        };
    open(url);
  }

  Future<void> _share(Certificate cert) async {
    final url = cert.checkUrl;
    if (url == null) return;
    final share =
        widget.shareText ??
        (t) => SharePlus.instance.share(ShareParams(text: t));
    await share(url);
  }

  Future<void> _optIn(bool value) async {
    final before = _status!;
    setState(() {
      _status = before.copyWith(publicContributor: value);
      _savingOptIn = true;
    });
    final failed = context.tr("Couldn't save. Try again.");
    try {
      await widget.api.setPublicContributor(value);
      _track('contributor_opt_in', {'on': value});
    } catch (_) {
      if (mounted) {
        setState(() => _status = before);
        _snack(failed);
      }
    } finally {
      if (mounted) setState(() => _savingOptIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _status;
    if (s == null) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    final cert = s.latest;
    return NLCard(
      key: const ValueKey('certificate-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.workspace_premium_outlined, color: c.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr('My certificate'),
                  style: type.label.copyWith(color: c.text),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (cert == null)
            ..._progress(context, s)
          else ...[
            ..._earned(context, cert),
            // A later period earned one more.
            if (s.eligible) ..._requestButton(context, 'Get a new certificate'),
          ],
          if (widget.showOptIn) ...[
            const SizedBox(height: 8),
            Divider(color: c.hairline, height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('Show my name on the public contributors page'),
                    style: type.body.copyWith(color: c.text),
                  ),
                ),
                Switch.adaptive(
                  key: const ValueKey('contributor-opt-in'),
                  value: s.publicContributor,
                  onChanged: _savingOptIn ? null : _optIn,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _progress(BuildContext context, CertificateStatus s) {
    final c = context.nl;
    final type = context.nlType;
    final done = s.completeCases.clamp(0, s.requiredCases);
    return [
      Text(
        context
            .tr('{done} of {required} complete cases at {percent}%')
            .replaceAll('{done}', '$done')
            .replaceAll('{required}', '${s.requiredCases}')
            .replaceAll('{percent}', '${s.minCompleteness}'),
        key: const ValueKey('certificate-progress'),
        style: type.body.copyWith(color: c.text),
      ),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: s.requiredCases == 0 ? 0 : done / s.requiredCases,
          minHeight: 6,
          color: c.accent,
          backgroundColor: c.segmentTrack,
        ),
      ),
      if (s.eligible) ..._requestButton(context, 'Get my certificate'),
    ];
  }

  List<Widget> _requestButton(BuildContext context, String label) => [
    const SizedBox(height: 12),
    NLPrimaryButton(
      key: const ValueKey('certificate-request'),
      label: context.tr(label),
      arrow: false,
      loading: _requesting,
      onPressed: _requesting ? null : _request,
    ),
  ];

  List<Widget> _earned(BuildContext context, Certificate cert) {
    final c = context.nl;
    final type = context.nlType;
    String day(DateTime d) => intl.DateFormat('d MMM yyyy').format(d);
    final period = cert.periodFrom != null && cert.periodTo != null
        ? '${day(cert.periodFrom!)} – ${day(cert.periodTo!)}'
        : null;
    if (cert.isRevoked) {
      return [
        Text(
          context
              .tr('Revoked on {date}')
              .replaceAll('{date}', day(cert.revokedAt!)),
          key: const ValueKey('certificate-revoked'),
          style: type.body.copyWith(color: c.muted),
        ),
      ];
    }
    return [
      if (period != null)
        Text(
          period,
          key: const ValueKey('certificate-period'),
          style: type.body.copyWith(color: c.text),
        ),
      if (cert.cases != null)
        Text(
          context.tr('{count} cases').replaceAll('{count}', '${cert.cases}'),
          style: type.small.copyWith(color: c.muted),
        ),
      if (cert.checkUrl != null) ...[
        const SizedBox(height: 4),
        SelectableText(
          cert.checkUrl!,
          key: const ValueKey('certificate-check-url'),
          style: type.small.copyWith(color: c.muted),
        ),
      ],
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (cert.pdfUrl != null)
            IntrinsicWidth(
              child: NLPrimaryButton(
                key: const ValueKey('certificate-download'),
                label: context.tr('Download PDF'),
                arrow: false,
                onPressed: () => _download(cert),
              ),
            ),
          if (cert.checkUrl != null)
            IntrinsicWidth(
              child: NLSecondaryButton(
                key: const ValueKey('certificate-share'),
                label: context.tr('Share link'),
                onPressed: () => _share(cert),
              ),
            ),
        ],
      ),
    ];
  }
}
