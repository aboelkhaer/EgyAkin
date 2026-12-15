import 'package:egy_akin/app/services/theme_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ThemeLoaded> _initialize() async {
  final bloc = ThemeBloc()..add(InitializeTheme());
  final state = await bloc.stream.firstWhere((s) => s is ThemeLoaded);
  await bloc.close();
  return state as ThemeLoaded;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('starts in light mode when no theme was saved', () async {
    SharedPreferences.setMockInitialValues({});

    final state = await _initialize();

    expect(state.themeMode, ThemeMode.light);
    expect(state.isDarkMode, isFalse);
  });

  test('keeps a saved dark theme', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'dark'});

    final state = await _initialize();

    expect(state.themeMode, ThemeMode.dark);
    expect(state.isDarkMode, isTrue);
  });

  test('keeps a saved system theme', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'system'});

    final state = await _initialize();

    expect(state.themeMode, ThemeMode.system);
  });
}
