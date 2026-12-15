import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

/// Window widths the desktop pages are checked at: the content area of a
/// small window, a narrow one and a wide one.
final desktopWidths = ValueVariant<double>({652, 1000, 1440});

/// Pumps [page] as the desktop shell shows it, at the current
/// [desktopWidths] value.
Future<void> pumpDesktop(
  WidgetTester tester,
  Widget page, {
  List<BlocProvider> providers = const [],
  bool dark = false,
  bool rtl = false,
}) async {
  final size = Size(desktopWidths.currentValue!, 1000);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DesktopShellScope(
      active: true,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          ...providers,
        ],
        child: ScreenUtilInit(
          designSize: responsiveDesignSize(size),
          builder: (_, __) => MaterialApp(
            theme: ThemeData(
              brightness: dark ? Brightness.dark : Brightness.light,
            ),
            builder: (context, child) => Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: child!,
            ),
            home: page,
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}
