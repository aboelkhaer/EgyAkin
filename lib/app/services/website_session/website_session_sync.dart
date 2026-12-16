/// Who the EGYAKIN website (egyakin.com/account) says is signed in, as
/// answered by `GET /account/session`.
class WebsiteStatus {
  const WebsiteStatus({required this.signedIn, this.userId});

  final bool signedIn;
  final int? userId;

  /// Null when the answer is not the expected JSON.
  static WebsiteStatus? fromJson(Object? json) {
    if (json is! Map) return null;
    final signedIn = json['signed_in'];
    if (signedIn is! bool) return null;
    final userId = json['user_id'];
    return WebsiteStatus(
      signedIn: signedIn,
      userId: userId is int ? userId : int.tryParse('${userId ?? ''}'),
    );
  }
}

/// What the web app does with the website's sign-in when it starts.
enum WebSessionAction {
  /// Nothing to change.
  keep,

  /// No account in the app: take the one signed in on the website.
  adopt,

  /// The website is signed in as somebody else since: follow it.
  switchToSite,

  /// The website is signed out: bring its session back from the app's token,
  /// unless the member signed out there (then the app signs out too).
  resume,
}

/// One browser, one signed-in member. When the website cannot be asked
/// ([site] is null), nothing changes.
WebSessionAction decideWebSessionSync({
  required bool hasAppToken,
  required int? appUserId,
  required WebsiteStatus? site,
}) {
  if (site == null) return WebSessionAction.keep;
  if (!hasAppToken) {
    return site.signedIn ? WebSessionAction.adopt : WebSessionAction.keep;
  }
  if (!site.signedIn) return WebSessionAction.resume;
  if (appUserId == null || site.userId == null) return WebSessionAction.keep;
  return site.userId == appUserId
      ? WebSessionAction.keep
      : WebSessionAction.switchToSite;
}
