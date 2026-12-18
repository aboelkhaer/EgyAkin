import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/home_patients_tab.dart';

/// Desktop sidebar Patients: same list as the home Patients tab, shown as a
/// content route next to the shell (like Community / Profile), not a
/// full-window takeover.
class DesktopPatientsPage extends StatelessWidget {
  const DesktopPatientsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final homeCubit = resolveHomeCubit();
    return BlocProvider.value(
      value: homeCubit,
      child: Material(
        color: context.tokens.page,
        child: HomePatientsTab(cubit: homeCubit),
      ),
    );
  }
}
