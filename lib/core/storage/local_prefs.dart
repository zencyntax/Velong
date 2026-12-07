import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/daily_habit_model.dart';
import '../../data/models/user_model.dart';

/// Wrapper around SharedPreferences for session, theme, user profile, and daily habits.
class LocalPrefs {
  LocalPrefs(this._prefs);

  final SharedPreferences _prefs;

  static const _kSessionToken = 'velo_session_token';
  static const _kUserProfile = 'velo_user_profile';
  static const _kDailyHabit = 'velo_daily_habit';
  static const _kThemeMode = 'velo_theme_mode';
  static const _kSquadId = 'velo_squad_id';
  static const _kSquadData = 'velo_squad_data';
  static const _kActiveDraft = 'velo_active_workout_draft';

  String? getSessionToken() => _prefs.getString(_kSessionToken);

  Future<void> saveSessionToken(String token) =>
      _prefs.setString(_kSessionToken, token);

  Future<void> clearSession() async {
    await _prefs.remove(_kSessionToken);
    await _prefs.remove(_kUserProfile);
  }

  UserProfile? getUserProfile() {
    final raw = _prefs.getString(_kUserProfile);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUserProfile(UserProfile profile) =>
      _prefs.setString(_kUserProfile, jsonEncode(profile.toJson()));

  DailyHabitState? getDailyHabit(String dateKey) {
    final raw = _prefs.getString(_kDailyHabit);
    if (raw == null || raw.isEmpty) return null;
    try {
      final parsed =
          DailyHabitState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (parsed.dateKey != dateKey) return null;
      return parsed;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDailyHabit(DailyHabitState habit) =>
      _prefs.setString(_kDailyHabit, jsonEncode(habit.toJson()));

  ThemeMode getThemeMode() {
    final value = _prefs.getString(_kThemeMode);
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.dark;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(_kThemeMode, mode.name);

  String? getSquadJson() => _prefs.getString(_kSquadData);

  Future<void> saveSquadJson(String? json) async {
    if (json == null) {
      await _prefs.remove(_kSquadData);
      await _prefs.remove(_kSquadId);
    } else {
      await _prefs.setString(_kSquadData, json);
    }
  }

  String? getActiveDraftJson() => _prefs.getString(_kActiveDraft);

  Future<void> saveActiveDraftJson(String? json) async {
    if (json == null) {
      await _prefs.remove(_kActiveDraft);
    } else {
      await _prefs.setString(_kActiveDraft, json);
    }
  }
}
