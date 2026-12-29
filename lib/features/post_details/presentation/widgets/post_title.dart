import 'package:egy_akin/app/theme/new_look/new_look.dart';
import '../../../../exports.dart';

class PostTitle extends StatelessWidget {
  final String title;
  const PostTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            style: context.nlType.label.copyWith(
              fontWeight: FontWeight.w700,
              color: context.nl.text,
              height: 1.4,
              fontSize: 17,
            ),
          ),
        ),
      ],
    );
  }
}
