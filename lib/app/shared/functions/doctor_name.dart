import '../../../exports.dart';

String doctorName({
  required String? firstName,
  required String? lastName,
  required String role,
}) {
  final isVerifiedUserVar = isVerifiedUser(role);

  final first = (firstName ?? '').trim();
  final last = (lastName ?? '').trim();

  // Some payloads put the full name in `name` and leave `lname` empty.
  final firstCap = capitalizeFirstText(first) ?? '';
  final lastCap =
      (last.isEmpty || last == first) ? '' : (capitalizeFirstText(last) ?? '');

  if (isVerifiedUserVar) {
    final body = lastCap.isEmpty ? firstCap : '$firstCap $lastCap';
    if (body.isEmpty) return '';
    return RegExp(r'^(Dr[. ]|د[. ])').hasMatch(body)
        ? body
        // "د." in Arabic, as on the pages that write it themselves.
        : '${LocalizationService.instance.translate('Dr.')} $body';
  }
  if (lastCap.isEmpty) return firstCap;
  return '$firstCap $lastCap';
}
