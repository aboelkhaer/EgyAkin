import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every button says with an icon what it does.
void main() {
  test('no button is without an icon', () {
    final button = RegExp(
      r'(?<![\w.])(NLPrimaryButton|NLSecondaryButton|NLLink|AppButton'
      r'|AppButton\.(?:text|danger|secondary|tinted)|TextButton|ElevatedButton'
      r'|NLDialog|OutlinedButton|FilledButton|CustomElevatedButton|CustomOutlineBotton)\(',
    );
    final icon = RegExp(
      r'\b(icon|hasIcon|leading|primaryLeading|NLIcon|Icon|NLIconLabel|_label'
      r'|prefixIcon)\b',
    );
    final bare = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final code = file.readAsStringSync().replaceAll(
        RegExp('^ *//.*', multiLine: true),
        '',
      );
      for (final match in button.allMatches(code)) {
        final arguments = _arguments(code, match.end);
        if (icon.hasMatch(arguments)) continue;
        if (match[1] == 'NLDialog' && !arguments.contains('primaryLabel:')) {
          continue;
        }
        if (arguments.contains('super.key') || arguments.contains('this.')) {
          continue;
        }
        final line = '\n'.allMatches(code.substring(0, match.start)).length + 1;
        bare.add('${file.path}:$line ${match[1]}');
      }
    }

    // Links inside a sentence, and the gallery of components for developers.
    const inSentence = [
      'register_screen.dart',
      'nl_auth_parts.dart',
      'nl_auth_shell.dart',
      // The names of the pages in "Profile › Consultations".
      'page_trail.dart',
      // Looks for buttons, shows none.
      'app_keys.dart',
      // The dialog itself, for a caller that gives no icon.
      'widgets/nl_dialog.dart',
      'view_poll_widget.dart',
      'desktop_components_gallery.dart',
    ];
    bare.removeWhere((line) => inSentence.any(line.contains));
    expect(bare, isEmpty);
  });
}

String _arguments(String code, int start) {
  var depth = 1;
  String? quote;
  var i = start;
  for (; i < code.length && depth > 0; i++) {
    final char = code[i];
    if (quote != null) {
      if (char == r'\') {
        i++;
      } else if (char == quote) {
        quote = null;
      }
    } else if (char == "'" || char == '"') {
      quote = char;
    } else if ('([{'.contains(char)) {
      depth++;
    } else if (')]}'.contains(char)) {
      depth--;
    }
  }
  return code.substring(start, i);
}
