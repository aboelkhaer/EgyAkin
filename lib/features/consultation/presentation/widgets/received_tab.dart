import 'package:egy_akin/app/shared/widgets/no_access_view.dart';
import 'package:egy_akin/app/shared/widgets/load_error_view.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/consultation_filter.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/consultation_list.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../exports.dart';

class ReceivedTab extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  final ConsultationStatusFilter status;
  final String query;

  const ReceivedTab({
    super.key,
    required this.currentDoctorModel,
    required this.homeDataModel,
    this.status = ConsultationStatusFilter.all,
    this.query = '',
  });

  @override
  State<ReceivedTab> createState() => _ReceivedTabState();
}

class _ReceivedTabState extends State<ReceivedTab> {
  @override
  void initState() {
    super.initState();
    context.read<ConsultationCubit>().getReceivedConsultations();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = HomeDashboardColors.primary(isDark);

        return BlocConsumer<ConsultationCubit, ConsultationState>(
          listener: (context, state) {
            state.maybeWhen(
              orElse: () {},
              error: (message) {
                // An empty list says it in its place.
                if (ConsultationCubit.get(
                  context,
                ).receivedConsultations.isEmpty)
                  return;
                customSnackBar(context: context, message: message);
              },
            );
          },
          builder: (context, state) {
            final cubit = ConsultationCubit.get(context);
            if (cubit.isLoadingReceived &&
                cubit.receivedConsultations.isEmpty) {
              return Center(
                child: SizedBox(
                  width: 28.w,
                  height: 28.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: primary,
                  ),
                ),
              );
            }
            final error = cubit.receivedError;
            if (error != null && cubit.receivedConsultations.isEmpty) {
              final closed = NoAccessView.ofAccount(
                context,
                needsCard: 'Verify your syndicate card to use consultations.',
              );
              if (closed != null) return SingleChildScrollView(child: closed);
              return LoadErrorView(
                message: error,
                onRetry: cubit.getReceivedConsultations,
              );
            }
            return RefreshIndicator(
              color: primary,
              onRefresh: () async {
                context.read<ConsultationCubit>().getReceivedConsultations();
              },
              child: ConsultationList(
                consultations: filterConsultations(
                  cubit.receivedConsultations,
                  status: widget.status,
                  query: widget.query,
                ),
                isFiltered: cubit.receivedConsultations.isNotEmpty,
                currentDoctorModel: widget.currentDoctorModel,
                homeDataModel: widget.homeDataModel,
                isReceivedConsultation: true,
                isDarkMode: isDark,
              ),
            );
          },
        );
      },
    );
  }
}
