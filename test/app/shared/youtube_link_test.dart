import 'package:egy_akin/app/shared/widgets/link_preview_widget.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('youTubeVideoId reads the usual link shapes', () {
    const id = 'dQw4w9WgXcQ';
    expect(youTubeVideoId('https://youtu.be/$id'), id);
    expect(youTubeVideoId('https://youtu.be/$id?si=abc'), id);
    expect(youTubeVideoId('https://www.youtube.com/watch?v=$id&t=5'), id);
    expect(youTubeVideoId('https://m.youtube.com/watch?v=$id'), id);
    expect(youTubeVideoId('https://www.youtube.com/shorts/$id'), id);
    expect(youTubeVideoId('https://www.youtube.com/embed/$id'), id);
  });

  test('youTubeVideoId ignores other links', () {
    expect(youTubeVideoId('https://example.com/watch?v=dQw4w9WgXcQ'), isNull);
    expect(youTubeVideoId('https://www.youtube.com/'), isNull);
    expect(youTubeVideoId('https://youtu.be/short'), isNull);
    expect(youTubeVideoId('not a url'), isNull);
  });
}
