import 'package:flutter/foundation.dart';

/// What the AI is reading for one patient, also after the doctor closed the
/// window that sent it: the patient file says when the draft is ready or
/// that the reading failed.
class AiActivity extends ChangeNotifier {
  AiActivity();

  /// One for each patient, so it outlives the pages.
  static final Map<String, AiActivity> _all = {};

  static AiActivity of(String patientId) =>
      _all.putIfAbsent(patientId, AiActivity.new);

  int _reading = 0;
  Object? _failure;

  bool get isReading => _reading > 0;

  /// Why the last reading failed while nobody was looking; null once it was
  /// seen or something else was sent.
  Object? get failure => _failure;

  void started() {
    _reading++;
    _failure = null;
    notifyListeners();
  }

  void finished({Object? unseenFailure}) {
    if (_reading > 0) _reading--;
    _failure = unseenFailure;
    notifyListeners();
  }

  void seen() {
    if (_failure == null) return;
    _failure = null;
    notifyListeners();
  }
}
