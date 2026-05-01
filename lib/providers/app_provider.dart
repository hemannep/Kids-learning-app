import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppProvider extends ChangeNotifier {
  String _childName = '';
  int _selectedAge = 0;
  String _selectedActivity = '';
  String _difficulty = 'easy';
  int _worksheetCount = 20;
  String _avatarEmoji = '🧒';

  String get childName => _childName;
  int get selectedAge => _selectedAge;
  String get selectedActivity => _selectedActivity;
  String get difficulty => _difficulty;
  int get worksheetCount => _worksheetCount;
  String get avatarEmoji => _avatarEmoji;

  AppProvider() { _loadPrefs(); }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _childName = prefs.getString('childName') ?? '';
    _avatarEmoji = prefs.getString('avatarEmoji') ?? '🧒';
    notifyListeners();
  }

  void setChildName(String name) async {
    _childName = name;
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('childName', name);
    notifyListeners();
  }

  void setAvatarEmoji(String emoji) async {
    _avatarEmoji = emoji;
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('avatarEmoji', emoji);
    notifyListeners();
  }

  void setSelectedAge(int age) { _selectedAge = age; notifyListeners(); }
  void setSelectedActivity(String a) { _selectedActivity = a; notifyListeners(); }
  void setDifficulty(String d) { _difficulty = d; notifyListeners(); }
  void setWorksheetCount(int c) { _worksheetCount = c; notifyListeners(); }
}
