import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BoardManager {
  static final BoardManager _instance = BoardManager._internal();
  factory BoardManager() => _instance;
  BoardManager._internal();

  final ValueNotifier<String> selectedBoard = ValueNotifier<String>('assets/images/boards/oak_classic.png');

  final List<String> availableBoards = [
    'assets/images/boards/oak_classic.png',
    'assets/images/boards/maple_clean.png',
    'assets/images/boards/royal.png',
    'assets/images/boards/lotus.png',
    'assets/images/boards/dragon.png',
  ];

  final Map<String, String> boardNames = {
    'assets/images/boards/oak_classic.png': 'Oak Classic',
    'assets/images/boards/maple_clean.png': 'Clean Maple',
    'assets/images/boards/royal.png': 'Royal',
    'assets/images/boards/lotus.png': 'Lotus',
    'assets/images/boards/dragon.png': 'Dragon',
  };

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedBoard = prefs.getString('selectedBoard');
    if (savedBoard != null && availableBoards.contains(savedBoard)) {
      selectedBoard.value = savedBoard;
    }
  }

  Future<void> setBoard(String boardPath) async {
    if (availableBoards.contains(boardPath)) {
      selectedBoard.value = boardPath;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selectedBoard', boardPath);
    }
  }
}
