/// `egyakin://` links that a tool page uses to open an app screen.
///
/// Accepted forms: `egyakin://patient/45` and `egyakin:///patient/45`. A
/// patient's link may name the answer to open:
/// `egyakin://patient/45?section_id=8&question_id=79`. `egyakin://research`
/// is the doctor's own research page.
sealed class AppLink {
  const AppLink();

  static AppLink? parse(Uri uri) {
    if (uri.scheme != 'egyakin') return null;
    final segments = <String>[
      if (uri.host.isNotEmpty) uri.host,
      ...uri.pathSegments.where((s) => s.isNotEmpty),
    ];
    if (segments.length == 1 && segments.first == 'research') {
      return const ResearchAppLink();
    }
    if (segments.length < 2) return null;
    final id = segments[1];
    if (int.tryParse(id) == null) return null;
    String? number(String key) {
      final value = uri.queryParameters[key];
      return value == null || int.tryParse(value) == null ? null : value;
    }

    return switch (segments.first) {
      'patient' || 'patients' => PatientAppLink(
        id,
        sectionId: number('section_id'),
        questionId: number('question_id'),
      ),
      'post' => PostAppLink(id),
      _ => null,
    };
  }
}

class PatientAppLink extends AppLink {
  const PatientAppLink(this.patientId, {this.sectionId, this.questionId});
  final String patientId;

  /// The answer the page points at, if any.
  final String? sectionId;
  final String? questionId;
}

class PostAppLink extends AppLink {
  const PostAppLink(this.postId);
  final String postId;
}

class ResearchAppLink extends AppLink {
  const ResearchAppLink();
}
