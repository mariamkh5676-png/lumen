
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  ThemeMode themeMode = ThemeMode.light;
  Locale locale = const Locale('ar');
  bool seenOnboarding = false;

  bool get isDark => themeMode == ThemeMode.dark;
  bool get isArabic => locale.languageCode == 'ar';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final dark = prefs.getBool('dark') ?? false;
    themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    locale = Locale(prefs.getString('lang') ?? 'ar');
    seenOnboarding = prefs.getBool('seenOnboarding') ?? false;
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    themeMode = value ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark', value);
  }

  Future<void> setLanguage(String code) async {
    locale = Locale(code);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', code);
  }

  Future<void> finishOnboarding() async {
    seenOnboarding = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);
  }
}

final settings = AppSettings();