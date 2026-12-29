import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../../exports.dart';
import 'consult_look.dart';

class SendConsultationSearchField extends StatelessWidget {
  final bool isDark;
  final TextEditingController controller;
  final VoidCallback onSubmit;
  final VoidCallback onClear;

  const SendConsultationSearchField({
    super.key,
    required this.isDark,
    required this.controller,
    required this.onSubmit,
    required this.onClear,
  });

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    onSubmit();
  }

  @override
  Widget build(BuildContext context) {
    final c = consultColors(isDark);
    final type = context.nlType;
    final radius = BorderRadius.circular(16);

    OutlineInputBorder outline(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: homeShadow(c)),
      child: TextField(
        controller: controller,
        cursorColor: c.accent,
        style: type.body.copyWith(
          fontSize: 15,
          color: c.text,
          fontWeight: FontWeight.w500,
        ),
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _submit(),
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: c.surface,
          hintText: context.tr(AppStrings.searchByDoctorNameOrEmail),
          hintStyle: type.body.copyWith(fontSize: 14, color: c.muted),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 15,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 10, 8),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: c.primaryGradient,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(Icons.search_rounded, size: 19, color: c.onPrimary),
            ),
          ),
          prefixIconConstraints: const BoxConstraints(),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) {
                return const SizedBox.shrink();
              }
              return IconButton(
                tooltip: context.tr(AppStrings.clear),
                onPressed: onClear,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close_rounded, size: 19, color: c.muted),
              );
            },
          ),
          border: outline(c.hairline),
          enabledBorder: outline(c.hairline),
          focusedBorder: outline(c.info, width: 1.5),
          disabledBorder: outline(c.hairline),
          errorBorder: outline(c.hairline),
          focusedErrorBorder: outline(c.info, width: 1.5),
        ),
      ),
    );
  }
}
