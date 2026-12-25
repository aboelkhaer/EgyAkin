import 'dart:io';

import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';

/// Desktop create/update group form: details on one side, the two images on
/// the other, stacked when the content is narrow.
class DesktopGroupForm extends StatefulWidget {
  const DesktopGroupForm({
    super.key,
    required this.group,
    required this.privacy,
    required this.cover,
    required this.image,
    required this.isPickingCover,
    required this.isPickingImage,
    required this.isSubmitting,
    this.missing = const [],
    required this.onTitleChanged,
    required this.onDescriptionChanged,
    required this.onPrivacyChanged,
    required this.onPickCover,
    required this.onPickImage,
    required this.onSubmit,
    required this.onCancel,
  });

  /// The group being edited; null for a new one.
  final GroupModel? group;
  final GroupPrivacy privacy;

  /// Images picked in this session, in place of the saved ones.
  final File? cover;
  final File? image;
  final bool isPickingCover;
  final bool isPickingImage;
  final bool isSubmitting;

  /// Required things still empty; the button waits for them.
  final List<String> missing;
  final ValueChanged<String> onTitleChanged;
  final ValueChanged<String> onDescriptionChanged;
  final ValueChanged<GroupPrivacy> onPrivacyChanged;
  final VoidCallback onPickCover;
  final VoidCallback onPickImage;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;

  static const double maxWidth = 1100;
  static const int maxDescription = 500;

  @override
  State<DesktopGroupForm> createState() => _DesktopGroupFormState();
}

class _DesktopGroupFormState extends State<DesktopGroupForm> {
  late final _title = TextEditingController(text: widget.group?.name);
  late final _description = TextEditingController(
    text: widget.group?.description,
  );

  bool get _isNew => widget.group == null;

  /// Its members wrote for the group only.
  bool get _staysPrivate => widget.group?.privacy == GroupPrivacy.private.name;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(
      absorbing: widget.isSubmitting,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final details = _details(context);
          final images = _images(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (constraints.maxWidth >= 760)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: details),
                    const SizedBox(width: AppSpace.lg),
                    Expanded(child: images),
                  ],
                )
              else ...[
                details,
                const SizedBox(height: AppSpace.lg),
                images,
              ],
              const SizedBox(height: AppSpace.lg),
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: AppSpace.sm,
                children: [
                  if (!widget.isSubmitting) NLMissingLine(widget.missing),
                  AppButton.secondary(
                    label: context.tr(AppStrings.cancel),
                    icon: Icons.close_rounded,
                    onPressed: widget.onCancel,
                  ),
                  AppButton(
                    key: const ValueKey('group-submit'),
                    label: context.tr(
                      widget.isSubmitting
                          ? (_isNew
                                ? AppStrings.creatingEllipsis
                                : AppStrings.updatingEllipsis)
                          : (_isNew ? AppStrings.create : AppStrings.update),
                    ),
                    icon: Icons.check_rounded,
                    isLoading: widget.isSubmitting,
                    onPressed: widget.missing.isEmpty ? widget.onSubmit : null,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _details(BuildContext context) {
    final t = context.tokens;
    return AppSectionCard(
      title: context.tr(AppStrings.groupDetails),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppFieldLabel(
              label: context.tr(AppStrings.title),
              isRequired: true,
              child: CustomTextFormField(
                key: const ValueKey('group-title'),
                title: context.tr(AppStrings.title),
                textFormFieldController: _title,
                textInputType: TextInputType.text,
                validator: (_) => null,
                onChanged: widget.onTitleChanged,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            AppFieldLabel(
              label: context.tr(AppStrings.description),
              child: CustomTextFormField(
                key: const ValueKey('group-description'),
                title: context.tr(AppStrings.description),
                textFormFieldController: _description,
                textInputType: TextInputType.multiline,
                minLines: 5,
                maxLines: 8,
                maxLength: DesktopGroupForm.maxDescription,
                validator: (_) => null,
                onChanged: widget.onDescriptionChanged,
              ),
            ),
            const SizedBox(height: 6),
            ListenableBuilder(
              listenable: _description,
              builder: (_, __) => Text(
                '${_description.text.length} / ${DesktopGroupForm.maxDescription}',
                textAlign: TextAlign.end,
                style: AppText.caption.copyWith(color: t.muted),
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            AppFieldLabel(
              label: context.tr(AppStrings.privacy),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!_staysPrivate) ...[
                      _privacy(
                      context,
                      GroupPrivacy.public,
                      AppStrings.public,
                      AppStrings.anyoneCanFindAndJoin,
                      ),
                      const SizedBox(width: AppSpace.md),
                    ],
                    _privacy(
                      context,
                      GroupPrivacy.private,
                      AppStrings.private,
                      AppStrings.membersJoinByInvite,
                    ),
                  ],
                ),
              ),
            ),
            if (_staysPrivate) ...[
              const SizedBox(height: AppSpace.sm),
              Text(
                context.tr(AppStrings.groupStaysPrivate),
                key: const ValueKey('group-stays-private'),
                style: AppText.secondary.copyWith(color: t.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _privacy(
    BuildContext context,
    GroupPrivacy value,
    String title,
    String subtitle,
  ) {
    final t = context.tokens;
    final selected = widget.privacy == value;
    return Expanded(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: Material(
          color: selected ? t.primarySoft : t.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: selected ? t.primary : t.inputBorder,
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('privacy-${value.name}'),
            onTap: () => widget.onPrivacyChanged(value),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NLRadioMark(selected: selected, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr(title),
                          style: AppText.table.copyWith(
                            color: t.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          context.tr(subtitle),
                          style: AppText.secondary.copyWith(color: t.muted),
                        ),
                      ],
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

  Widget _images(BuildContext context) {
    final t = context.tokens;
    return AppSectionCard(
      title: context.tr(AppStrings.imagesTitle),
      trailing: _isNew
          ? Text(
              context.tr(AppStrings.bothImagesOptional),
              style: AppText.secondary.copyWith(color: t.muted),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppFieldLabel(
              label: context.tr(AppStrings.coverImage),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 190,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _preview(
                        picked: widget.cover,
                        saved: widget.group?.headerPicture?.toString(),
                        icon: Icons.image_outlined,
                      ),
                      PositionedDirectional(
                        end: AppSpace.md,
                        bottom: AppSpace.md,
                        child: AppButton.secondary(
                          key: const ValueKey('pick-cover'),
                          label: context.tr(
                            _isNew && widget.cover == null
                                ? AppStrings.chooseImage
                                : AppStrings.changeCover,
                          ),
                          icon: Icons.photo_library_outlined,
                          isLoading: widget.isPickingCover,
                          onPressed: widget.onPickCover,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            AppFieldLabel(
              label: context.tr(AppStrings.groupImage),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    child: SizedBox.square(
                      dimension: 88,
                      child: _preview(
                        picked: widget.image,
                        saved: widget.group?.groupImage?.toString(),
                        icon: Icons.groups_rounded,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.lg),
                  AppButton.secondary(
                    key: const ValueKey('pick-image'),
                    label: context.tr(AppStrings.chooseImage),
                    icon: Icons.photo_library_outlined,
                    isLoading: widget.isPickingImage,
                    onPressed: widget.onPickImage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _preview({
    required File? picked,
    required String? saved,
    required IconData icon,
  }) {
    if (picked != null) return LocalFiles.image(picked, fit: BoxFit.cover);
    final t = context.tokens;
    if (!_isNew && saved != null && saved.isNotEmpty && saved != 'null') {
      return CustomCachedNetworkImage(
        imageUrl: saved,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }
    return ColoredBox(
      color: t.primarySoft,
      child: Icon(icon, size: 32, color: t.primaryText),
    );
  }
}
