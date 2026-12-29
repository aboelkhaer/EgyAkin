import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/medications_api.dart';
import '../domain/medication_models.dart';
import 'drug_card_sheet.dart';
import 'drug_picker_cubit.dart';

/// What the picker returns: a product (with its generic when known), or a
/// generic alone.
class PickedDrug {
  const PickedDrug({required this.name, this.product, this.generic});

  final String name;
  final DrugProduct? product;
  final DrugGeneric? generic;

  String? get genericId => product?.genericId ?? generic?.id;
}

Future<PickedDrug?> showDrugPicker(
  BuildContext context, {
  required MedicationsApi api,
  String? patientId,
  Duration debounce = const Duration(milliseconds: 350),
}) => showCentersSheet<PickedDrug>(
  context,
  builder: (_) => BlocProvider(
    create: (_) => DrugPickerCubit(
      api,
      debounce: debounce,
      track: (e, p) => unawaited(AppAnalytics.track(e, p)),
    ),
    child: DrugPicker(api: api, patientId: patientId),
  ),
);

/// Drug search (spec 4.5): results grouped by generic with products below,
/// a "Drug card" link per generic, and "Not found? Add it".
class DrugPicker extends StatefulWidget {
  const DrugPicker({super.key, required this.api, this.patientId});

  final MedicationsApi api;
  final String? patientId;

  @override
  State<DrugPicker> createState() => _DrugPickerState();
}

class _DrugPickerState extends State<DrugPicker> {
  bool _adding = false;
  String _strength = '';
  String _form = '';
  String? _error;

  Future<void> _add(DrugPickerCubit cubit, String name) async {
    setState(() => _error = null);
    try {
      final p = await cubit.addDrug(
        name: name,
        strength: _strength,
        form: _form,
      );
      if (!mounted) return;
      Navigator.of(context).pop(
        PickedDrug(
          name: name.trim(),
          product:
              p ??
              DrugProduct(
                id: '',
                tradeNameEn: name.trim(),
                strength: _strength.trim().isEmpty ? null : _strength.trim(),
                form: _form.trim().isEmpty ? null : _form.trim(),
                pending: true,
                isMine: true,
              ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _error = e is PatientApiException && e.message != null
            ? e.message
            : centersErrorText(context, e),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    return BlocBuilder<DrugPickerCubit, DrugPickerState>(
      builder: (context, s) {
        final cubit = context.read<DrugPickerCubit>();
        final name = s.query.trim();
        final rows = <Widget>[];
        if (s.status == DrugSearchStatus.searching) {
          rows.add(
            const NLSkeleton(
              kind: NLSkeletonKind.rows,
              count: 3,
              padding: EdgeInsets.zero,
              framed: false,
            ),
          );
        } else if (s.status == DrugSearchStatus.failed) {
          rows.addAll([
            NLNotice(
              text: context.tr("Couldn't load. Try again."),
              kind: NLNoticeKind.warning,
              icon: Icons.warning_amber_rounded,
            ),
            const SizedBox(height: 8),
            NLSecondaryButton(
              key: const ValueKey('drug-retry'),
              icon: Icons.refresh_rounded,
              label: context.tr('Retry'),
              onPressed: cubit.retry,
            ),
          ]);
        } else if (s.status == DrugSearchStatus.done) {
          if (s.result.isEmpty) {
            rows.add(
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  context.tr(
                    'No match. Check spelling or try the generic name.',
                  ),
                  key: const ValueKey('drug-none'),
                  style: type.small.copyWith(color: c.muted),
                ),
              ),
            );
          }
          if (s.result.corrected case final corrected?) {
            rows.add(
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  context
                      .tr('Nothing is written that way. Showing: {name}')
                      .replaceAll('{name}', corrected),
                  key: const ValueKey('drug-corrected'),
                  style: type.small.copyWith(color: c.muted),
                ),
              ),
            );
          }
          for (final g in s.result.generics) {
            rows.add(
              _GenericHeader(
                generic: g,
                lang: lang,
                onCard: () => showDrugCard(
                  context,
                  api: widget.api,
                  genericId: g.id,
                  patientId: widget.patientId,
                ),
              ),
            );
            rows.add(
              _PickRow(
                key: ValueKey('drug-any-${g.id}'),
                icon: Icons.science_outlined,
                title: context
                    .tr('{name} (any brand)')
                    .replaceAll('{name}', g.nameFor(lang)),
                onTap: () => Navigator.of(
                  context,
                ).pop(PickedDrug(name: g.nameFor(lang), generic: g)),
              ),
            );
            for (final p in g.products) {
              rows.add(
                _ProductRow(
                  product: p,
                  lang: lang,
                  onTap: () => Navigator.of(context).pop(
                    PickedDrug(
                      name: p.nameFor(lang).isEmpty
                          ? g.nameFor(lang)
                          : p.nameFor(lang),
                      product: p,
                      generic: g,
                    ),
                  ),
                ),
              );
            }
          }
          if (s.result.unlinked.isNotEmpty) {
            rows.add(
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Text(
                  context.tr('Your drugs'),
                  style: type.label.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
            );
            for (final p in s.result.unlinked) {
              rows.add(
                _ProductRow(
                  product: p,
                  lang: lang,
                  onTap: () => Navigator.of(
                    context,
                  ).pop(PickedDrug(name: p.nameFor(lang), product: p)),
                ),
              );
            }
          }
        }

        final canAdd = name.length >= 2 && s.status == DrugSearchStatus.done;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr('Choose a drug'),
                style: type.label.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
              const SizedBox(height: 12),
              NLTextField(
                key: const ValueKey('drug-search'),
                label: context.tr('Search'),
                hint: context.tr('Trade or generic name'),
                autofocus: true,
                onChanged: cubit.setQuery,
                suffixIcon: const Icon(Icons.search_rounded, size: 20),
              ),
              const SizedBox(height: 12),
              ...rows,
              if (canAdd && !_adding) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: NLLink(
                    key: const ValueKey('drug-add-open'),
                    icon: Icons.add_rounded,
                    label: context.tr('Not found? Add it'),
                    onTap: () => setState(() => _adding = true),
                  ),
                ),
              ],
              if (_adding) ...[
                const SizedBox(height: 12),
                NLCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        context.tr('Add "{name}"').replaceAll('{name}', name),
                        style: type.label.copyWith(color: c.text),
                      ),
                      const SizedBox(height: 10),
                      NLTextField(
                        key: const ValueKey('drug-add-strength'),
                        label: context.tr('Strength'),
                        hint: '500 mg',
                        ltr: true,
                        onChanged: (v) => _strength = v,
                      ),
                      const SizedBox(height: 10),
                      NLTextField(
                        key: const ValueKey('drug-add-form'),
                        label: context.tr('Form'),
                        hint: context.tr('Tablet'),
                        onChanged: (v) => _form = v,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.tr(
                          'You can use it now. Other doctors see it after review.',
                        ),
                        style: type.small.copyWith(
                          fontSize: 12,
                          color: c.muted,
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        NLNotice(
                          text: _error!,
                          kind: NLNoticeKind.danger,
                          icon: Icons.error_outline_rounded,
                        ),
                      ],
                      const SizedBox(height: 10),
                      NLPrimaryButton(
                        key: const ValueKey('drug-add-save'),
                        icon: Icons.add_rounded,
                        label: context.tr('Add drug'),
                        loading: s.adding,
                        onPressed: s.adding ? null : () => _add(cubit, name),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _GenericHeader extends StatelessWidget {
  const _GenericHeader({
    required this.generic,
    required this.lang,
    required this.onCard,
  });

  final DrugGeneric generic;
  final String lang;
  final VoidCallback onCard;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      key: ValueKey('drug-generic-${generic.id}'),
      padding: const EdgeInsets.only(top: 10, bottom: 2),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  generic.nameFor(lang),
                  style: type.label.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                if (generic.drugClass != null)
                  NLOwnText(
                    generic.drugClass!,
                    style: type.small.copyWith(fontSize: 12, color: c.muted),
                  ),
              ],
            ),
          ),
          TextButton.icon(
            key: ValueKey('drug-card-${generic.id}'),
            onPressed: onCard,
            style: TextButton.styleFrom(foregroundColor: c.accent),
            icon: const Icon(Icons.menu_book_outlined, size: 18),
            label: Text(context.tr('Drug card')),
          ),
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.lang,
    required this.onTap,
  });

  final DrugProduct product;
  final String lang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = product;
    return _PickRow(
      key: ValueKey('drug-product-${p.id}'),
      icon: Icons.medication_outlined,
      title: p.titleFor(lang),
      detail: [
        ?p.formLabel ?? p.form,
        // A tablet is taken by mouth: said only when it is not plain.
        if (p.route != 'oral') ?p.routeLabel ?? p.route,
        if (!p.available) context.tr('Hard to find now'),
      ].join(' · '),
      trailing: p.pending ? NLBadge(label: context.tr('Pending review')) : null,
      onTap: onTap,
    );
  }
}

class _PickRow extends StatelessWidget {
  const _PickRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.detail = '',
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 12,
            top: 6,
            bottom: 6,
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: c.muted),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: type.small.copyWith(color: c.text)),
                    if (detail.isNotEmpty)
                      NLOwnText(
                        detail,
                        style: type.small.copyWith(
                          fontSize: 12,
                          color: c.muted,
                        ),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
