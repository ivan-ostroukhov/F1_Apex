import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../preferences/user_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(_initialLocale());

  static Locale _initialLocale() {
    final saved = UserPreferences.localeCode;
    if (saved == 'en') {
      return const Locale('en');
    }
    return const Locale('ru');
  }

  void toggleLocale() {
    final nextCode = state.languageCode == 'ru' ? 'en' : 'ru';
    setLocale(nextCode);
  }

  void setLocale(String languageCode) {
    final newCode = languageCode == 'en' ? 'en' : 'ru';
    UserPreferences.setLocaleCode(newCode);
    emit(Locale(newCode));
  }
}