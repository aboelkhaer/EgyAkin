import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:intl/intl.dart';
import '../../../../exports.dart';

class PostDate extends StatelessWidget {
  final String date;
  const PostDate({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Icon(Icons.schedule_rounded, size: 15, color: context.nl.muted),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            DateFormat.yMMMEd().format(DateTime.parse(date)),
            style: context.nlType.small.copyWith(
              color: context.nl.muted,
              fontSize: 12.5,
            ),
          ),
        ),
      ],
    );
  }
}
