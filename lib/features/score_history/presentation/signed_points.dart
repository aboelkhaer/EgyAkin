/// "+3" for points earned, "-4" for points taken back, "0" for none. Keeps
/// the sign before the number in an Arabic line.
String signedPoints(int points) =>
    '\u2066${points > 0 ? '+' : ''}$points\u2069';
