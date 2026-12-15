import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';

/// Desktop ••• button on a post the doctor can manage. It opens the small
/// menu under the button and passes 'Edit' or 'Delete' to [onSelected],
/// the same values as the phone popup menu.
class DesktopPostMenuButton extends StatelessWidget {
  const DesktopPostMenuButton({super.key, required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (button) => AppIconButton(
        icon: Icons.more_horiz,
        tooltip: context.tr(AppStrings.options),
        onPressed: () async {
          final value = await showAppMenu<String>(
            context: button,
            anchor: button,
            items: [
              AppMenuItem(
                value: 'Edit',
                label: context.tr(AppStrings.edit),
                icon: Icons.edit_outlined,
              ),
              AppMenuItem(
                value: 'Delete',
                label: context.tr(AppStrings.delete),
                icon: Icons.delete_outline,
                destructive: true,
                dividerBefore: true,
              ),
            ],
          );
          if (value != null) onSelected(value);
        },
      ),
    );
  }
}
