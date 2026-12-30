import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../v4_patient_api/patient_api_exception.dart';
import '../../data/doctor_profile_models.dart';
import 'profile_parts.dart';

/// "Poster", "Thesis"…; null for an ordinary paper or a kind this app does
/// not know.
String? paperKind(BuildContext context, String? type) => switch (type) {
  'poster' => context.tr('Poster'),
  'abstract' => context.tr('Abstract'),
  'thesis' => context.tr('Thesis'),
  _ => null,
};

/// "BMC Nephrol · 2022"; null when there is nothing to say.
String? paperPlace(List<String?> parts) {
  final known = parts.nonNulls.join(' · ');
  return known.isEmpty ? null : known;
}

/// The quieter lines under a paper's title.
List<String> paperLines(BuildContext context, ProfilePaper paper) => [
  ?paperPlace([
    paperKind(context, paper.type),
    paper.journal,
    paper.year?.toString(),
  ]),
  ?paper.authors,
  if (paper.usedMyCases) context.tr('Used EGYAKIN cases'),
];

/// Why a paper search or a removal failed, in the server's words when it
/// explained.
String papersErrorText(BuildContext context, Object error) {
  if (error is PatientApiException) {
    if (error.failure == PatientApiFailure.offline) {
      return context.tr('No internet connection');
    }
    if (error.failure == PatientApiFailure.throttled) {
      return context.tr('Too many tries. Wait a minute, then try again.');
    }
    final message = error.message;
    if (error.code != null && message != null && message.isNotEmpty) {
      return message;
    }
    if (error.failure == PatientApiFailure.invalid) {
      return profileErrorText(context, error);
    }
  }
  return context.tr('Something went wrong. Try again.');
}

/// The mark of a kind of paper.
IconData paperIcon(String? type) => switch (type) {
  'thesis' => Icons.school_outlined,
  'poster' => Icons.slideshow_outlined,
  'abstract' => Icons.short_text_rounded,
  _ => Icons.description_outlined,
};
