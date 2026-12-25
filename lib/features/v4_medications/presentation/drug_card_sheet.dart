import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../data/medications_api.dart';
import '../domain/medication_models.dart';

Future<void> showDrugCard(
  BuildContext context, {
  required MedicationsApi api,
  required String genericId,
  String? patientId,
  ValueChanged<Uri>? openLink,
}) => showCentersSheet<void>(
  context,
  builder: (_) => DrugCardView(
    load: () => api.drugCard(genericId, patientId: patientId),
    openLink: openLink,
  ),
);

/// Native drug card (spec 4.7): class, forms, strengths, ingredients, the
/// kidney words of its label or a reviewer with their source (left out while
/// there are none), and the patient's eGFR and
/// CrCl. Reference only, never a verdict.
class DrugCardView extends StatefulWidget {
  const DrugCardView({super.key, required this.load, this.openLink});

  final Future<DrugCardData> Function() load;

  /// Opens the reference source; defaults to the system browser.
  final ValueChanged<Uri>? openLink;

  @override
  State<DrugCardView> createState() => _DrugCardViewState();
}

class _DrugCardViewState extends State<DrugCardView> {
  late Future<DrugCardData> _card = _load();

  Future<DrugCardData> _load() async {
    final card = await widget.load();
    unawaited(
      AppAnalytics.track('drug_card_opened', {
        'has_reference': card.hasReference,
      }),
    );
    return card;
  }

  void _open(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (widget.openLink != null) return widget.openLink!(uri);
    unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return FutureBuilder<DrugCardData>(
      future: _card,
      builder: (context, snap) {
        if (snap.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NLNotice(
                  text: context.tr("Couldn't load. Try again."),
                  kind: NLNoticeKind.warning,
                  icon: Icons.warning_amber_rounded,
                ),
                const SizedBox(height: 12),
                NLSecondaryButton(
                  key: const ValueKey('drug-card-retry'),
                  icon: Icons.refresh_rounded,
                  label: context.tr('Retry'),
                  onPressed: () => setState(() {
                    _card = _load();
                  }),
                ),
              ],
            ),
          );
        }
        final card = snap.data;
        if (card == null) {
          return Padding(
            key: const ValueKey('drug-card-loading'),
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final h in [28.0, 60.0, 90.0])
                  Container(
                    height: h,
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: c.segmentTrack,
                      borderRadius: BorderRadius.circular(
                        NewLookMetrics.radius,
                      ),
                    ),
                  ),
              ],
            ),
          );
        }
        return _Body(card: card, onOpenLink: _open);
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.card, required this.onOpenLink});

  final DrugCardData card;
  final ValueChanged<String> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final g = card.generic;
    Widget line(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: type.small.copyWith(color: c.muted)),
          ),
          Expanded(
            child: NLOwnText(value, style: type.small.copyWith(color: c.text)),
          ),
        ],
      ),
    );
    String day(DateTime? d) =>
        d == null ? '' : context.nlDates().format(d);
    final reference = card.referenceFor(lang);
    return SingleChildScrollView(
      key: const ValueKey('drug-card'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            g.nameFor(lang),
            style: type.label.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          if (g.drugClass != null && card.shows('drug_class'))
            Text(g.drugClass!, style: type.small.copyWith(color: c.muted)),
          const SizedBox(height: 12),
          NLNotice(
            text: context.tr('Reference only. The decision is yours.'),
            kind: NLNoticeKind.info,
            icon: Icons.info_outline_rounded,
          ),
          const SizedBox(height: 14),
          if (card.egfr != null ||
              card.crcl != null ||
              card.kidneyNote != null) ...[
            Text(
              context.tr("This patient's numbers"),
              style: type.label.copyWith(
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
            const SizedBox(height: 8),
            if (card.egfr != null)
              _PatientValue(
                key: const ValueKey('drug-card-egfr'),
                label: 'eGFR',
                value: card.egfr!,
                detail: [
                  ?card.egfr!.method,
                  if (card.egfr!.creatinine != null)
                    context
                        .tr(
                          card.egfr!.creatinineDate == null
                              ? 'Creatinine {value}, date unknown'
                              : 'Creatinine {value} on {date}',
                        )
                        .replaceAll('{value}', '${card.egfr!.creatinine}')
                        .replaceAll('{date}', day(card.egfr!.creatinineDate)),
                ].join(' · '),
              ),
            if (card.crcl != null)
              _PatientValue(
                key: const ValueKey('drug-card-crcl'),
                label: 'CrCl',
                value: card.crcl!,
                detail: [
                  ?card.crcl!.method,
                  if (card.crcl!.weightKg != null)
                    context
                        .tr('Weight used {kg} kg')
                        .replaceAll('{kg}', '${card.crcl!.weightKg}'),
                ].join(' · '),
              ),
            for (final note in [?card.kidneyNote, ?card.doseNote])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: NLNotice(
                  text: note,
                  kind: NLNoticeKind.warning,
                  icon: Icons.warning_amber_rounded,
                ),
              ),
            const SizedBox(height: 6),
          ],
          if (reference != null) ...[
            Text(
              context.tr('Kidney dosing reference'),
              style: type.label.copyWith(
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
            const SizedBox(height: 6),
            NLOwnText(
              reference,
              key: const ValueKey('drug-card-reference'),
              style: type.small.copyWith(color: c.text),
            ),
            if (card.referenceSource case final source?) ...[
              const SizedBox(height: 6),
              NLOwnText(
                source,
                key: const ValueKey('drug-card-label'),
                style: type.small.copyWith(fontSize: 12, color: c.muted),
              ),
            ],
            if (card.referenceNote case final note?) ...[
              const SizedBox(height: 6),
              Text(
                note,
                key: const ValueKey('drug-card-not-reviewed'),
                style: type.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.warning,
                ),
              ),
            ],
            if (card.referenceUrl != null) ...[
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: NLLink(
                  key: const ValueKey('drug-card-source'),
                  icon: Icons.open_in_new_rounded,
                  label: context.tr('Source'),
                  onTap: () => onOpenLink(card.referenceUrl!),
                ),
              ),
            ],
            const SizedBox(height: 14),
          ],
          if (g.ingredients.isNotEmpty && card.shows('ingredients'))
            line(context.tr('Ingredients'), g.ingredients.join(', ')),
          if (card.forms.isNotEmpty && card.shows('form'))
            line(context.tr('Forms'), card.forms.join(', ')),
          if (card.strengths.isNotEmpty && card.shows('strength'))
            line(context.tr('Strengths'), card.strengths.join(', ')),
          if (card.routes.isNotEmpty && card.shows('route'))
            line(context.tr('Routes'), card.routes.join(', ')),
          if (g.productsCount > 0)
            line(context.tr('Products'), '${g.productsCount}'),
        ],
      ),
    );
  }
}

class _PatientValue extends StatelessWidget {
  const _PatientValue({
    super.key,
    required this.label,
    required this.value,
    required this.detail,
  });

  final String label;
  final DrugPatientValue value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final v = value.value;
    final text = v == v.roundToDouble()
        ? v.toInt().toString()
        : v.toStringAsFixed(1);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: type.small.copyWith(color: c.text)),
                if (detail.isNotEmpty)
                  NLOwnText(
                    detail,
                    style: type.small.copyWith(fontSize: 12, color: c.muted),
                  ),
              ],
            ),
          ),
          Text(
            [text, ?value.unit].join(' '),
            textDirection: TextDirection.ltr,
            style: type.label.copyWith(
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
        ],
      ),
    );
  }
}
