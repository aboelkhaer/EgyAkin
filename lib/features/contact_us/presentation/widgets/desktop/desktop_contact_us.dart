import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/contact_us/presentation/cubit/contact_us_state.dart';

import '../../../../../exports.dart';

/// Desktop contact us: the feedback form with the support email and
/// website beside it (above it when the window is narrow).
class DesktopContactUs extends StatelessWidget {
  const DesktopContactUs({super.key, required this.onOpenUrl});

  /// Opens a `mailto:` or web link, as the phone page does.
  final ValueChanged<String> onOpenUrl;

  static const double _maxWidth = 880;
  static const double _sideWidth = 300;
  static const double _twoColumnMinWidth = 720;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final title = context.tr(AppStrings.contactUs);
    return AppPageBody(
      title: title,
      subtitle: Text(
        context.tr(AppStrings.getInTouch),
        style: AppText.secondary.copyWith(color: t.muted),
      ),
      breadcrumbs: [
        AppBreadcrumb(
          context.tr(AppStrings.settingsAndMore),
          onTap: () => Navigator.of(context).maybePop(),
        ),
        AppBreadcrumb(title),
      ],
      maxWidth: _maxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final support = _SupportCard(onOpenUrl: onOpenUrl);
              const form = _FeedbackCard();
              if (constraints.maxWidth >= _twoColumnMinWidth) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(child: form),
                    const SizedBox(width: AppSpace.xl),
                    SizedBox(width: _sideWidth, child: support),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  form,
                  const SizedBox(height: AppSpace.lg),
                  support,
                ],
              );
            },
          ),
          const SizedBox(height: AppSpace.lg),
          Text(
            context.tr(AppStrings.disclaimerText),
            style: AppText.caption.copyWith(color: t.muted),
          ),
        ],
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final cubit = ContactUsCubit.get(context);
    return AppCard(
      key: const ValueKey('contact-feedback-card'),
      child: Form(
        key: cubit.formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr(AppStrings.contactUsSendFeedback),
              style: AppText.cardTitle.copyWith(color: t.ink),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              context.tr(AppStrings.contactUsFeedbackHint),
              style: AppText.secondary.copyWith(color: t.muted),
            ),
            const SizedBox(height: AppSpace.lg),
            CustomTextFormField(
              key: const ValueKey('contact-feedback'),
              title: '${context.tr(AppStrings.content)} *',
              textInputType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              minLines: 6,
              maxLines: 10,
              maxLength: feedbackMaxLength,
              showCounter: true,
              onChanged: (value) => cubit.feedback = value,
              validator: (value) =>
                  AppValidators.fieldsIsEmptyValidation(value!),
            ),
            const SizedBox(height: AppSpace.lg),
            BlocConsumer<ContactUsCubit, ContactUsState>(
              listener: (context, state) {
                state.maybeWhen(
                  orElse: () {},
                  loaded: (message) {
                    // Sent: nothing to ask about.
                    final navigator = Navigator.of(context);
                    if (navigator.canPop()) navigator.pop();
                    customSnackBar(
                      context: context,
                      message: context.tr(message),
                    );
                  },
                  error: (message) =>
                      customSnackBar(context: context, message: message),
                );
              },
              builder: (context, state) => ValueListenableBuilder<String>(
                valueListenable: cubit.feedbackText,
                builder: (context, text, _) {
                  final empty = text.trim().isEmpty;
                  return Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpace.md,
                    runSpacing: AppSpace.sm,
                    children: [
                      NLMissingLine([
                        if (empty) context.tr(AppStrings.content),
                      ]),
                      AppButton(
                        key: const ValueKey('contact-send'),
                        label: context.tr(AppStrings.send),
                        icon: Icons.send_rounded,
                        isLoading: state.maybeWhen(
                          loading: () => true,
                          orElse: () => false,
                        ),
                        onPressed: empty ? null : cubit.addContactUs,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard({required this.onOpenUrl});

  final ValueChanged<String> onOpenUrl;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      key: const ValueKey('contact-support-card'),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(AppStrings.support),
                  style: AppText.cardTitle.copyWith(color: t.ink),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  context.tr(AppStrings.contactUsText),
                  style: AppText.secondary.copyWith(color: t.muted),
                ),
              ],
            ),
          ),
          AppListRow(
            key: const ValueKey('contact-email'),
            leading: Icon(Icons.email_outlined, size: 20, color: t.primary),
            title: context.tr(AppStrings.contactUsEmailSupport),
            subtitle: SupportContact.email,
            onTap: () => onOpenUrl(SupportContact.mailLink),
          ),
          AppListRow(
            key: const ValueKey('contact-website'),
            leading: Icon(Icons.language_outlined, size: 20, color: t.primary),
            title: context.tr(AppStrings.contactUsVisitWebsite),
            subtitle: 'egyakin.com',
            onTap: () => onOpenUrl(AppStrings.contactUsWebsiteUrl),
            showDivider: false,
          ),
        ],
      ),
    );
  }
}
