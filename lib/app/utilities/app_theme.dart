import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../exports.dart';
import '../responsive/web_page_transitions.dart';
import '../routes/route_layout.dart';

class Themes {
  /// Keeps dialogs a readable width on tablets and desktop browsers.
  static const _dialogTheme = DialogThemeData(
    constraints: BoxConstraints(minWidth: 280, maxWidth: 560),
  );

  /// Beside the days, "الجمعة، 25 ديسمبر" is cut at the usual 32.
  static const _datePickerTheme = DatePickerThemeData(
    headerHeadlineStyle: TextStyle(fontSize: 24, height: 1.4),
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
            platform: const FramedPageTransitionsBuilder(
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
        // New identity: IBM Plex everywhere (Arabic glyphs come from the
        // Arabic cut) and the new-look tokens for `context.nl`.
        fontFamily: NewLookFonts.sans,
        fontFamilyFallback: const [NewLookFonts.arabic],
        extensions: const [NewLookColors.light],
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
            color: AppColors.title,
          ),
          surfaceTintColor: Colors.transparent,
          backgroundColor: AppColors.scaffoldBG,
          foregroundColor: AppColors.title,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontFamily: NewLookFonts.sans,
            fontFamilyFallback: [NewLookFonts.arabic],
            color: AppColors.title,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppColors.primary,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
        ),
        cardTheme: CardThemeData(
          color: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        dialogTheme: _dialogTheme,
        datePickerTheme: _datePickerTheme,
        popupMenuTheme: NLMenuButton.themeFor(NewLookColors.light),
        pageTransitionsTheme: _pageTransitions,
        listTileTheme: const ListTileThemeData(
          textColor: AppColors.title,
          iconColor: AppColors.description,
        ),
        dividerTheme: const DividerThemeData(
          color: Color(0xFFE4DCCD),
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
        // New identity: IBM Plex everywhere (Arabic glyphs come from the
        // Arabic cut) and the new-look tokens for `context.nl`.
        fontFamily: NewLookFonts.sans,
        fontFamilyFallback: const [NewLookFonts.arabic],
        extensions: const [NewLookColors.dark],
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
            color: AppColors.darkTitle,
          ),
          surfaceTintColor: Colors.transparent,
          backgroundColor: AppColors.darkScaffoldBG,
          foregroundColor: AppColors.darkTitle,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontFamily: NewLookFonts.sans,
            fontFamilyFallback: [NewLookFonts.arabic],
            color: AppColors.darkTitle,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppColors.darkPrimary,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.darkPrimary,
          foregroundColor: AppColors.white,
        ),
        cardTheme: CardThemeData(
          color: AppColors.darkCardBG,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        dialogTheme: _dialogTheme,
        datePickerTheme: _datePickerTheme,
        popupMenuTheme: NLMenuButton.themeFor(NewLookColors.dark),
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
