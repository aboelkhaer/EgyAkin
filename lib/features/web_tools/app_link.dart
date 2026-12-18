/// `egyakin://` links that a tool page uses to open an app screen.
///
/// Accepted forms: `egyakin://patient/45` and `egyakin:///patient/45`.
sealed class AppLink {
  const AppLink();

  static AppLink? parse(Uri uri) {
    if (uri.scheme != 'egyakin') return null;
    final segments = <String>[
      if (uri.host.isNotEmpty) uri.host,
      ...uri.pathSegments.where((s) => s.isNotEmpty),
    ];
    if (segments.length < 2) return null;
    final id = segments[1];
    if (int.tryParse(id) == null) return null;
    return switch (segments.first) {
      'patient' || 'patients' => PatientAppLink(id),
      'post' => PostAppLink(id),
      _ => null,
    };
  }
}

class PatientAppLink extends AppLink {
  const PatientAppLink(this.patientId);
  final String patientId;
}

class PostAppLink extends AppLink {
  const PostAppLink(this.postId);
  final String postId;
}
