import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef CitizenPreferences = ({
  ThemeMode theme,
  bool reduceMotion,
  bool highContrast,
});

class CitizenPreferenceStore extends ValueNotifier<CitizenPreferences> {
  CitizenPreferenceStore() : super(defaults);

  static final instance = CitizenPreferenceStore();
  static const defaults = (
    theme: ThemeMode.light,
    reduceMotion: false,
    highContrast: false,
  );
  static const _theme = 'cyber_uday.preferences.appearance';
  static const _motion = 'cyber_uday.preferences.reduced_motion';
  static const _contrast = 'cyber_uday.preferences.high_contrast';

  Future<void> load() async {
    try {
      final storage = await SharedPreferences.getInstance();
      final name = storage.getString(_theme);
      value = (
        theme:
            ThemeMode.values.where((mode) => mode.name == name).firstOrNull ??
            defaults.theme,
        reduceMotion: storage.getBool(_motion) ?? false,
        highContrast: storage.getBool(_contrast) ?? false,
      );
    } catch (_) {
      // Device storage may be unavailable. Keep the current session settings.
    }
  }

  Future<bool> setTheme(ThemeMode theme) async {
    value = (
      theme: theme,
      reduceMotion: value.reduceMotion,
      highContrast: value.highContrast,
    );
    try {
      return await (await SharedPreferences.getInstance()).setString(
        _theme,
        theme.name,
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> setReducedMotion(bool enabled) async {
    value = (
      theme: value.theme,
      reduceMotion: enabled,
      highContrast: value.highContrast,
    );
    return _setBool(_motion, enabled);
  }

  Future<bool> setHighContrast(bool enabled) async {
    value = (
      theme: value.theme,
      reduceMotion: value.reduceMotion,
      highContrast: enabled,
    );
    return _setBool(_contrast, enabled);
  }

  Future<bool> _setBool(String key, bool value) async {
    try {
      return await (await SharedPreferences.getInstance()).setBool(key, value);
    } catch (_) {
      return false;
    }
  }

  static Widget mediaOverrides(
    BuildContext context,
    Widget child,
    CitizenPreferences preferences,
  ) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        disableAnimations:
            media.disableAnimations ||
            media.accessibleNavigation ||
            preferences.reduceMotion,
        highContrast: media.highContrast || preferences.highContrast,
      ),
      child: child,
    );
  }
}
