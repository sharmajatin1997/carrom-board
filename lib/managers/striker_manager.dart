import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StrikerManager {
  static final StrikerManager _instance = StrikerManager._internal();
  factory StrikerManager() => _instance;
  StrikerManager._internal();

  final ValueNotifier<String> selectedStriker = ValueNotifier<String>('assets/images/strikers/koi.png');

  final List<String> availableStrikers = [
    'assets/images/strikers/koi.png',
    'assets/images/strikers/lotus.png',
    'assets/images/strikers/crown.png',
    'assets/images/strikers/star.png',
  ];

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedStriker = prefs.getString('selectedStriker');
    if (savedStriker != null && availableStrikers.contains(savedStriker)) {
      selectedStriker.value = savedStriker;
    }
  }

  Future<void> setStriker(String strikerPath) async {
    if (availableStrikers.contains(strikerPath)) {
      selectedStriker.value = strikerPath;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selectedStriker', strikerPath);
    }
  }
}
