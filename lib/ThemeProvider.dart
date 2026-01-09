import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

class ThemeProvider with ChangeNotifier {
  bool _isDarkMode = false;
  bool _isLoaded = false;

  bool get isDarkMode => _isDarkMode;
  bool get isLoaded => _isLoaded;

  Future<void> loadTheme() async {
    try {
      final box = Hive.box('settingsBox');
      _isDarkMode = box.get('darkMode', defaultValue: false);
      _isLoaded = true;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading theme: $e');
      }
      _isDarkMode = false;
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> toggleTheme(bool value) async {
    _isDarkMode = value;
    notifyListeners(); // instant UI update

    try {
      final box = Hive.box('settingsBox');
      await box.put('darkMode', value);

      if (kDebugMode) {
        print('Theme saved: $value');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving theme: $e');
      }
    }
  }
}
