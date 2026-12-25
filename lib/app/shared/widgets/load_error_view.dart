import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/constants/app_strings.dart';
import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:egy_akin/app/shared/widgets/desktop/app_button.dart';
import 'package:flutter/material.dart';

/// Shown in place of a page's content when its first load failed, so the
/// page does not keep showing a loading state. [onRetry] loads it again.
class LoadErrorView extends StatelessWidget {
  const LoadErrorView({
    super.key,
    this.message,
    required this.onRetry,
    this.showBack = false,
    this.retryLabel = AppStrings.tryAgain,
  });

  /// The error from the server. A generic line is shown when empty.
  final String? message;
  final VoidCallback onRetry;

  /// Adds a back button at the top start, for full screen pages whose own
  /// header is part of the content that failed to load.
  final bool showBack;

  /// Where trying again makes no sense, what the button does instead.
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final detail = (message ?? '').trim();
    final body = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            key: const ValueKey('load-error-view'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: t.dangerSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.cloud_off_rounded,
                  color: t.danger,
                  size: 26,
                ),
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                context.tr(AppStrings.somethingWentWrong),
                textAlign: TextAlign.center,
                style: AppText.cardTitle.copyWith(color: t.ink),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                detail.isEmpty
                    ? context.tr(AppStrings.checkConnectionAndRetry)
                    : context.tr(detail),
                textAlign: TextAlign.center,
                style: AppText.secondary.copyWith(color: t.muted),
              ),
              const SizedBox(height: AppSpace.lg),
              AppButton.secondary(
                key: const ValueKey('load-error-retry'),
                label: context.tr(retryLabel),
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
    if (!showBack || PageTrail.isShown(context)) return body;
    return SafeArea(
      child: Stack(
        children: [
          Positioned.fill(child: body),
          PositionedDirectional(
            top: AppSpace.sm,
            start: AppSpace.sm,
            child: BackButton(color: t.ink),
          ),
        ],
      ),
    );
  }
}
