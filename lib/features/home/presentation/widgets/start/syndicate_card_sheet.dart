import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:image_picker/image_picker.dart' as picker;

import '../../../../../exports.dart';

/// The one place a doctor sends the syndicate card from: Home, Profile,
/// Settings, the "+" buttons and the notice of a refused card open it.
///
/// [why]: what the doctor wanted to do, which waits for the card (an English
/// text of the app).
Future<void> showSyndicateCardSheet({BuildContext? from, String? why}) async {
  final context = from ?? navigatorKey.currentContext;
  if (context == null) return;
  final home = resolveHomeCubit();
  // The answer of the check, and a fresh address of the picture.
  unawaited(home.refreshAccountState());
  await showNLSheet<void>(
    context,
    desktopWidth: 480,
    builder: (_) => NewLookTheme(
      child: StreamBuilder<HomeState>(
        stream: home.stream,
        builder: (_, _) => SyndicateCardSheet(
          status: home.homeDataModel.isSyndicateCardRequired,
          rejectionReason: home.homeDataModel.syndicateCardRejectionReason,
          sentPicture: home.currentDoctorModel.syndicateCard,
          send: home.sendSyndicateCard,
          why: why,
        ),
      ),
    ),
  );
}

/// What is wrong with a picked picture before it is sent, if anything (an
/// English text of the app).
String? syndicateCardPictureProblem(File file, {int? bytes}) {
  const kinds = {'', 'jpg', 'jpeg', 'png', 'gif'};
  if (!kinds.contains(LocalFiles.extension(file))) {
    return "This kind of picture doesn't open here. Choose a JPG, PNG or GIF picture, or take a new photo.";
  }
  if ((bytes ?? 0) > 5 * 1024 * 1024) {
    return 'This picture is too big. Choose one under 5 MB, or take a new photo.';
  }
  return null;
}

/// What the picture must show, the picture before it goes, and the wait
/// after it.
class SyndicateCardSheet extends StatefulWidget {
  const SyndicateCardSheet({
    super.key,
    required this.status,
    required this.send,
    this.rejectionReason,
    this.sentPicture,
    this.why,
    this.pick,
  });

  /// `Required`, `Pending` or `Verified`, as the server says.
  final String? status;
  final String? rejectionReason;

  /// The address of the card that is being checked.
  final String? sentPicture;

  /// What the doctor wanted to do, which waits for the card.
  final String? why;

  /// Sends the picture; answers what went wrong, or null when it arrived.
  final Future<String?> Function(File picture) send;

  /// Tests pass a fake; the phone's camera or photos otherwise.
  final Future<File?> Function(picker.ImageSource source)? pick;

  @override
  State<SyndicateCardSheet> createState() => _SyndicateCardSheetState();
}

class _SyndicateCardSheetState extends State<SyndicateCardSheet> {
  File? _picture;
  bool _replacing = false;
  bool _sending = false;
  String? _error;

  static Future<File?> _pickFrom(picker.ImageSource source) async {
    // Made smaller by the picker, which also turns an iPhone photo into a
    // JPG; the card stays readable.
    final picked = await picker.ImagePicker().pickImage(
      source: source,
      maxWidth: 2000,
      maxHeight: 2000,
      imageQuality: 85,
    );
    return picked == null ? null : LocalFiles.fromXFile(picked);
  }

  Future<void> _choose(picker.ImageSource source) async {
    File? file;
    String? problem;
    try {
      file = await (widget.pick ?? _pickFrom)(source);
      if (file == null) return;
      problem = syndicateCardPictureProblem(
        file,
        bytes: await LocalFiles.length(file),
      );
    } on PlatformException catch (e) {
      problem = e.code.contains('denied')
          ? (source == picker.ImageSource.camera
                ? 'The camera is closed for EGYAKIN. Allow it in the phone settings, or choose a picture.'
                : 'Your photos are closed for EGYAKIN. Allow them in the phone settings, or use the camera.')
          : "Couldn't open the picture. Try again or choose another one.";
    } catch (_) {
      problem = "Couldn't open the picture. Try again or choose another one.";
    }
    if (!mounted || problem != null) LocalFiles.free([file]);
    if (!mounted) return;
    if (problem == null) LocalFiles.free([_picture]);
    setState(() {
      _error = problem;
      if (problem == null) _picture = file;
    });
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    final sent = _picture!;
    final problem = await widget.send(sent);
    if (!mounted || problem == null) LocalFiles.free([sent]);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = problem;
      if (problem == null) {
        _picture = null;
        _replacing = false;
      }
    });
  }

  @override
  void dispose() {
    // A card still on its way is freed by [_send].
    if (!_sending) LocalFiles.free([_picture]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final waiting =
        widget.status == VerificationBySyndicateCard.Pending.name &&
        !_replacing;
    final approved =
        widget.status == VerificationBySyndicateCard.Verified.name;
    final refusal = widget.rejectionReason?.trim() ?? '';

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        key: const ValueKey('syndicate-card-sheet'),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('Your syndicate card'),
              style: type.heading2.copyWith(fontSize: 20, color: c.text),
            ),
            if (widget.why case final why? when !approved) ...[
              const SizedBox(height: 6),
              Text(
                context.tr(why),
                key: const ValueKey('syndicate-card-why'),
                style: type.small.copyWith(color: c.muted),
              ),
            ],
            const SizedBox(height: 14),
            if (approved)
              NLNotice(
                key: const ValueKey('syndicate-card-approved'),
                kind: NLNoticeKind.success,
                icon: Icons.verified_outlined,
                text: context.tr('Your card is approved. You can add patients.'),
              )
            else if (_picture != null)
              ..._preview(context)
            else if (waiting)
              ..._waiting(context)
            else ...[
              if (refusal.isNotEmpty ||
                  widget.rejectionReason != null) ...[
                NLNotice(
                  key: const ValueKey('syndicate-card-refused'),
                  kind: NLNoticeKind.danger,
                  icon: Icons.error_outline_rounded,
                  text: refusal.isEmpty
                      ? context.tr(
                          'We could not approve the card you sent. Send a new picture.',
                        )
                      : '${context.tr('We could not approve the card you sent:')} $refusal',
                ),
                const SizedBox(height: 14),
              ],
              ..._needs(context),
              const SizedBox(height: 18),
              ..._sources(context),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              NLNotice(
                key: const ValueKey('syndicate-card-error'),
                kind: NLNoticeKind.danger,
                icon: Icons.error_outline_rounded,
                text: context.tr(_error!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _needs(BuildContext context) => [
    _Line(
      Icons.badge_outlined,
      context.tr(
        'The front of your syndicate card. Your name and number must be easy to read.',
      ),
    ),
    _Line(
      Icons.image_outlined,
      context.tr('A JPG, PNG or GIF picture, up to 5 MB.'),
    ),
    _Line(
      Icons.lock_outline_rounded,
      context.tr(
        'Only the EGYAKIN team sees it, to make sure you are a doctor.',
      ),
    ),
    _Line(
      Icons.schedule_rounded,
      context.tr('The check takes up to two days.'),
    ),
  ];

  List<Widget> _sources(BuildContext context) {
    if (context.isDesktopLayout) {
      return [
        NLPrimaryButton(
          key: const ValueKey('syndicate-card-gallery'),
          icon: Icons.upload_rounded,
          label: context.tr('Choose a picture'),
          onPressed: () => _choose(picker.ImageSource.gallery),
        ),
      ];
    }
    return [
      NLPrimaryButton(
        key: const ValueKey('syndicate-card-camera'),
        icon: Icons.photo_camera_outlined,
        label: context.tr('Take a photo'),
        onPressed: () => _choose(picker.ImageSource.camera),
      ),
      const SizedBox(height: 10),
      NLSecondaryButton(
        key: const ValueKey('syndicate-card-gallery'),
        icon: Icons.photo_library_outlined,
        label: context.tr('Choose from your photos'),
        onPressed: () => _choose(picker.ImageSource.gallery),
      ),
    ];
  }

  List<Widget> _preview(BuildContext context) => [
    _Picture(child: LocalFiles.image(_picture!, fit: BoxFit.contain)),
    const SizedBox(height: 10),
    Text(
      context.tr('Can you read your name and number in it?'),
      textAlign: TextAlign.center,
      style: context.nlType.small.copyWith(color: context.nl.muted),
    ),
    const SizedBox(height: 14),
    NLPrimaryButton(
      key: const ValueKey('syndicate-card-send'),
      icon: Icons.send_rounded,
      label: context.tr('Send the card'),
      loading: _sending,
      loadingLabel: context.tr('Sending…'),
      onPressed: _sending ? null : _send,
    ),
    const SizedBox(height: 10),
    NLSecondaryButton(
      key: const ValueKey('syndicate-card-other'),
      icon: Icons.refresh_rounded,
      label: context.tr('Choose another picture'),
      onPressed: _sending
          ? null
          : () {
              LocalFiles.free([_picture]);
              setState(() {
                _picture = null;
                _error = null;
                _replacing = true;
              });
            },
    ),
  ];

  List<Widget> _waiting(BuildContext context) {
    final sent = widget.sentPicture?.trim() ?? '';
    return [
      if (sent.startsWith('http')) ...[
        _Picture(
          child: Image.network(
            sent,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Icon(
              Icons.badge_outlined,
              size: 48,
              color: context.nl.muted,
            ),
          ),
        ),
        const SizedBox(height: 14),
      ],
      NLNotice(
        key: const ValueKey('syndicate-card-waiting'),
        kind: NLNoticeKind.info,
        icon: Icons.hourglass_top_rounded,
        text: context.tr(
          'We received your card. The check takes up to two days, and we send you a notice and an e-mail with the answer.',
        ),
      ),
      const SizedBox(height: 14),
      NLSecondaryButton(
        key: const ValueKey('syndicate-card-replace'),
        icon: Icons.refresh_rounded,
        label: context.tr('Replace the picture'),
        onPressed: () => setState(() => _replacing = true),
      ),
    ];
  }
}

class _Line extends StatelessWidget {
  const _Line(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: context.nl.accent),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: context.nlType.small.copyWith(color: context.nl.text),
          ),
        ),
      ],
    ),
  );
}

class _Picture extends StatelessWidget {
  const _Picture({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('syndicate-card-picture'),
    height: 220,
    clipBehavior: Clip.antiAlias,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: context.nl.segmentTrack,
      borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      border: Border.all(color: context.nl.hairline),
    ),
    child: child,
  );
}
