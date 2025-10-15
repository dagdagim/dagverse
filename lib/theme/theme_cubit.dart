// lib/bloc/theme/theme_cubit.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(const ThemeState(themeMode: ThemeMode.dark));

  Future<void> initializeTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isDark = prefs.getBool('isDarkMode') ?? true;
      emit(ThemeState(themeMode: isDark ? ThemeMode.dark : ThemeMode.light));
    } catch (e) {
      // Fallback to dark mode if there's an error
      emit(const ThemeState(themeMode: ThemeMode.dark));
    }
  }

  Future<void> toggleTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final newThemeMode = state.themeMode == ThemeMode.dark 
          ? ThemeMode.light 
          : ThemeMode.dark;
      
      await prefs.setBool('isDarkMode', newThemeMode == ThemeMode.dark);
      emit(ThemeState(themeMode: newThemeMode));
    } catch (e) {
      // If there's an error, still try to toggle the theme in memory
      final newThemeMode = state.themeMode == ThemeMode.dark 
          ? ThemeMode.light 
          : ThemeMode.dark;
      emit(ThemeState(themeMode: newThemeMode));
    }
  }

  void setTheme(ThemeMode themeMode) {
    emit(ThemeState(themeMode: themeMode));
  }
}