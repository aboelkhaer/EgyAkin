import 'package:egy_akin/app/theme/new_look/new_look.dart';
import '../../../../exports.dart';

class PostContent extends StatelessWidget {
  final String content;
  const PostContent({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: HtmlWidget(
            content,
            onTapUrl: (url) {
              launchURL(
                  url: url,
                  onError: (error) {
                    showErrorDialog(context, error);
                  });
              return true;
            },
            textStyle: context.nlType.body.copyWith(
              fontSize: 14,
              color: context.nl.text,
            ),
          ),
        ),
      ],
    );
  }
}
