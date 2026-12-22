import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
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
    final type = context.nlType;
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
        final field = NLTextField(
          key: ValueKey('find-id-${s.typeKey}'),
          label: s.type.nameFor(lang),
          initialValue: s.idValue,
          ltr: true,
          keyboardType: s.typeKey == 'passport'
              ? TextInputType.text
              : TextInputType.number,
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
              Text(
                context.tr('No file has this ID.'),
                key: const ValueKey('find-none'),
                style: type.label.copyWith(color: c.text),
              ),
              const SizedBox(height: 10),
              NLPrimaryButton(
                key: const ValueKey('find-new'),
                label: context.tr('New patient with this ID'),
                onPressed: () => onNewPatient(s.typeKey, s.idValue),
              ),
            ],
          ),
          LookupStatus.throttled => NLNotice(
            text: context.tr('Too many searches. Try again in a minute.'),
            kind: NLNoticeKind.warning,
            icon: Icons.hourglass_bottom_rounded,
          ),
          LookupStatus.failed => NLNotice(
            text: context.tr("Couldn't load. Try again."),
            kind: NLNoticeKind.warning,
            icon: Icons.warning_amber_rounded,
          ),
          _ => null,
        };
        final logged = NLNotice(
          text: context.tr('ID searches are logged.'),
          kind: NLNoticeKind.info,
          icon: Icons.lock_outline_rounded,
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
                    Expanded(
                      child: NLCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            segmented,
                            const SizedBox(height: 16),
                            field,
                            const SizedBox(height: 16),
                            logged,
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: NLCard(
                        key: const ValueKey('find-result-panel'),
                        child:
                            result ??
                            Row(
                              children: [
                                Icon(
                                  Icons.search_rounded,
                                  color: c.muted,
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    context.tr(
                                      'Type the full ID. The search starts by itself and the file shows here.',
                                    ),
                                    key: const ValueKey('find-idle'),
                                    style: type.small.copyWith(color: c.muted),
                                  ),
                                ),
                              ],
                            ),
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
              segmented,
              const SizedBox(height: 14),
              field,
              const SizedBox(height: 14),
              result ?? const SizedBox.shrink(),
              const SizedBox(height: 14),
              logged,
            ],
          ),
        );
      },
    );
  }
}
