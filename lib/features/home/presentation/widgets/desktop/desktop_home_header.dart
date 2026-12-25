import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:intl/intl.dart';

/// Greeting with today's date, a search field that opens the patient search
/// and the notifications button.
class DesktopHomeHeader extends StatelessWidget {
  const DesktopHomeHeader({
    super.key,
    required this.doctor,
    required this.cardApproved,
    required this.hasUnreadNotifications,
    required this.onSearch,
    required this.onNotifications,
  });

  final DoctorModel doctor;

  /// "Dr." only with an approved card, as everywhere else.
  final bool cardApproved;
  final bool hasUnreadNotifications;
  final VoidCallback onSearch;
  final VoidCallback onNotifications;

  String _greeting(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = context.tr(
      hour < 12
          ? AppStrings.goodMorning
          : hour < 17
          ? AppStrings.goodAfternoon
          : AppStrings.goodEvening,
    );
    final name = doctor.firstName?.trim() ?? '';
    return name.isEmpty ? greeting : context
            .tr(
              cardApproved ? '{greeting}, Dr. {name}' : '{greeting}, {name}',
            )
            .replaceAll('{greeting}', greeting)
            .replaceAll('{name}', name);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final locale = context.currentLocale?.languageCode ?? 'en';
    return LayoutBuilder(
      builder: (context, constraints) {
    // Search and bell sit at the end edge, in line with the KPI tiles.
    final searchWidth = (constraints.maxWidth * 0.3).clamp(220.0, 340.0);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                // The app writes numbers in Latin digits, in Arabic too.
                (DateFormat('EEEE, d MMMM y', locale)..useNativeDigits = false)
                    .format(DateTime.now()),
                style: AppText.secondary.copyWith(color: t.muted),
              ),
              const SizedBox(height: 2),
              Text(
                _greeting(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.pageTitle.copyWith(color: t.ink),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpace.lg),
        SizedBox(
          width: searchWidth,
          child: _SearchField(onTap: onSearch),
        ),
        const SizedBox(width: AppSpace.md),
        AppIconButton(
          icon: Icons.notifications_none_rounded,
          tooltip: context.tr(AppStrings.notification),
          showDot: hasUnreadNotifications,
          onPressed: onNotifications,
        ),
      ],
    );
      },
    );
  }
}

/// Looks like a text field; a click opens the search page.
class _SearchField extends StatelessWidget {
  const _SearchField({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final label = context.tr(
                signedInIsCommunityOnly()
                    ? AppStrings.searchDoctorsAndDoses
                    : AppStrings.searchPatientsDoctorsAndDoses,
              );
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: t.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: BorderSide(color: t.inputBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          hoverColor: t.rowHover,
          child: SizedBox(
            height: AppSize.control,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, size: 20, color: t.muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.table.copyWith(color: t.muted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
