import 'package:egy_akin/app/theme/new_look/new_look.dart';
import '../../../../exports.dart';

class AddCommentField extends StatelessWidget {
  const AddCommentField({
    super.key,
    required this.size,
    required this.cubit,
    required this.currentDoctorModel,
    required this.accountVerification,
    required this.postModel,
    required this.isSyndicateCardRequired,
  });

  final Size size;
  final PostDetailsCubit cubit;
  final DoctorModel currentDoctorModel;
  final bool accountVerification;
  final PostModel postModel;
  final String isSyndicateCardRequired;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostDetailsCubit, PostDetailsState>(
      builder: (context, state) {
        return state.maybeWhen(
          orElse: () {
            return Container(
              height: size.height * 0.13,
              width: double.infinity,
              decoration: BoxDecoration(
                color: context.nl.surface,
                border: Border(
                    top: BorderSide(
                  color: context.nl.hairline,
                )),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: CustomTextFormField(
                        title: context.tr(AppStrings.addComment),

                        textInputType: TextInputType.text,
                        enableSuggestions: true,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(255),
                        ],
                        onChanged: (val) {
                          cubit.newComment = val;
                        },
                        onFieldSubmitted: (val) {},
                        textInputAction: TextInputAction.done,
                        validator: (val) {
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    // controller.newComment.value.trim() == ''
                    //     ? const SizedBox.shrink()
                    //     :
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(tooltip: context.tr(AppStrings.send),
                          style: IconButton.styleFrom(
                            backgroundColor: context.nl.accent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          onPressed: () {},
                          icon: Icon(
                            Icons.send_rounded,
                            size: 20,
                            color: context.nl.onAccent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
          loading: () {
            return const SizedBox.shrink();
          },
          loaded: (comments) {
            return Container(
              height: size.height * 0.13,
              width: double.infinity,
              decoration: BoxDecoration(
                color: context.nl.surface,
                border: Border(
                    top: BorderSide(
                  color: context.nl.hairline,
                )),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: CustomTextFormField(
                        title: context.tr(AppStrings.addComment),

                        textInputType: TextInputType.text,
                        enableSuggestions: true,
                        onChanged: (val) {
                          cubit.newComment = val;
                        },
                        onFieldSubmitted: (val) {
                          if (!accountVerification) {
                            showCustomDialog(
                              context: context,
                              title: context.tr(AppStrings.emailVerification),
                              description: context.tr(AppStrings.toAddCommentYouMustVerifyYourEmailAddress),
                              noColoredButtonOnTap: () {
                                Navigator.of(context).pop();
                              },
                              coloredButtonText: context.tr(AppStrings.verify),
                              noColoredButtonText: context.tr(AppStrings.cancel),

                              coloredButtonOnTap: () {
                                Navigator.of(context).pop();
                                navigatorKey.currentState?.pushNamed(
                                  AppRoutes.emailVerification,
                                  arguments:
                                      AppRoutesArgs.emailVerificationRouteArgs(
                                          currentDoctorModel:
                                              currentDoctorModel),
                                );
                              },
                            );
                          }
                          if (accountVerification &&
                              isSyndicateCardRequired != 'Required' &&
                              isSyndicateCardRequired != 'Pending') {
                            cubit.addCommentOnPost(postModel.id.toString());
                          } else {
                            if (isSyndicateCardRequired != 'Required' &&
                                isSyndicateCardRequired != 'Pending') {
                              showCustomDialog(
                                context: context,
                                title: context.tr(AppStrings.emailVerification),
                                description: context.tr(AppStrings.toAddCommentYouMustVerifyYourEmailAddress),
                                noColoredButtonOnTap: () {
                                  Navigator.of(context).pop();
                                },
                                coloredButtonText: context.tr(AppStrings.verify),
                                noColoredButtonText: context.tr(AppStrings.cancel),
                                coloredButtonOnTap: () {
                                  Navigator.of(context).pop();
                                  navigatorKey.currentState?.pushNamed(
                                    AppRoutes.emailVerification,
                                    arguments: AppRoutesArgs
                                        .emailVerificationRouteArgs(
                                            currentDoctorModel:
                                                currentDoctorModel),
                                  );
                                },
                              );
                            }
                          }
                          if (accountVerification &&
                              (isSyndicateCardRequired == 'Required' ||
                                  isSyndicateCardRequired == 'Pending')) {
                            showCustomDialog(
                              context: context,
                              title: context.tr(AppStrings.syndicateCardVerification),
                              description:
                                  context.tr(AppStrings.toAddCommentYouMustVerifyYourSyndicateCard),
                              noColoredButtonOnTap: () {
                                Navigator.of(context).pop();
                              },
                              coloredButtonText: context.tr(AppStrings.ok), 
                              noColoredButtonText: '',
                              isNoColorShow: true,
                              coloredButtonOnTap: () {
                                Navigator.of(context).pop();
                              },
                            );
                          }
                        },
                        textInputAction: TextInputAction.done,
                        validator: (val) {
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    // controller.newComment.value.trim() == ''
                    //     ? const SizedBox.shrink()
                    //     :
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(tooltip: context.tr(AppStrings.send),
                          style: IconButton.styleFrom(
                            backgroundColor: context.nl.accent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          onPressed: () {
                            if (!accountVerification) {
                              showCustomDialog(
                                context: context,
                                title: context.tr(AppStrings.emailVerification),
                                description: context.tr(AppStrings.toAddCommentYouMustVerifyYourEmailAddress),
                                noColoredButtonOnTap: () {
                                  Navigator.of(context).pop();
                                },
                                coloredButtonText: context.tr(AppStrings.verify),
                                noColoredButtonText: context.tr(AppStrings.cancel),
                                coloredButtonOnTap: () {
                                  Navigator.of(context).pop();
                                  navigatorKey.currentState?.pushNamed(
                                    AppRoutes.emailVerification,
                                    arguments: AppRoutesArgs
                                        .emailVerificationRouteArgs(
                                            currentDoctorModel:
                                                currentDoctorModel),
                                  );
                                },
                              );
                            }
                            if (accountVerification &&
                                isSyndicateCardRequired != 'Required' &&
                                isSyndicateCardRequired != 'Pending') {
                              cubit.addCommentOnPost(postModel.id.toString());
                            } else {
                              if (isSyndicateCardRequired != 'Required' &&
                                  isSyndicateCardRequired != 'Pending') {
                                showCustomDialog(
                                  context: context,
                                  title: context.tr(AppStrings.emailVerification),
                                  description: context.tr(AppStrings.toAddCommentYouMustVerifyYourEmailAddress),
                                  noColoredButtonOnTap: () {
                                    Navigator.of(context).pop();
                                  },
                                  coloredButtonText: context.tr(AppStrings.verify),
                                  noColoredButtonText: context.tr(AppStrings.cancel),

                                  coloredButtonOnTap: () {
                                    Navigator.of(context).pop();
                                    navigatorKey.currentState?.pushNamed(
                                      AppRoutes.emailVerification,
                                      arguments: AppRoutesArgs
                                          .emailVerificationRouteArgs(
                                              currentDoctorModel:
                                                  currentDoctorModel),
                                    );
                                  },
                                );
                              }
                            }
                            if (accountVerification &&
                                (isSyndicateCardRequired == 'Required' ||
                                    isSyndicateCardRequired == 'Pending')) {
                              showCustomDialog(
                                context: context,
                                title: context.tr(AppStrings.syndicateCardVerification),
                                description:
                                    context.tr(AppStrings.toAddCommentYouMustVerifyYourSyndicateCard),
                                noColoredButtonOnTap: () {
                                  Navigator.of(context).pop();
                                },
                                coloredButtonText: context.tr(AppStrings.ok), 
                                noColoredButtonText: '',
                                isNoColorShow: true,
                                coloredButtonOnTap: () {
                                  Navigator.of(context).pop();
                                },
                              );
                            }
                          },
                          icon: Icon(
                            Icons.send_rounded,
                            size: 20,
                            color: context.nl.onAccent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
