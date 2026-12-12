import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../exports.dart';
import '../responsive/web_page_transitions.dart';
import '../routes/route_layout.dart';

class Themes {
  /// Keeps dialogs a readable width on tablets and desktop browsers.
  static const _dialogTheme = DialogThemeData(
    constraints: BoxConstraints(minWidth: 280, maxWidth: 560),
  );

  static PageTransitionsBuilder _framed(PageTransitionsBuilder inner) =>
      FramedPageTransitionsBuilder(inner, RouteLayout.maxWidthForRoute);

  /// Web uses a short fade/rise so framed pages don't slide like a phone.
  /// Native keeps platform-default transitions inside the same frame wrapper.
  static PageTransitionsTheme get _pageTransitions {
    if (kIsWeb) {
      const web = WebPageTransitionsBuilder();
      return PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: FramedPageTransitionsBuilder(
              web,
              RouteLayout.maxWidthForRoute,
            ),
        },
      );
    }
    return PageTransitionsTheme(
      builders: {
        TargetPlatform.android: _framed(
          const PredictiveBackPageTransitionsBuilder(),
        ),
        TargetPlatform.iOS: _framed(const CupertinoPageTransitionsBuilder()),
        TargetPlatform.macOS: _framed(const CupertinoPageTransitionsBuilder()),
        TargetPlatform.windows: _framed(const ZoomPageTransitionsBuilder()),
        TargetPlatform.linux: _framed(const ZoomPageTransitionsBuilder()),
        TargetPlatform.fuchsia: _framed(const ZoomPageTransitionsBuilder()),
      },
    );
  }

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.scaffoldBG,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          secondary: AppColors.subBG,
          surface: AppColors.white,
          onPrimary: AppColors.white,
          onSecondary: AppColors.title,
          onSurface: AppColors.title,
        ),
        appBarTheme: const AppBarTheme(
          iconTheme: IconThemeData(
            color: AppColors.white,
          ),
          surfaceTintColor: Colors.transparent,
          backgroundColor: AppColors.primary,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppColors.primary,
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: AppColors.primary.withValues(alpha: 0.8),
        ),
        cardTheme: CardThemeData(
          color: AppColors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        dialogTheme: _dialogTheme,
        pageTransitionsTheme: _pageTransitions,
        listTileTheme: const ListTileThemeData(
          textColor: AppColors.title,
          iconColor: AppColors.description,
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.description,
          thickness: 0.5,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                BorderSide(color: AppColors.description.withValues(alpha: 0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                BorderSide(color: AppColors.description.withValues(alpha: 0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
      );

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.darkScaffoldBG,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.darkPrimary,
          secondary: AppColors.darkSubBG,
          surface: AppColors.darkCardBG,
          onPrimary: AppColors.white,
          onSecondary: AppColors.darkTitle,
          onSurface: AppColors.darkTitle,
        ),
        appBarTheme: const AppBarTheme(
          iconTheme: IconThemeData(
            color: AppColors.white,
          ),
          surfaceTintColor: Colors.transparent,
          backgroundColor: AppColors.darkCardBG,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppColors.darkPrimary,
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: AppColors.darkPrimary.withValues(alpha: 0.8),
        ),
        cardTheme: CardThemeData(
          color: AppColors.darkCardBG,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        dialogTheme: _dialogTheme,
        pageTransitionsTheme: _pageTransitions,
        listTileTheme: const ListTileThemeData(
          textColor: AppColors.darkTitle,
          iconColor: AppColors.darkDescription,
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.darkBorder,
          thickness: 0.5,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.darkCardBG,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.darkBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.darkBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.darkPrimary),
          ),
        ),
      );
}
