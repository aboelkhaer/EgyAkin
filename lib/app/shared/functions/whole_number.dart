/// The whole number in a field of the server, such as the doctor's points or
/// the unread count, which come as text. 0 when it is missing or not a number.
int wholeNumber(Object? value) =>
    num.tryParse('${value ?? ''}'.trim())?.toInt() ?? 0;
