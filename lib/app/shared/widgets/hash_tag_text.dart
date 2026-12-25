import 'package:egy_akin/app/shared/widgets/link_preview_widget.dart';
import 'package:egy_akin/app/shared/functions/chat_emoji_text.dart';
import 'package:egy_akin/app/shared/functions/chat_text_direction.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/doctor_profile_links.dart';
import 'package:egy_akin/features/v4_mentions/data/mention.dart';
import 'package:flutter/gestures.dart';
import '../../../exports.dart';

class HashtagText extends StatefulWidget {
  final String content;
  final int? trimLines;
  final String trimCollapsedText;
  final String trimExpandedText;
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  final String? highlightWord;
  final bool disableTrimLines;

  /// When set, overrides the default post body text style (e.g. chat bubbles).
  final TextStyle? style;

  /// When set, overrides the default hashtag color/weight.
  final TextStyle? hashtagStyle;

  /// Community posts show URL cards; chat bubbles should not.
  final bool showLinkPreviews;

  /// Doctors named in [content] (v4 only): a tap opens their profile.
  final List<Mention>? mentions;

  const HashtagText({
    super.key,
    required this.content,
    required this.currentDoctorModel,
    required this.homeDataModel,
    this.trimLines = 2,
    this.trimCollapsedText = '... See more',
    this.trimExpandedText = '',
    this.highlightWord,
    this.disableTrimLines = false,
    this.style,
    this.hashtagStyle,
    this.showLinkPreviews = true,
    this.mentions,
  });

  @override
  _HashtagTextState createState() => _HashtagTextState();
}

class _HashtagTextState extends State<HashtagText> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;
        final span = _buildHashtagTextSpan(isDarkMode);
        final direction = _getTextDirection(widget.content);

        // Skip LayoutBuilder when trim is off — chat bubbles use IntrinsicWidth,
        // which cannot measure LayoutBuilder children.
        if (widget.disableTrimLines) {
          final richText = RichText(
            text: span,
            textDirection: direction,
            textAlign: TextAlign.start,
            softWrap: true,
            overflow: TextOverflow.visible,
          );
          if (!widget.showLinkPreviews) return richText;
          return Column(
            crossAxisAlignment: direction == TextDirection.rtl
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              richText,
              ..._buildLinkPreviews(widget.content),
            ],
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final shouldShowToggle =
                _checkTextOverflow(span, constraints.maxWidth);

            return GestureDetector(
              onTap: shouldShowToggle
                  ? () => setState(() => isExpanded = !isExpanded)
                  : null,
              child: Column(
                crossAxisAlignment: direction == TextDirection.rtl
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: RichText(
                      maxLines: isExpanded ? null : widget.trimLines,
                      overflow: isExpanded
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                      text: span,
                      textDirection: direction,
                      textAlign: TextAlign.start,
                    ),
                  ),
                  if (shouldShowToggle || isExpanded)
                    Text(
                      isExpanded
                          ? widget.trimExpandedText
                          : widget.trimCollapsedText,
                      style: TextStyle(
                        color: isDarkMode ? AppColors.darkAccent : AppColors.accent,
                      ),
                    ),
                  if (widget.showLinkPreviews)
                    ..._buildLinkPreviews(widget.content),
                ],
              ),
            );
          },
        );
      },
    );
  }

  TextSpan _buildHashtagTextSpan(bool isDarkMode) {
    final defaultTextStyle = widget.style ??
        TextStyle(
          fontSize: 16,
          fontFamily: 'IBMPlexSansArabic',
          fontWeight: FontWeight.w500,
          height: 1.4,
          color: isDarkMode ? AppColors.darkTitle : Colors.black,
        );

    final hashtagStyle = widget.hashtagStyle ??
        defaultTextStyle.copyWith(
          color: isDarkMode ? AppColors.darkAccent : AppColors.accent,
          fontWeight: FontWeight.w700,
        );

    final boldStyle = defaultTextStyle.copyWith(
      fontWeight: FontWeight.w800,
    );

    final spans = <TextSpan>[];
    final text = widget.content;

    final patternRegex = RegExp(
      r'(#[a-zA-Z0-9_\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]+)|(https?://[^\s]+)|(\*[^*]+\*)',
    );

    final mentions = Mention.fit(widget.mentions, text);

    // [from] to [to] of the text, its mentions apart from the rest.
    void addText(int from, int to, TextSpan Function(String) plain) {
      var at = from;
      for (final mention in mentions) {
        if (mention.start < at || mention.end > to) continue;
        if (mention.start > at) {
          spans.add(plain(text.substring(at, mention.start)));
        }
        spans.add(TextSpan(
          // Isolated in its own direction, or the '@' of an Arabic name
          // lands on the wrong side in an English line.
          text: '\u2068${mention.text}\u2069',
          style: hashtagStyle,
          recognizer: TapGestureRecognizer()
            ..onTap = () => _onMentionTap(mention),
        ));
        at = mention.end;
      }
      if (at < to) spans.add(plain(text.substring(at, to)));
    }

    int currentIndex = 0;
    for (final match in patternRegex.allMatches(text)) {
      if (match.start > currentIndex) {
        addText(currentIndex, match.start,
            (part) => _buildNormalTextSpan(part, isDarkMode));
      }

      final matchedText = match.group(0)!;
      if (matchedText.startsWith('http')) {
        // The preview card stands for a link that ends its line. Inside a
        // sentence the address stays, otherwise words go missing.
        final goesOn = RegExp(r'^[ \t]*\S').hasMatch(
          text.substring(match.end),
        );
        if (goesOn) {
          spans.add(TextSpan(
            text: matchedText,
            style: defaultTextStyle.copyWith(
              decoration: TextDecoration.underline,
              decorationColor: defaultTextStyle.color,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () => _openAddress(matchedText),
          ));
        }
      } else if (matchedText.startsWith('#')) {
        spans.add(TextSpan(
          text: _directionalHashtag(matchedText),
          style: hashtagStyle,
          recognizer: TapGestureRecognizer()
            ..onTap = () => _onHashtagTap(matchedText),
        ));
      } else if (matchedText.startsWith('*') && matchedText.endsWith('*')) {
        addText(match.start + 1, match.end - 1,
            (part) => TextSpan(text: part, style: boldStyle));
      }

      currentIndex = match.end;
    }

    if (currentIndex < text.length) {
      addText(currentIndex, text.length,
          (part) => _buildNormalTextSpan(part, isDarkMode));
    }

    return TextSpan(style: defaultTextStyle, children: spans);
  }

  List<TextSpan> _spansSplitEmoji(String text, TextStyle style) {
    return ChatEmojiText.spans(
      text,
      style,
      // Display-only: RLM keeps emoji glued to Arabic (no RTL hole).
      glueWithRlm: true,
    ).whereType<TextSpan>().toList(growable: false);
  }

  TextSpan _buildNormalTextSpan(String text, bool isDarkMode) {
    final defaultStyle = widget.style ??
        TextStyle(
          fontSize: 16,
          fontFamily: 'IBMPlexSansArabic',
          fontWeight: FontWeight.w500,
          height: 1.4,
          color: isDarkMode ? AppColors.darkTitle : Colors.black,
        );

    final highlightStyle = defaultStyle.copyWith(
      backgroundColor:
          isDarkMode ? Colors.yellow.shade400 : Colors.yellow.shade200,
      color: isDarkMode ? AppColors.darkAccent : AppColors.accent,
    );

    if (widget.highlightWord == null ||
        widget.highlightWord!.isEmpty ||
        !text.toLowerCase().contains(widget.highlightWord!.toLowerCase())) {
      return ChatEmojiText.rich(text, defaultStyle, glueWithRlm: true);
    }

    // Only highlight the matching word(s), not the whole segment
    final spans = <TextSpan>[];
    final searchLower = widget.highlightWord!.toLowerCase();
    int start = 0;
    int index;
    int fromIndex = 0;
    while ((index = text.toLowerCase().indexOf(searchLower, fromIndex)) != -1) {
      if (index > start) {
        spans.addAll(
          _spansSplitEmoji(text.substring(start, index), defaultStyle),
        );
      }
      spans.addAll(
        _spansSplitEmoji(
          text.substring(index, index + searchLower.length),
          highlightStyle,
        ),
      );
      start = fromIndex = index + searchLower.length;
    }
    if (start < text.length) {
      spans.addAll(_spansSplitEmoji(text.substring(start), defaultStyle));
    }

    return TextSpan(children: spans);
  }

  void _onMentionTap(Mention mention) => DoctorProfileLinks(
        doctor: widget.currentDoctorModel,
        homeData: widget.homeDataModel,
      ).openDoctor(mention.userId);

  void _onHashtagTap(String hashtag) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.communitySearch,
      arguments: AppRoutesArgs.communitySearchRouteArgs(
        currentDoctorModel: widget.currentDoctorModel,
        homeDataModel: widget.homeDataModel,
        initialValueInSearch: hashtag,
      ),
    );
  }

  /// EN: '#' on the left (LTR isolate). AR: '#' on the right (RTL isolate).
  String _directionalHashtag(String hashtag) {
    final isArabic = RegExp(
      r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]',
    ).hasMatch(hashtag);
    if (isArabic) {
      return '\u2067$hashtag\u2069'; // RLI … PDI
    }
    return '\u2066$hashtag\u2069'; // LRI … PDI
  }

  TextDirection _getTextDirection(String text) {
    return ChatTextDirection.resolve(text);
  }

  bool _checkTextOverflow(TextSpan span, double maxWidth) {
    final tp = TextPainter(
      text: span,
      maxLines: widget.trimLines,
      textDirection: _getTextDirection(widget.content),
      // Measure at the user's text size, or "See more" is decided on
      // smaller text than what is drawn.
      textScaler: MediaQuery.textScalerOf(context),
    );
    tp.layout(maxWidth: maxWidth);
    return tp.didExceedMaxLines;
  }

  Future<void> _openAddress(String address) async {
    final uri = Uri.tryParse(address);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // Nothing on this device opens it; the preview card offers the copy.
    }
  }

  List<Widget> _buildLinkPreviews(String content) {
    final urlRegExp = RegExp(r'https?://[^\s]+', caseSensitive: false);
    return urlRegExp.allMatches(content).map((match) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: LinkPreviewWidget(url: match.group(0)!),
        ),
      );
    }).toList();
  }
}
