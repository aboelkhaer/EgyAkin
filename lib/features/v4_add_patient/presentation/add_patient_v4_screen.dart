import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_form/presentation/widgets/auto_filled_pill.dart';
import '../../v4_form/presentation/widgets/v4_question_field.dart';
import '../../v4_patient_api/patient_api_models.dart' as v4;
import 'add_patient_v4_cubit.dart';

/// v4 add patient (specs 2.2, 2.20): on the phone three steps (who,
/// registries, consent and center); on the desktop the three steps as
/// stacked cards with a sticky "Create file". Needs an [AddPatientV4Cubit].
class AddPatientV4Screen extends StatelessWidget {
  const AddPatientV4Screen({
    super.key,
    required this.onCreated,
    required this.onOpenExisting,
    this.onPrintConsent,
    this.pickConsentPhoto,
    this.pickCenter,
    this.notice,
  });

  /// Shown above the steps, e.g. the data assistant banner.
  final Widget? notice;

  /// The new file's id.
  final ValueChanged<String> onCreated;

  /// Opens the file that already has this ID (card view until he adds data).
  final ValueChanged<String> onOpenExisting;
  final VoidCallback? onPrintConsent;

  /// Returns a photo path of the signed form, or null.
  final Future<String?> Function()? pickConsentPhoto;

  /// Search or request a center (the case center is required).
  final Future<v4.Center?> Function()? pickCenter;

  static const wideWidth = 900.0;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return BlocConsumer<AddPatientV4Cubit, AddPatientV4State>(
      listenWhen: (a, b) =>
          a.createdId != b.createdId ||
          (a.duplicate == null && b.duplicate != null),
      listener: (context, state) {
        final id = state.createdId;
        if (id != null) onCreated(id);
        final dup = state.duplicate;
        if (dup != null) _showDuplicate(context, dup);
      },
      builder: (context, state) {
        final wide = MediaQuery.sizeOf(context).width >= wideWidth;
        final cubit = context.read<AddPatientV4Cubit>();
        final steps = [
          _IdentityStep(onOpenExisting: (id) => _openExisting(context, id)),
          const _RegistriesStep(),
          _ConsentStep(
            onPrintConsent: onPrintConsent,
            pickConsentPhoto: pickConsentPhoto,
            pickCenter: pickCenter,
          ),
        ];
        final titles = [
          context.tr('Patient'),
          context.tr('Registries'),
          context.tr('Consent and center'),
        ];
        final bottom = MediaQuery.paddingOf(context).bottom;
        final message = state.message;

        final Widget body;
        final Widget footer;
        if (wide) {
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (notice != null) ...[notice!, const SizedBox(height: 16)],
              for (var i = 0; i < steps.length; i++) ...[
                NLCard(
                  key: ValueKey('add-step-card-$i'),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${i + 1}. ${titles[i]}',
                        style: context.nlType.heading2.copyWith(
                          fontSize: 18,
                          color: c.text,
                        ),
                      ),
                      const SizedBox(height: 16),
                      steps[i],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ],
          );
          footer = Row(
            children: [
              Expanded(child: _MissingLine(state: state)),
              const SizedBox(width: 16),
              SizedBox(
                width: 280,
                child: Opacity(
                  opacity: state.canCreate || state.creating ? 1 : .45,
                  child: NLPrimaryButton(
                    key: const ValueKey('add-create'),
                    label: context.tr('Create file'),
                    loading: state.creating,
                    onPressed: state.canCreate ? cubit.create : null,
                  ),
                ),
              ),
            ],
          );
        } else {
          final i = state.step.index;
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (notice != null) ...[notice!, const SizedBox(height: 16)],
              NLStepIndicator(
                step: i + 1,
                total: steps.length,
                label: titles[i],
              ),
              const SizedBox(height: 20),
              steps[i],
            ],
          );
          final last = i == steps.length - 1;
          final valid = switch (state.step) {
            AddPatientV4Step.identity => state.identityValid,
            AddPatientV4Step.registries => state.registriesValid,
            AddPatientV4Step.consent => state.canCreate,
          };
          footer = Row(
            children: [
              if (i > 0) ...[
                Expanded(
                  child: NLSecondaryButton(
                    key: const ValueKey('add-back'),
                    label: context.tr('Back'),
                    onPressed: cubit.back,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: 2,
                child: NLPrimaryButton(
                  key: ValueKey(last ? 'add-create' : 'add-next'),
                  label: context.tr(last ? 'Create file' : 'Next'),
                  loading: state.creating,
                  onPressed: !valid
                      ? null
                      : (last ? cubit.create : () => cubit.next()),
                ),
              ),
            ],
          );
        }

        return Scaffold(
          backgroundColor: c.background,
          body: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(
                  onBack: !wide && state.step.index > 0
                      ? cubit.back
                      : () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      wide ? 32 : 16,
                      20,
                      wide ? 32 : 16,
                      24,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: wide ? 760 : 560),
                        child: body,
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + bottom),
                  decoration: BoxDecoration(
                    color: c.surface,
                    border: Border(top: BorderSide(color: c.hairline)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (message != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: NLNotice(
                            key: const ValueKey('add-message'),
                            text: context.tr(message),
                            kind: NLNoticeKind.warning,
                            icon: Icons.warning_amber_rounded,
                          ),
                        ),
                      Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: wide ? 760 : 560,
                          ),
                          child: footer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openExisting(BuildContext context, String id) {
    context.read<AddPatientV4Cubit>().openedExisting();
    onOpenExisting(id);
  }

  Future<void> _showDuplicate(BuildContext context, v4.PatientCard card) async {
    final cubit = context.read<AddPatientV4Cubit>();
    final open = await showNLSheet<bool>(
      context,
      isScrollControlled: false,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                sheetContext.tr('This patient already has a file'),
                style: sheetContext.nlType.heading2.copyWith(
                  fontSize: 18,
                  color: sheetContext.nl.text,
                ),
              ),
              const SizedBox(height: 12),
              ExistingFileCard(card: card),
              const SizedBox(height: 16),
              NLPrimaryButton(
                key: const ValueKey('duplicate-open'),
                label: sheetContext.tr('View file'),
                onPressed: () => Navigator.of(sheetContext).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
    cubit.clearDuplicate();
    if (open == true && context.mounted) _openExisting(context, card.patientId);
  }
}

/// Desktop: beside "Create file", what the doctor still has to give.
class _MissingLine extends StatelessWidget {
  const _MissingLine({required this.state});

  final AddPatientV4State state;

  @override
  Widget build(BuildContext context) {
    if (state.creating) return const SizedBox.shrink();
    final c = context.nl;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final missing = state.missing;
    final String text;
    if (state.lookup == LookupStatus.found) {
      text = context.tr('This patient already has a file');
    } else if (missing.isEmpty) {
      return const SizedBox.shrink();
    } else {
      final names = [
        for (final m in missing)
          switch (m) {
            AddPatientMissing.id => state.type.nameFor(lang),
            AddPatientMissing.name => context.tr('Full name'),
            AddPatientMissing.age => context.tr('Age'),
            AddPatientMissing.sex => context.tr('Sex'),
            AddPatientMissing.registry => context.tr('Registry'),
            AddPatientMissing.consent => context.tr('Consent'),
            AddPatientMissing.guardian => context.tr('Guardian'),
            AddPatientMissing.center => context.tr('Case center'),
          },
      ];
      text = context
          .tr('Still needed: {items}')
          .replaceAll('{items}', names.join(lang == 'ar' ? '، ' : ', '));
    }
    return Text(
      text,
      key: const ValueKey('add-missing'),
      textAlign: TextAlign.end,
      style: context.nlType.small.copyWith(color: c.muted),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('add-top-back'),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: onBack,
            icon: Icon(Icons.arrow_back_rounded, color: c.text),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                context.tr('New patient'),
                style: context.nlType.label.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A file found by ID, without identity (lookup, 409, Find patient).
class ExistingFileCard extends StatelessWidget {
  const ExistingFileCard({super.key, required this.card, this.onOpen});

  final v4.PatientCard card;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final details = [
      if (card.age != null) '${card.age}',
      if (card.gender != null)
        context.tr(card.gender == 'female' ? 'Female' : 'Male'),
      ...card.classifications,
    ].join(' · ');
    return Container(
      key: ValueKey('existing-file-${card.patientId}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.infoFill,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.folder_shared_outlined, color: c.info, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr('Case #{id}').replaceAll('{id}', card.patientId),
                  style: type.label.copyWith(color: c.text),
                ),
              ),
            ],
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(details, style: type.small.copyWith(color: c.text)),
          ],
          if (card.ownerName != null || card.center != null) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (card.ownerName != null) card.ownerName!,
                if (card.center != null) card.center!.nameFor(lang),
              ].join(' · '),
              style: type.small.copyWith(color: c.muted),
            ),
          ],
          if (onOpen != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IntrinsicWidth(
                child: NLSecondaryButton(
                  key: const ValueKey('existing-open'),
                  label: context.tr('View file'),
                  height: NewLookMetrics.denseButtonHeight,
                  fontSize: 14,
                  onPressed: onOpen,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _IdentityStep extends StatelessWidget {
  const _IdentityStep({required this.onOpenExisting});

  final ValueChanged<String> onOpenExisting;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final cubit = context.read<AddPatientV4Cubit>();
    final s = context.watch<AddPatientV4Cubit>().state;
    final lang = context.currentLocale?.languageCode ?? 'en';
    Widget gap([double h = 14]) => SizedBox(height: h);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.tr('ID type'), style: type.label.copyWith(color: c.text)),
        gap(6),
        DropdownButtonFormField<String>(
          key: const ValueKey('add-id-type'),
          initialValue: s.typeKey,
          isExpanded: true,
          dropdownColor: c.surface,
          style: type.body.copyWith(color: c.text),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: c.field,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
              borderSide: BorderSide(color: c.fieldBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
              borderSide: BorderSide(color: c.fieldBorder),
            ),
          ),
          items: [
            for (final t in s.types)
              DropdownMenuItem(value: t.key, child: Text(t.nameFor(lang))),
          ],
          onChanged: s.noId ? null : (k) => k == null ? null : cubit.setType(k),
        ),
        gap(),
        if (!s.noId)
          NLTextField(
            key: ValueKey('add-id-${s.typeKey}'),
            label: s.type.nameFor(lang),
            initialValue: s.idValue,
            ltr: true,
            keyboardType: s.typeKey == 'passport'
                ? TextInputType.text
                : TextInputType.number,
            onChanged: cubit.setId,
            suffixIcon: s.lookup == LookupStatus.checking
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
          ),
        if (s.errors['identifier.value'] != null)
          NLFieldMessage(text: s.errors['identifier.value']!),
        gap(8),
        NLCheckbox(
          key: const ValueKey('add-no-id'),
          value: s.noId,
          onChanged: cubit.setNoId,
          label: Text(
            context.tr('The patient has no ID'),
            style: type.small.copyWith(color: c.text),
          ),
        ),
        if (s.lookup == LookupStatus.found && s.card != null) ...[
          gap(),
          Text(
            context.tr('This patient already has a file'),
            style: type.label.copyWith(color: c.info),
          ),
          gap(6),
          ExistingFileCard(
            card: s.card!,
            onOpen: () => onOpenExisting(s.card!.patientId),
          ),
        ],
        if (s.lookup == LookupStatus.throttled) ...[
          gap(),
          NLNotice(
            key: const ValueKey('add-throttled'),
            text: context.tr('Too many searches. Try again in a minute.'),
            kind: NLNoticeKind.warning,
            icon: Icons.hourglass_bottom_rounded,
          ),
        ],
        if (s.noId) ...[
          gap(),
          NLNotice(
            text: context.tr(
              'Without an ID we check name, age and governorate for a file that may be the same patient.',
            ),
            kind: NLNoticeKind.info,
            icon: Icons.info_outline_rounded,
          ),
        ],
        gap(),
        NLNotice(
          text: context.tr('ID searches are logged.'),
          kind: NLNoticeKind.info,
          icon: Icons.lock_outline_rounded,
        ),
        gap(20),
        NLTextField(
          key: const ValueKey('add-name'),
          label: context.tr('Full name'),
          initialValue: s.name,
          onChanged: cubit.setName,
        ),
        if (s.errors['name'] != null) NLFieldMessage(text: s.errors['name']!),
        gap(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              // A new field each time the ID fills the age: a field keeps its
              // first value.
              child: KeyedSubtree(
                key: ValueKey('add-age-${s.idFills}'),
                child: NLTextField(
                  key: const ValueKey('add-age'),
                  label: context.tr('Age (years)'),
                  initialValue: s.age,
                  ltr: true,
                  keyboardType: TextInputType.number,
                  onChanged: cubit.setAge,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.tr('Sex'),
                    style: type.label.copyWith(color: c.text),
                  ),
                  gap(6),
                  NLSegmented(
                    key: const ValueKey('add-gender'),
                    options: [context.tr('Male'), context.tr('Female')],
                    selected: switch (s.gender) {
                      'male' => 0,
                      'female' => 1,
                      _ => -1,
                    },
                    onSelect: (i) =>
                        cubit.setGender(i == 0 ? 'male' : 'female'),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (s.fromId.isNotEmpty) ...[
          gap(6),
          Text(
            context.tr('Read from the national ID. Change it if it is wrong.'),
            key: const ValueKey('add-from-id'),
            style: type.small.copyWith(fontSize: 12, color: c.muted),
          ),
        ],
        gap(),
        NLTextField(
          key: const ValueKey('add-phone'),
          label: context.tr('Phone (optional)'),
          initialValue: s.phone,
          ltr: true,
          keyboardType: TextInputType.phone,
          onChanged: cubit.setPhone,
        ),
        if (s.phoneShared) ...[
          gap(8),
          NLNotice(
            key: const ValueKey('add-phone-shared'),
            text: context.tr(
              'Another file has this phone. Check it is not the same patient.',
            ),
            kind: NLNoticeKind.warning,
            icon: Icons.warning_amber_rounded,
          ),
        ],
        gap(),
        _PickOrType(
          fieldKey: 'hospital',
          label: context.tr('Hospital'),
          value: s.hospital,
          options: s.hospitalOptions,
          other: s.hospitalOther,
          remembered: s.remembered.contains('hospital'),
          onPick: cubit.pickHospital,
          onType: cubit.setHospital,
        ),
        gap(),
        _PickOrType(
          fieldKey: 'department',
          label: context.tr('Department'),
          value: s.department,
          options: s.departmentOptions,
          other: s.departmentOther,
          remembered: s.remembered.contains('department'),
          onPick: cubit.pickDepartment,
          onType: cubit.setDepartment,
        ),
      ],
    );
  }
}

/// Hospital or Department: picked from the question's options as in the
/// old add patient, with a text field for the name when "Others" is picked.
/// Without options (not loaded) a plain text field.
class _PickOrType extends StatelessWidget {
  const _PickOrType({
    required this.fieldKey,
    required this.label,
    required this.value,
    required this.options,
    required this.other,
    required this.remembered,
    required this.onPick,
    required this.onType,
  });

  final String fieldKey;
  final String label;
  final String value;
  final List<String> options;
  final bool other;
  final bool remembered;
  final ValueChanged<String> onPick;
  final ValueChanged<String> onType;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final pill = remembered
        ? const AutoFilledPill(label: 'From your last case', muted: true)
        : null;
    if (options.isEmpty) {
      return NLTextField(
        key: ValueKey('add-$fieldKey'),
        label: label,
        initialValue: value,
        onChanged: onType,
        trailing: pill,
      );
    }
    final othersOption = options.firstWhere(
      AddPatientV4Cubit.isOthers,
      orElse: () => options.last,
    );
    final selected = other
        ? {othersOption}
        : {
            for (final o in options)
              if (o == value) o,
          };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: type.label.copyWith(color: c.text)),
            ),
            ?pill,
          ],
        ),
        const SizedBox(height: 6),
        LongOptionPicker(
          key: ValueKey('add-$fieldKey'),
          pickerId: 'add-$fieldKey',
          labels: options,
          selected: selected,
          onPick: onPick,
        ),
        if (other) ...[
          const SizedBox(height: 8),
          NLTextField(
            key: ValueKey('add-$fieldKey-other'),
            label: context.tr('Other'),
            initialValue: value,
            onChanged: onType,
          ),
        ],
      ],
    );
  }
}

class _RegistriesStep extends StatelessWidget {
  const _RegistriesStep();

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final cubit = context.read<AddPatientV4Cubit>();
    final s = context.watch<AddPatientV4Cubit>().state;
    final lang = context.currentLocale?.languageCode ?? 'en';
    if (s.treeFailed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLNotice(
            text: context.tr("Couldn't load. Try again."),
            kind: NLNoticeKind.warning,
            icon: Icons.warning_amber_rounded,
          ),
          const SizedBox(height: 12),
          NLSecondaryButton(
            key: const ValueKey('add-tree-retry'),
            label: context.tr('Retry'),
            onPressed: cubit.loadTree,
          ),
        ],
      );
    }
    final names = <String, String>{
      for (final n in s.tree) ...{
        n.key: n.nameFor(lang),
        for (final ch in n.children) ch.key: ch.nameFor(lang),
      },
    };

    Widget card(v4.ClassificationNode n, {bool child = false}) {
      final selected = s.selected.contains(n.key);
      final impliedBy = s.implied.contains(n.key)
          ? s.tree
                .where(
                  (o) =>
                      o.implies.contains(n.key) && s.selected.contains(o.key),
                )
                .map((o) => o.nameFor(lang))
                .firstOrNull
          : null;
      return Padding(
        padding: EdgeInsetsDirectional.only(start: child ? 24 : 0, bottom: 8),
        child: Semantics(
          button: true,
          selected: selected,
          child: InkWell(
            key: ValueKey('registry-option-${n.key}'),
            borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            onTap: () => cubit.toggleClassification(n.key),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: selected ? context.nlSelected.fill : c.surface,
                borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                border: Border.all(color: selected ? context.nlSelected.line : c.border),
              ),
              child: Row(
                children: [
                  Icon(
                    selected
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded,
                    color: selected ? context.nlSelected.line : c.muted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                n.nameFor(lang),
                                style: type.label.copyWith(color: c.text),
                              ),
                            ),
                            if (n.badge != null) ...[
                              const SizedBox(width: 6),
                              AutoFilledPill(label: n.badge!),
                            ],
                          ],
                        ),
                        if (impliedBy != null)
                          Text(
                            context
                                .tr('Added with {name}')
                                .replaceAll('{name}', impliedBy),
                            style: type.small.copyWith(
                              fontSize: 12,
                              color: c.muted,
                            ),
                          ),
                        if (!child && n.implies.isNotEmpty)
                          Text(
                            context
                                .tr('Also adds {names}')
                                .replaceAll(
                                  '{names}',
                                  n.implies
                                      .map((k) => names[k] ?? k)
                                      .join(', '),
                                ),
                            style: type.small.copyWith(
                              fontSize: 12,
                              color: c.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    /// A registry with its stages under it.
    Widget family(v4.ClassificationNode n) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        card(n),
        if (s.selected.contains(n.key))
          for (final ch in n.children) card(ch, child: true),
      ],
    );

    /// One list on the phone; two columns, read down, on the desktop.
    Widget group(Iterable<v4.ClassificationNode> nodes) {
      final list = nodes.toList();
      final wide =
          MediaQuery.sizeOf(context).width >= AddPatientV4Screen.wideWidth;
      Widget column(Iterable<v4.ClassificationNode> part) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final n in part) family(n)],
      );
      if (!wide || list.length < 4) return column(list);
      final half = (list.length + 1) ~/ 2;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: column(list.take(half))),
          const SizedBox(width: 16),
          Expanded(child: column(list.skip(half))),
        ],
      );
    }

    if (s.tree.isEmpty) {
      return Column(
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              height: 52,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: c.segmentTrack,
                borderRadius: BorderRadius.circular(NewLookMetrics.radius),
              ),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr('Which registries is this patient in?'),
          style: type.small.copyWith(color: c.muted),
        ),
        const SizedBox(height: 12),
        group(s.tree.where((n) => n.kind != 'control')),
        // Shown only when the admin makes the control group visible (the
        // server then sends it).
        if (s.tree.any((n) => n.kind == 'control')) ...[
          const SizedBox(height: 8),
          Text(
            context.tr('Control group'),
            key: const ValueKey('add-control-heading'),
            style: type.label.copyWith(
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 8),
          group(s.tree.where((n) => n.kind == 'control')),
        ],
      ],
    );
  }
}

class _ConsentStep extends StatelessWidget {
  const _ConsentStep({
    this.onPrintConsent,
    this.pickConsentPhoto,
    this.pickCenter,
  });

  final VoidCallback? onPrintConsent;
  final Future<String?> Function()? pickConsentPhoto;
  final Future<v4.Center?> Function()? pickCenter;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final cubit = context.read<AddPatientV4Cubit>();
    final s = context.watch<AddPatientV4Cubit>().state;
    final lang = context.currentLocale?.languageCode ?? 'en';

    Widget radio(ConsentMethod m, String title, String hint) {
      final on = s.consent == m;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: InkWell(
          key: ValueKey('consent-${m.name}'),
          borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          onTap: () => cubit.setConsent(m),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: on ? context.nlSelected.fill : c.surface,
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
              border: Border.all(color: on ? context.nlSelected.line : c.border),
            ),
            child: Row(
              children: [
                Icon(
                  on
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: on ? context.nlSelected.line : c.muted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(title),
                        style: type.label.copyWith(color: c.text),
                      ),
                      Text(
                        context.tr(hint),
                        style: type.small.copyWith(
                          fontSize: 13,
                          color: c.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr('How did the patient agree?'),
          style: type.label.copyWith(color: c.text),
        ),
        const SizedBox(height: 8),
        radio(
          ConsentMethod.verbal,
          'Verbal consent',
          'The patient agreed after you explained the registry.',
        ),
        radio(
          ConsentMethod.written,
          'Signed form',
          'The patient signed the printed consent form.',
        ),
        if (s.errors['consent.method'] != null)
          NLFieldMessage(text: s.errors['consent.method']!),
        if (s.consent == ConsentMethod.written && pickConsentPhoto != null) ...[
          const SizedBox(height: 4),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: IntrinsicWidth(
              child: NLSecondaryButton(
                key: const ValueKey('consent-photo'),
                label: context.tr(
                  s.consentPhoto == null
                      ? 'Add a photo of the signed form'
                      : 'Photo added. Change it',
                ),
                height: NewLookMetrics.denseButtonHeight,
                fontSize: 14,
                onPressed: () async {
                  final path = await pickConsentPhoto!();
                  if (path != null) cubit.setConsentPhoto(path);
                },
              ),
            ),
          ),
        ],
        if (onPrintConsent != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const ValueKey('consent-print'),
              onPressed: onPrintConsent,
              icon: Icon(Icons.print_outlined, size: 18, color: c.primary),
              label: Text(
                context.tr('Print the consent form'),
                style: type.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.primary,
                ),
              ),
            ),
          ),
        if (s.isMinor) ...[
          const SizedBox(height: 12),
          NLNotice(
            key: const ValueKey('consent-minor'),
            text: context.tr(
              'The patient is under 18. A parent or guardian gives consent.',
            ),
            kind: NLNoticeKind.info,
            icon: Icons.family_restroom_rounded,
          ),
          const SizedBox(height: 12),
          NLTextField(
            key: const ValueKey('guardian-name'),
            label: context.tr('Guardian name'),
            initialValue: s.guardianName,
            onChanged: cubit.setGuardianName,
          ),
          const SizedBox(height: 12),
          NLTextField(
            key: const ValueKey('guardian-relation'),
            label: context.tr('Relation to the patient'),
            hint: context.tr('e.g. father'),
            initialValue: s.guardianRelation,
            onChanged: cubit.setGuardianRelation,
          ),
        ],
        const SizedBox(height: 20),
        Text(
          context.tr('Case center'),
          style: type.label.copyWith(color: c.text),
        ),
        const SizedBox(height: 8),
        if (s.centerId == null)
          Text(
            context.tr('Choose the hospital or center of this case.'),
            key: const ValueKey('add-center-required'),
            style: type.small.copyWith(color: c.muted),
          ),
        for (final center in s.centers)
          InkWell(
            key: ValueKey('center-${center.id}'),
            borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            onTap: () => cubit.setCenter(center.id),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(
                    s.centerId == center.id
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: s.centerId == center.id
                        ? context.nlSelected.line
                        : c.muted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          center.nameFor(lang),
                          style: type.label.copyWith(color: c.text),
                        ),
                        if (center.city != null)
                          Text(
                            center.city!,
                            style: type.small.copyWith(color: c.muted),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (s.errors['center_id'] != null)
          NLFieldMessage(
            key: const ValueKey('add-center-error'),
            text: s.errors['center_id']!,
          ),
        if (pickCenter != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const ValueKey('add-pick-center'),
              onPressed: () async {
                final center = await pickCenter!();
                if (center != null) cubit.pickCenter(center);
              },
              icon: Icon(Icons.search_rounded, size: 18, color: c.primary),
              label: Text(
                context.tr(
                  s.centers.isEmpty ? 'Choose a center' : 'Another center',
                ),
                style: type.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.primary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
