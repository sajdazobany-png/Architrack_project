import 'package:architrack/view/auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends GetxController {

  var isDarkMode = false.obs;
  var locale = const Locale('ar').obs;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  void toggleTheme() async {
    isDarkMode.value = !isDarkMode.value;
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDarkMode.value);
  }

  void changeLanguage(String langCode) async {
    final newLocale = Locale(langCode);
    locale.value = newLocale;
    Get.updateLocale(newLocale);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', langCode);
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode.value = prefs.getBool('isDarkMode') ?? false;
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);

    final langCode = prefs.getString('language') ?? 'ar';
    locale.value = Locale(langCode);
    Get.updateLocale(locale.value);
  }

  void logout() {
    Get.offAll(() => AuthView());
  }
}
