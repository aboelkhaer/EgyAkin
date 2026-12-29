import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/inbox/presentation/widgets/inbox_header.dart';
import 'package:egy_akin/features/inbox/presentation/widgets/inbox_loading_shimmer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../v4_doctor_profile/profile_harness.dart';

Widget inboxHeader(
  bool dark,
  List<String> taps,
  GlobalKey compose, {
  bool refreshing = false,
}) => Scaffold(
  body: Column(
    children: [
      InboxHeader(
        isDark: dark,
        composeKey: compose,
        onCompose: () => taps.add('compose'),
        onSearch: () => taps.add('search'),
        refreshing: refreshing,
        filters: [
          for (final (i, (icon, label)) in const [
            (Icons.forum_outlined, 'All'),
            (Icons.mark_chat_unread_outlined, 'Unread'),
            (Icons.person_outline_rounded, 'Doctors'),
            (Icons.medical_services_outlined, 'Cases'),
            (Icons.group_outlined, 'My groups'),
            (Icons.public_rounded, 'Community groups'),
          ].indexed)
            InboxHeaderFilter(
              icon: icon,
              label: label,
              selected: i == 0,
              onTap: () => taps.add(label),
            ),
        ],
      ),
    ],
  ),
);

void main() {
  for (final (width, dark, rtl) in [
    (390.0, false, false),
    (320.0, true, true),
  ]) {
    testWidgets('the chats head on a $width phone', (tester) async {
      final taps = <String>[];
      final compose = GlobalKey();
      await pumpProfile(
        tester,
        inboxHeader(dark, taps, compose),
        size: Size(width, 700),
        dark: dark,
        rtl: rtl,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(compose));
      await tester.tap(byKey('inbox-search'));
      await tester.tap(find.text('Unread'));
      expect(taps, ['compose', 'search', 'Unread']);

      await pumpProfile(
        tester,
        InboxLoadingShimmer(isDark: dark),
        size: Size(width, 700),
        dark: dark,
        rtl: rtl,
        settle: false,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  }
}
