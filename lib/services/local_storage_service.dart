import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ai_model.dart';
import '../models/student_profile.dart';

/// Reads and writes the small pieces of data that must survive app restart.
///
/// SharedPreferences stores simple values, so profile and favorites are
/// converted to JSON strings before saving.
class LocalStorageService {
  const LocalStorageService(this._preferences);

  final SharedPreferences _preferences;

  static const String _profileKey = 'student_profile';
  static const String _favoritesKey = 'favorite_models';
  static const String _themeModeKey = 'theme_mode';

  StudentProfile? readProfile() {
    final text = _preferences.getString(_profileKey);
    if (text == null || text.isEmpty) return null;

    try {
      final decoded = jsonDecode(text);
      if (decoded is Map<String, dynamic>) {
        final profile = StudentProfile.fromJson(decoded);
        return profile.name.trim().isEmpty ? null : profile;
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  Future<void> saveProfile(StudentProfile profile) {
    return _preferences.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<void> clearProfile() => _preferences.remove(_profileKey);

  List<AiModel> readFavorites() {
    final text = _preferences.getString(_favoritesKey);
    if (text == null || text.isEmpty) return const <AiModel>[];

    try {
      final decoded = jsonDecode(text);
      if (decoded is! List) return const <AiModel>[];
      return decoded
          .whereType<Map>()
          .map(
            (item) => AiModel.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
          .toList(growable: false);
    } on FormatException {
      return const <AiModel>[];
    }
  }

  Future<void> saveFavorites(List<AiModel> favorites) {
    final encoded = jsonEncode(
      favorites.map((model) => model.toJson()).toList(growable: false),
    );
    return _preferences.setString(_favoritesKey, encoded);
  }

  ThemeMode readThemeMode() {
    return switch (_preferences.getString(_themeModeKey)) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) {
    return _preferences.setString(_themeModeKey, mode.name);
  }
}
