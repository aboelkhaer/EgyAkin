import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/shared/widgets/hashtag_text_editing_controller.dart';
import 'package:egy_akin/features/chat/data/mappers/chat_mappers.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/community/data/models/get_posts_community_model_response.dart';
import 'package:egy_akin/features/show_single_feed/data/models/create_comment_on_post_in_community_model_response.dart';
import 'package:egy_akin/features/show_single_feed/data/models/get_comments_in_community_model_response.dart';
import 'package:egy_akin/features/v4_mentions/data/mention.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _fixture(String name) =>
    (jsonDecode(
              File(
                'test/fixtures/api/v4/contract/$name.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>)['data']
        as Map<String, dynamic>;

HashtagTextEditingController _controller([
  String text = '',
  List<Mention> mentions = const [],
]) => HashtagTextEditingController(
  text: text,
  hashtagStyle: const TextStyle(),
  mentions: mentions,
);

/// What the keyboard does: new text with the caret after the edit.
void _edit(HashtagTextEditingController c, String text, int caret) =>
    c.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: caret),
    );

void main() {
  group('answers', () {
    test('a post, a comment and a message carry their mentions', () {
      final post = PostCommunityModel.fromJson(_fixture('mention-in-post'));
      final m = post.mentions!.single;
      expect(m.userId, 71);
      // Counted as Dart counts, with an emoji before it.
      expect(post.content!.substring(m.start, m.end), '@Mona Fathy');

      final json = _fixture('mention-in-comment');
      for (final mentions in [
        CommentModelInCommunity.fromJson(json).mentions,
        CreateCommentOnPostInCommunityDataModelResponse.fromJson(json).mentions,
      ]) {
        expect(mentions!.single.text, '@Mona Fathy');
      }

      final item = ChatMappers.toMessageItem(
        ChatMessageModel.fromJson(_fixture('mention-in-message')),
        currentUserId: 1,
        showAvatar: false,
      );
      expect(item.mentions!.single.start, 7);
    });

    test('an answer without mentions, or with broken ones, still reads', () {
      expect(
        PostCommunityModel.fromJson({'id': 1, 'content': 'Hi'}).mentions,
        isNull,
      );
      expect(Mention.listFromJson('no'), isNull);
      expect(
        Mention.listFromJson([
          null,
          {'user_id': 'x', 'text': '@A', 'start': 0},
          {'user_id': 2, 'text': '', 'start': 0},
          {'user_id': 2, 'text': '@A', 'start': -1},
          {'user_id': '3', 'text': '@B', 'start': '4'},
        ]),
        [const Mention(userId: 3, text: '@B', start: 4)],
      );
    });

    test('mentions follow a text that lost its link or was edited', () {
      const mona = Mention(userId: 71, text: '@Mona', start: 10);
      const ali = Mention(userId: 5, text: '@Ali', start: 20);
      expect(Mention.fit([ali, mona], '@Mona and @Ali'), [
        const Mention(userId: 71, text: '@Mona', start: 0),
        const Mention(userId: 5, text: '@Ali', start: 10),
      ]);
      expect(Mention.fit([mona], 'Nobody here'), isEmpty);
      expect(Mention.fit(null, 'Hi'), isEmpty);
    });
  });

  group('writing', () {
    test('a picked name is sent as its number and read as a name', () {
      final c = _controller();
      _edit(c, ' Hi @mo please', 7);
      c.insertMention(userId: 71, name: 'Mona Fathy', start: 4);
      expect(c.text, ' Hi @Mona Fathy please');
      expect(c.selection.baseOffset, 16);
      expect(c.written.shown, 'Hi @Mona Fathy please');
      expect(c.written.sent, 'Hi @[71] please');
    });

    test('names keep their doctor while the text around them changes', () {
      const mona = Mention(userId: 71, text: '@Mona', start: 0);
      const second = Mention(userId: 9, text: '@Mona', start: 6);
      final c = _controller('@Mona @Mona', [mona, second]);
      // An "@" typed before the first: letters alone can't tell which is new.
      _edit(c, '@@Mona @Mona', 1);
      expect(c.mentions.map((m) => m.start), [1, 7]);
      _edit(c, '@Mona @Mona', 0);
      expect(c.mentions.map((m) => m.start), [0, 6]);
      // Typing between them, and after the last.
      _edit(c, '@Mona, @Mona', 6);
      _edit(c, '@Mona, @Mona!', 13);
      expect(c.written.sent, '@[71], @[9]!');
      // Taking out the first leaves the second with its own doctor.
      _edit(c, ', @Mona!', 0);
      expect(c.written.sent, ', @[9]!');
    });

    test('a name that is cut is ordinary text', () {
      final c = _controller('Hi @Mona', [
        const Mention(userId: 71, text: '@Mona', start: 3),
      ]);
      _edit(c, 'Hi @Mon', 7);
      expect(c.mentions, isEmpty);
      expect(c.written.sent, 'Hi @Mon');
      c.writeAgain('Hi @Mona', [
        const Mention(userId: 71, text: '@Mona', start: 3),
      ]);
      expect(c.written.sent, 'Hi @[71]');
      c.clear();
      expect(c.mentions, isEmpty);
    });

    testWidgets('the field paints exactly its own text', (tester) async {
      final c = _controller('*Dear @Mona* 🙏 @Ali #aki', [
        const Mention(userId: 71, text: '@Mona', start: 6),
        const Mention(userId: 5, text: '@Ali', start: 16),
      ]);
      expect(c.mentions, hasLength(2));
      late TextSpan span;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            span = c.buildTextSpan(context: context, withComposing: false);
            return const SizedBox.shrink();
          },
        ),
      );
      expect(span.toPlainText(), c.text);
    });
  });
}
