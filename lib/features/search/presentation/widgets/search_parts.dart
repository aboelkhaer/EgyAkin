import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:html/parser.dart' show parse;

import '../../../../exports.dart';
import 'own_doses.dart';

/// Pieces of the main search shared by the phone page and the wide one.

/// All / Patients / Doctors / Doses, with how many each found.
class SearchScopePills extends StatelessWidget {
  const SearchScopePills({
    super.key,
    required this.scopes,
    required this.cubit,
    required this.state,
    required this.onScope,
  });

  final List<SearchScope> scopes;
  final SearchCubit cubit;
  final SearchState state;
  final ValueChanged<SearchScope> onScope;

  @override
  Widget build(BuildContext context) {
    final counts = state.maybeWhen(
      loaded: (patients, doses, doctors) => {
        SearchScope.patients: patients?.length ?? 0,
        SearchScope.doctors: doctors?.length ?? 0,
        SearchScope.doses: doses?.length ?? 0,
      },
      orElse: () => const <SearchScope, int>{},
    );
    String label(SearchScope scope) {
      final name = context.tr(switch (scope) {
        SearchScope.all => AppStrings.all,
        SearchScope.patients => AppStrings.patients,
        SearchScope.doctors => AppStrings.doctors,
        SearchScope.doses => AppStrings.doses,
      });
      final count = counts[scope];
      return count == null || !cubit.looksIn(scope) ? name : '$name $count';
    }

    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      children: [
        for (final scope in scopes)
          AppFilterPill(
            key: ValueKey('search-scope-${scope.name}'),
            label: label(scope),
            selected: cubit.scope == scope,
            onTap: () => onScope(scope),
          ),
      ],
    );
  }
}

/// The search did not go through: why, and a way to try again.
class SearchFailed extends StatelessWidget {
  const SearchFailed({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  static const _noAnswer = {
    AppStrings.noInternetError,
    AppStrings.timeoutError,
    AppStrings.defaultError,
  };

  @override
  Widget build(BuildContext context) => AppEmptyState(
        message: context.tr(
          _noAnswer.contains(message)
              ? "The search didn't go through. Check your internet connection and try again."
              : message,
        ),
        action: AppButton.secondary(
          key: const ValueKey('search-retry'),
          icon: Icons.refresh_rounded,
          label: context.tr('Retry'),
          onPressed: onRetry,
        ),
      );
}

/// Photo, name, specialty and workplace; opens the profile.
class SearchDoctorRow extends StatelessWidget {
  const SearchDoctorRow({super.key, required this.doctor, required this.onTap});

  final DoctorModel doctor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final about = [
      doctor.specialty?.trim() ?? '',
      doctor.workingplace?.trim() ?? '',
    ].where((part) => part.isNotEmpty).join(' · ');
    return _Row(
      onTap: onTap,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppDoctorName(doctor: doctor),
              if (about.isNotEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 46),
                  child: Text(
                    about,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.secondary.copyWith(color: t.muted),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpace.sm),
        Icon(Icons.chevron_right_rounded, color: t.muted, size: 20),
      ],
    );
  }
}

/// The start of a dose; a press opens all of it.
class SearchDoseRow extends StatelessWidget {
  const SearchDoseRow({super.key, required this.dose, this.onChanged});

  final SearchDataForDosesModelResponse dose;

  /// The doctor changed a dose of their own: search again.
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final about = _plain(dose.description);
    final text = _plain(dose.dose);
    final mine = ownDoseStatus(context, dose);
    return _Row(
      key: ValueKey('search-${dose.mine ? 'own-dose' : 'dose'}-${dose.id}'),
      onTap: () => showDose(context, dose, onChanged: onChanged),
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: t.primarySoft,
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          child: Text(
            'Rx',
            style: AppText.secondary.copyWith(
              color: t.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text.rich(
                TextSpan(
                  text: dose.title?.trim() ?? '',
                  style: AppText.table.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w600,
                  ),
                  children: [
                    if (about.isNotEmpty)
                      TextSpan(
                        text: '  ·  $about',
                        style: AppText.secondary.copyWith(color: t.muted),
                      ),
                  ],
                ),
                textDirection: _directionOf('${dose.title}'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (text.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  text,
                  textDirection: _directionOf(text),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.secondary.copyWith(color: t.inkSoft),
                ),
              ],
              if (mine != null) ...[
                const SizedBox(height: 2),
                Text(
                  mine,
                  style: AppText.caption.copyWith(
                    color: dose.status == 'sent_back'
                        ? t.warningText
                        : t.primaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: AppSpace.sm),
        Icon(Icons.chevron_right_rounded, color: t.muted, size: 20),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({super.key, required this.onTap, required this.children});

  final VoidCallback onTap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        hoverColor: t.rowHover,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: t.divider)),
          ),
          child: Row(children: children),
        ),
      ),
    );
  }
}

/// An English dose on an Arabic page reads left to right, otherwise its
/// numbers move: "7.5 mg every 24 h" would show as "mg every 24 h 7.5".
TextDirection _directionOf(String text) =>
    isArabic(text) ? TextDirection.rtl : TextDirection.ltr;

/// Doses are written in the panel, sometimes with formatting.
String _plain(String? text) {
  final written = text?.trim() ?? '';
  if (!written.contains(RegExp('[<&]'))) return written;
  final spaced = written.replaceAllMapped(
    RegExp(r'</(p|div|li|h\d|tr)>|<br\s*/?>', caseSensitive: false),
    (tag) => '${tag[0]}\n',
  );
  return (parse(spaced).body?.text ?? written)
      .replaceAll(RegExp(r'\n\s*\n+'), '\n')
      .trim();
}

/// The whole dose, with a button to copy it: a sheet on the phone, a window
/// in the middle on a wide screen.
Future<void> showDose(
  BuildContext context,
  SearchDataForDosesModelResponse dose, {
  VoidCallback? onChanged,
}) =>
    showAppSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _DoseDetails(dose: dose, onChanged: onChanged),
    );

class _DoseDetails extends StatefulWidget {
  const _DoseDetails({required this.dose, this.onChanged});

  final SearchDataForDosesModelResponse dose;
  final VoidCallback? onChanged;

  @override
  State<_DoseDetails> createState() => _DoseDetailsState();
}

class _DoseDetailsState extends State<_DoseDetails> {
  bool _copied = false;

  Future<void> _copy() async {
    final dose = widget.dose;
    await Clipboard.setData(
      ClipboardData(
        text: [
          dose.title?.trim() ?? '',
          _plain(dose.description),
          _plain(dose.dose),
        ].where((part) => part.isNotEmpty).join('\n'),
      ),
    );
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final dose = widget.dose;
    final about = dose.description?.trim() ?? '';
    final text = dose.dose?.trim() ?? '';
    return Material(
      key: const ValueKey('dose-details'),
      color: t.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      dose.title?.trim() ?? '',
                      textDirection: _directionOf('${dose.title}'),
                      style: AppText.cardTitle.copyWith(color: t.ink),
                    ),
                  ),
                  const SizedBox(width: 12),
                  AppIconButton(
                    icon: Icons.close_rounded,
                    tooltip: context.tr('Close'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: SelectionArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (about.isNotEmpty) ...[
                        Directionality(
                          textDirection: _directionOf(about),
                          child: HtmlWidget(
                            about,
                            textStyle: AppText.secondary.copyWith(
                              color: t.muted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Directionality(
                        textDirection: _directionOf(text),
                        child: HtmlWidget(
                          text,
                          textStyle: AppText.body.copyWith(color: t.ink),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (dose.mine && dose.id != null && mayWriteOwnDoses())
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: OwnDoseActions(
                  dose: dose,
                  onDone: () {
                    Navigator.of(context).pop();
                    widget.onChanged?.call();
                  },
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: AppButton(
                key: const ValueKey('dose-copy'),
                expand: true,
                icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
                label: context.tr(_copied ? AppStrings.copied : AppStrings.copy),
                onPressed: _copy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
