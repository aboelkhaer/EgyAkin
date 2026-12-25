import 'package:egy_akin/exports.dart';

/// One line of the Trending list: its place, the tag and how many posts.
class TrendingTopicUi {
  const TrendingTopicUi({
    required this.rank,
    required this.tag,
    required this.postsCount,
  });

  final int rank;
  final String tag;
  final int postsCount;

  static List<TrendingTopicUi> fromTrends(List<TrendModel> trends) {
    final named = [
      for (final trend in trends)
        if ((trend.tag ?? '').trim().isNotEmpty) trend,
    ];
    return [
      for (final (i, trend) in named.indexed)
        TrendingTopicUi(
          rank: i + 1,
          tag: _hashtag(trend.tag!.trim()),
          postsCount: trend.usageCount ?? 0,
        ),
    ];
  }

  static String _hashtag(String tag) => tag.startsWith('#') ? tag : '#$tag';
}
