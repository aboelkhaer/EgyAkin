import 'package:egy_akin/app/shared/widgets/no_access_view.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_form/presentation/widgets/id_number_field.dart';
import 'add_patient_v4_cubit.dart';
import 'add_patient_v4_screen.dart';

/// Find patient by ID (spec 2.3): the same lookup as add patient, a card
/// without identity, or "New patient with this ID". Needs an
/// [AddPatientV4Cubit]. Reached from the home Tools entry (P2-F6).
class FindPatientScreen extends StatelessWidget {
  const FindPatientScreen({
    super.key,
    required this.onOpenFile,
    required this.onNewPatient,
    this.notice,
  });

  /// Shown above the search, e.g. the data assistant banner.
  final Widget? notice;

  final ValueChanged<String> onOpenFile;

  /// ID type key and value, to start add patient with them.
  final void Function(String typeKey, String value) onNewPatient;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final lang = context.currentLocale?.languageCode ?? 'en';
    return BlocBuilder<AddPatientV4Cubit, AddPatientV4State>(
      builder: (context, s) {
        final cubit = context.read<AddPatientV4Cubit>();
        final segmented = NLSegmented(
          key: const ValueKey('find-type'),
          options: [for (final t in s.types) t.nameFor(lang)],
          selected: s.types.indexWhere((t) => t.key == s.typeKey),
          onSelect: (i) => cubit.setType(s.types[i].key),
        );
        final field = IdNumberField.of(
          s.type,
          key: ValueKey('find-id-${s.typeKey}'),
          label: s.type.nameFor(lang),
          initialValue: s.idValue,
          autofocus: true,
          onChanged: cubit.setId,
        );
        final Widget? result = switch (s.lookup) {
          LookupStatus.checking => const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
          LookupStatus.found when s.card != null => ExistingFileCard(
            card: s.card!,
            onOpen: () {
              cubit.openedExisting();
              onOpenFile(s.card!.patientId);
            },
          ),
          LookupStatus.none => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (s.phoneShared) ...[
                NLNotice(
                  key: const ValueKey('find-phone-shared'),
                  text: context.tr(
                    'Another file has this phone. Check it is not the same patient.',
                  ),
                  icon: Icons.warning_amber_rounded,
                ),
                if (s.card case final card? when card.isOwner) ...[
                  const SizedBox(height: 10),
                  ExistingFileCard(
                    card: card,
                    onOpen: () {
                      cubit.openedExisting();
                      onOpenFile(card.patientId);
                    },
                  ),
                ],
              ] else
                _Line(
                  key: const ValueKey('find-none'),
                  icon: Icons.person_search_outlined,
                  text: context.tr(
                    s.type.unique
                        ? 'No file has this ID.'
                        : 'No file has this phone number.',
                  ),
                  strong: true,
                ),
              const SizedBox(height: 14),
              NLPrimaryButton(
                key: const ValueKey('find-new'),
                icon: Icons.person_add_alt_rounded,
                label: context.tr(
                  s.type.unique
                      ? 'New patient with this ID'
                      : 'New patient with this phone number',
                ),
                onPressed: () => onNewPatient(s.typeKey, s.idValue),
              ),
            ],
          ),
          LookupStatus.throttled => NLNotice(
            text:
                s.lookupMessage ??
                context.tr('Too many searches. Try again in a minute.'),
            kind: NLNoticeKind.warning,
            icon: Icons.hourglass_bottom_rounded,
          ),
          LookupStatus.failed =>
            NoAccessView.ofAccount(
                  context,
                  needsCard:
                      'You can search after your syndicate card is approved.',
                ) ??
                LookupFailedNotice(onRetry: cubit.retryLookup),
          _ => null,
        };
        final idle = _Line(
          key: const ValueKey('find-idle'),
          icon: Icons.search_rounded,
          text: context.tr(
            'Type the full ID. The search starts by itself and the file shows here.',
          ),
        );
        final logged = _Line(
          icon: Icons.lock_outline_rounded,
          text: context.tr('ID searches are logged.'),
        );
        final search = NLCard(
          padding: EdgeInsets.all(context.isDesktopLayout ? 24 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              segmented,
              const SizedBox(height: 16),
              field,
              const SizedBox(height: 14),
              Divider(height: 1, color: c.hairline),
              const SizedBox(height: 14),
              logged,
            ],
          ),
        );

        if (context.isDesktopLayout) {
          // Desktop: the search on one side, what it found on the other.
          return NLPageScaffold(
            title: context.tr('Find patient'),
            desktopMaxWidth: ContentWidth.wide,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (notice != null) ...[notice!, const SizedBox(height: 16)],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: search),
                    const SizedBox(width: 24),
                    Expanded(
                      child: NLCard(
                        key: const ValueKey('find-result-panel'),
                        child: result ?? idle,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }

        return NLPageScaffold(
          title: context.tr('Find patient'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (notice != null) ...[notice!, const SizedBox(height: 14)],
              search,
              const SizedBox(height: 14),
              // Found files and notices have their own panel.
              switch (s.lookup) {
                LookupStatus.none => NLCard(
                  padding: const EdgeInsets.all(16),
                  child: result!,
                ),
                _ =>
                  result ??
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: idle,
                      ),
              },
            ],
          ),
        );
      },
    );
  }
}

/// A quiet line of the page: an icon and a sentence.
class _Line extends StatelessWidget {
  const _Line({
    super.key,
    required this.icon,
    required this.text,
    this.strong = false,
  });

  final IconData icon;
  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: strong ? c.text : c.muted),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: strong
                ? context.nlType.label.copyWith(color: c.text)
                : context.nlType.small.copyWith(color: c.muted),
          ),
        ),
      ],
    );
  }
}
