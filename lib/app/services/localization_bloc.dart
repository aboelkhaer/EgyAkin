import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'localization_service.dart';

// Events
abstract class LocalizationEvent {}

class InitializeLocalization extends LocalizationEvent {}

class ChangeLanguage extends LocalizationEvent {
  final String languageCode;
  ChangeLanguage(this.languageCode);
}

// States
abstract class LocalizationState {}

class LocalizationInitial extends LocalizationState {}

class LocalizationLoading extends LocalizationState {}

class LocalizationLoaded extends LocalizationState {
  final Locale locale;
  final bool isRTL;
  
  LocalizationLoaded({required this.locale, required this.isRTL});
}

class LocalizationError extends LocalizationState {
  final String message;
  LocalizationError(this.message);
}

class LocalizationBloc extends Bloc<LocalizationEvent, LocalizationState> {
  final LocalizationService _localizationService = LocalizationService.instance;

  LocalizationBloc() : super(_resolveInitialState()) {
    on<InitializeLocalization>(_onInitialize);
    on<ChangeLanguage>(_onChangeLanguage);
  }

  static LocalizationState _resolveInitialState() {
    final service = LocalizationService.instance;
    if (service.isInitialized) {
      return LocalizationLoaded(
        locale: service.currentLocale,
        isRTL: service.isRTL,
      );
    }
    return LocalizationInitial();
  }

  Future<void> _onInitialize(InitializeLocalization event, Emitter<LocalizationState> emit) async {
    // Avoid LocalizationLoading flash when language was already loaded in main().
    if (_localizationService.isInitialized && state is LocalizationLoaded) {
      return;
    }

    if (!_localizationService.isInitialized) {
      emit(LocalizationLoading());
    }

    try {
      await _localizationService.initialize();
      emit(LocalizationLoaded(
        locale: _localizationService.currentLocale,
        isRTL: _localizationService.isRTL,
      ));
    } catch (e) {
      emit(LocalizationError(e.toString()));
    }
  }

  Future<void> _onChangeLanguage(ChangeLanguage event, Emitter<LocalizationState> emit) async {
    // Keep the previous LocalizationLoaded frame while translations load so
    // MaterialApp is not rebuilt into a loading gap that can drop theme/UI.
    try {
      await _localizationService.changeLanguage(event.languageCode);
      emit(LocalizationLoaded(
        locale: _localizationService.currentLocale,
        isRTL: _localizationService.isRTL,
      ));
    } catch (e) {
      emit(LocalizationError(e.toString()));
    }
  }

  String translate(String key) {
    return _localizationService.translate(key);
  }
} 