import 'package:egy_akin/app/services/theme_bloc.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Every desktop widget on one page, to compare with the Components sheet of
/// the design canvas. Opened at `/dev/components`, only in debug and profile
/// builds.
class DesktopComponentsGallery extends StatefulWidget {
  const DesktopComponentsGallery({super.key});

  @override
  State<DesktopComponentsGallery> createState() =>
      _DesktopComponentsGalleryState();
}

class _DesktopComponentsGalleryState extends State<DesktopComponentsGallery> {
  int _underline = 0;
  int _segment = 0;
  bool _filter = true;
  String? _yesNo = 'Yes';
  final Set<String> _chips = {'Ex-smoker', 'Cardiac disease'};

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.page,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPageHeader(
              title: 'Desktop components',
              overline: 'Used on every screen at 900px and wider',
              actions: [
                AppButton.secondary(
                  label: 'Toggle dark mode',
                  icon: Icons.dark_mode_outlined,
                  onPressed: () => context.read<ThemeBloc>().add(ToggleTheme()),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _grid([
              _section('Colours', _colours(t)),
              _section('Type', _type(t)),
              _section('Buttons', _buttons()),
            ]),
            const SizedBox(height: 24),
            _grid([
              _section(
                'Tabs, badges, status',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppUnderlineTabs(
                      labels: const ['Feed', 'Trending', 'Groups'],
                      selectedIndex: _underline,
                      onChanged: (i) => setState(() => _underline = i),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AppSegmentedTabs(
                          labels: const ['My patients · 24', 'All · 510'],
                          selectedIndex: _segment,
                          onChanged: (i) => setState(() => _segment = i),
                        ),
                        AppFilterPill(
                          label: _filter ? 'Filter on' : 'Filter off',
                          selected: _filter,
                          onTap: () => setState(() => _filter = !_filter),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AppStatusPill.submitted(label: 'Submitted'),
                        AppStatusPill.draft(label: 'Draft'),
                        AppStatusPill(
                          label: 'Pending outcome',
                          tone: AppStatusTone.warning,
                        ),
                        AppStatusPill(
                          label: 'Consult',
                          tone: AppStatusTone.info,
                        ),
                        AppStatusPill(
                          label: 'Verified',
                          tone: AppStatusTone.success,
                        ),
                        AppStatusPill(
                          label: 'Admin only',
                          tone: AppStatusTone.primary,
                        ),
                        AppCountBadge(count: 2),
                      ],
                    ),
                  ],
                ),
              ),
              _section(
                'Form fields',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppFieldLabel(
                      label: 'Select, 2–3 options',
                      isRequired: true,
                      child: AppSegmentedChoice(
                        options: const ['Yes', 'No'],
                        selected: _yesNo,
                        allowDeselect: true,
                        onChanged: (v) => setState(() => _yesNo = v),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppFieldLabel(
                      label: 'Multiple (chips)',
                      child: AppChipsChoice(
                        options: const [
                          'Smoker',
                          'Ex-smoker',
                          'Alcohol',
                          'Cardiac disease',
                          'None',
                        ],
                        selected: _chips,
                        onToggle: (o, on) => setState(
                          () => on ? _chips.add(o) : _chips.remove(o),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const AppFieldLabel(
                      label: 'Error state',
                      errorText: 'Choose one',
                      child: AppSegmentedChoice(
                        options: ['Male', 'Female'],
                        selected: null,
                        hasError: true,
                        onChanged: _ignore,
                      ),
                    ),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 24),
            _grid([
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppKpiTile(
                    label: 'My patients',
                    value: '24',
                    delta: '+2 this week',
                    note: '2 drafts in progress',
                  ),
                  const SizedBox(height: 12),
                  AppSectionCard(
                    title: 'Section card',
                    actionLabel: 'View all',
                    onAction: () {},
                    child: AppListRow(
                      leading: const AppStatusPill(
                        label: 'Outcome',
                        tone: AppStatusTone.warning,
                        width: 92,
                      ),
                      title: 'Youssef Hany',
                      subtitle: 'Kasr Al Ainy',
                      meta: '11h ago',
                      action: AppButton.tinted(
                        label: 'Add outcome',
                        size: AppButtonSize.small,
                        onPressed: () {},
                      ),
                    ),
                  ),
                ],
              ),
              AppSectionCard(
                title: 'Table',
                child: AppDataTable(
                  columns: const [
                    AppTableColumn('Patient', flex: 2, minWidth: 150),
                    AppTableColumn('eGFR', width: 80),
                    AppTableColumn('Status', width: 90),
                  ],
                  rows: [
                    _patientRow(t, 'Mona Adel', 18, false),
                    _patientRow(t, 'Karim Fathy', 64, true),
                  ],
                  onRowTap: (_) {},
                ),
              ),
              _section(
                'Empty state',
                AppEmptyState(
                  message: 'No drafts. New patients you start appear here.',
                  actionLabel: 'Add patient',
                  onAction: () {},
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  static void _ignore(String? _) {}

  List<Widget> _patientRow(AppPalette t, String name, int egfr, bool done) => [
    Row(
      children: [
        AppInitialsAvatar(name: name),
        const SizedBox(width: 10),
        Text(
          name,
          style: AppText.table.copyWith(
            color: t.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
    Text(
      '$egfr',
      style: AppText.body.copyWith(
        color: t.egfr(egfr),
        fontWeight: FontWeight.w700,
      ),
    ),
    done
        ? const AppStatusPill.submitted(label: 'Submitted')
        : const AppStatusPill.draft(label: 'Draft'),
  ];

  Widget _grid(List<Widget> children) => LayoutBuilder(
    builder: (context, c) {
      final columns = c.maxWidth >= 1100 ? children.length : 1;
      const gap = 24.0;
      final width = (c.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );

  Widget _section(String title, Widget child) => Builder(
    builder: (context) => AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppText.cardTitle.copyWith(color: context.tokens.ink),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    ),
  );

  Widget _colours(AppPalette t) {
    final swatches = <(String, Color)>[
      ('Primary', t.primary),
      ('Primary text', t.primaryText),
      ('Primary soft', t.primarySoft),
      ('Page', t.page),
      ('Surface', t.surface),
      ('Border', t.border),
      ('Ink', t.ink),
      ('Muted', t.muted),
      ('Success', t.success),
      ('Warning', t.warning),
      ('Danger', t.danger),
      ('Info', t.info),
    ];
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final (name, color) in swatches)
          SizedBox(
            width: 76,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    border: Border.all(color: t.inputBorder),
                  ),
                ),
                const SizedBox(height: 4),
                Text(name, style: AppText.caption.copyWith(color: t.inkSoft)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _type(AppPalette t) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Page title 26', style: AppText.pageTitle.copyWith(color: t.ink)),
      const SizedBox(height: 8),
      Text('Card title 17', style: AppText.cardTitle.copyWith(color: t.ink)),
      const SizedBox(height: 8),
      Text('Body and inputs 15', style: AppText.body.copyWith(color: t.ink)),
      Text('Table text 14', style: AppText.table.copyWith(color: t.ink)),
      Text('Secondary 13', style: AppText.secondary.copyWith(color: t.muted)),
      Text('Caption 12', style: AppText.caption.copyWith(color: t.muted)),
      Text('510', style: AppText.kpi.copyWith(color: t.ink)),
    ],
  );

  Widget _buttons() => Wrap(
    spacing: 12,
    runSpacing: 12,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      AppButton(label: 'Primary', onPressed: () {}),
      AppButton.secondary(label: 'Secondary', onPressed: () {}),
      AppButton.tinted(label: 'Tinted', onPressed: () {}),
      AppButton(
        label: 'Text link',
        variant: AppButtonVariant.text,
        onPressed: () {},
      ),
      AppButton(
        label: 'Delete',
        variant: AppButtonVariant.danger,
        onPressed: () {},
      ),
      const AppButton(label: 'Disabled', onPressed: null),
      AppButton(label: 'Saving', isLoading: true, onPressed: () {}),
      AppButton.tinted(
        label: 'Row action 36',
        size: AppButtonSize.small,
        onPressed: () {},
      ),
      AppIconButton(
        icon: Icons.notifications_none_rounded,
        tooltip: 'Notifications',
        showDot: true,
        onPressed: () {},
      ),
    ],
  );
}
