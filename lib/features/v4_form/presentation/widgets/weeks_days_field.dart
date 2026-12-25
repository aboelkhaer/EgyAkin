import 'package:egy_akin/features/v4_form/presentation/widgets/latin_digits_formatter.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';

/// Weeks + days (spec 6.2): stored as total days, e.g. gestational age.
abstract final class WeeksDays {
  static const maxWeeks = 45;
  static const maxDays = 6;

  /// (weeks, days) of a stored total, or null when it isn't a number.
  static (int, int)? split(Object? total) {
    final n = num.tryParse('${total ?? ''}'.trim());
    if (n == null || n < 0) return null;
    final t = n.round();
    return (t ~/ 7, t % 7);
  }

  /// "32 w 4 d" (Arabic "32 أسبوع 4 يوم"), or null.
  static String? format(Object? total, {String lang = 'en'}) {
    final wd = split(total);
    if (wd == null) return null;
    final (w, d) = wd;
    return lang == 'ar' ? '$w أسبوع $d يوم' : '$w w $d d';
  }
}

/// Two number fields side by side: weeks 0–45 and days 0–6 (hard limits).
/// [onChanged] gets the total days, or null when both are empty.
class WeeksDaysField extends StatefulWidget {
  const WeeksDaysField({
    super.key,
    required this.questionId,
    required this.label,
    required this.onChanged,
    this.initialValue,
    this.enabled = true,
  });

  final String questionId;
  final String label;
  final Object? initialValue;
  final bool enabled;
  final ValueChanged<int?> onChanged;

  @override
  State<WeeksDaysField> createState() => _WeeksDaysFieldState();
}

class _WeeksDaysFieldState extends State<WeeksDaysField> {
  late final TextEditingController _weeks;
  late final TextEditingController _days;

  @override
  void initState() {
    super.initState();
    final wd = WeeksDays.split(widget.initialValue);
    _weeks = TextEditingController(text: wd == null ? '' : '${wd.$1}');
    _days = TextEditingController(text: wd == null ? '' : '${wd.$2}');
  }

  @override
  void dispose() {
    _weeks.dispose();
    _days.dispose();
    super.dispose();
  }

  void _changed() {
    final w = int.tryParse(_weeks.text);
    final d = int.tryParse(_days.text);
    widget.onChanged(w == null && d == null ? null : (w ?? 0) * 7 + (d ?? 0));
  }

  Widget _part(
    BuildContext context,
    TextEditingController controller,
    String unit,
    int max,
    String keyName,
  ) {
    final c = context.nl;
    final type = context.nlType;
    return Expanded(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: TextField(
          key: ValueKey('$keyName-${widget.questionId}'),
          controller: controller,
          enabled: widget.enabled,
          keyboardType: TextInputType.number,
          inputFormatters: [
            const LatinDigitsFormatter(),
            LengthLimitingTextInputFormatter(2),
            _MaxFormatter(max),
          ],
          onChanged: (_) => _changed(),
          style: type.body.copyWith(color: c.text),
          decoration: InputDecoration(
            suffixText: unit,
            suffixStyle: type.small.copyWith(color: c.muted),
            helperText: '0–$max',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      key: ValueKey('weeks-days-${widget.questionId}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: type.small.copyWith(color: c.muted)),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _part(
              context,
              _weeks,
              context.tr('weeks'),
              WeeksDays.maxWeeks,
              'weeks',
            ),
            const SizedBox(width: 10),
            _part(
              context,
              _days,
              context.tr('days'),
              WeeksDays.maxDays,
              'days',
            ),
          ],
        ),
      ],
    );
  }
}

/// Refuses a number above [max] (keeps the old text).
class _MaxFormatter extends TextInputFormatter {
  const _MaxFormatter(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final n = int.tryParse(newValue.text);
    return n != null && n > max ? oldValue : newValue;
  }
}
