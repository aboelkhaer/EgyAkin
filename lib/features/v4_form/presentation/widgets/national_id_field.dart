import 'package:egy_akin/app/services/app_analytics.dart';

import '../../../../exports.dart';
import '../../data/national_id_repository.dart';
import '../../../v4_add_patient/domain/national_id_person.dart';
import '../../domain/national_id.dart';
import 'id_number_field.dart';

/// National ID question (spec 1.5): at 14 digits asks the server and hands
/// back the values to fill (only empty questions). An invalid ID shows the
/// danger line. The ID itself is never logged or sent to analytics.
class NationalIdField extends StatefulWidget {
  const NationalIdField({
    super.key,
    required this.label,
    required this.repository,
    required this.currentAnswers,
    required this.onChanged,
    required this.onFill,
    this.initialValue,
    this.targets = const NationalIdTargets(),
  });

  final String label;
  final NationalIdRepository repository;

  /// Read when the ID is complete, so typed values are kept.
  final Map<String, dynamic> Function() currentAnswers;
  final ValueChanged<String> onChanged;

  /// Question id → value, for questions that were empty.
  final ValueChanged<Map<String, String>> onFill;
  final String? initialValue;
  final NationalIdTargets targets;

  @override
  State<NationalIdField> createState() => _NationalIdFieldState();
}

class _NationalIdFieldState extends State<NationalIdField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue ?? '');
  String? _error;
  String? _lastParsed;

  /// What this field filled, to correct it with the ID.
  final Map<String, String> _filled = {};

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onChanged(String text) async {
    widget.onChanged(text);
    if (_error != null) setState(() => _error = null);
    if (!NationalIdFill.isComplete(text) || text == _lastParsed) return;
    if (NationalIdPerson.parse(text) == null) return;
    _lastParsed = text;
    final result = await widget.repository.parse(text);
    if (!mounted || result == null || _controller.text != text) return;
    if (!result.valid) {
      setState(() => _error = result.message?.isNotEmpty == true
          ? result.message
          : context.tr(IdNumberField.wrongNationalId));
      return;
    }
    final fills = NationalIdFill.fillsFor(
      result,
      widget.currentAnswers(),
      targets: widget.targets,
      filled: _filled,
    );
    _filled.addAll(fills);
    unawaited(AppAnalytics.track('national_id_parsed', {
      'filled_fields': fills.length,
    }));
    if (fills.isNotEmpty) widget.onFill(fills);
  }

  @override
  Widget build(BuildContext context) => IdNumberField(
    key: const ValueKey('national-id-field'),
    label: widget.label,
    controller: _controller,
    minLength: NationalIdFill.length,
    maxLength: NationalIdFill.length,
    error: _error,
    isValid: (id) => NationalIdPerson.parse(id) != null,
    invalidText: IdNumberField.wrongNationalId,
    onChanged: _onChanged,
  );
}
