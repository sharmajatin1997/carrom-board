import 'package:flutter/foundation.dart';
import '../components/coin.dart';

class TurnResult {
  final bool changeTurn;
  final List<CoinType> respawnCoins;
  
  TurnResult({required this.changeTurn, required this.respawnCoins});
}

abstract class GameRuleEngine {
  final ValueNotifier<bool> isPlayer1Turn = ValueNotifier(true);
  
  final ValueNotifier<int> p1Score = ValueNotifier(0);
  final ValueNotifier<int> p2Score = ValueNotifier(0);
  
  final ValueNotifier<int> p1WhiteCount = ValueNotifier(0);
  final ValueNotifier<int> p1BlackCount = ValueNotifier(0);
  final ValueNotifier<int> p2WhiteCount = ValueNotifier(0);
  final ValueNotifier<int> p2BlackCount = ValueNotifier(0);

  final ValueNotifier<bool> p1HasQueen = ValueNotifier(false);
  final ValueNotifier<bool> p2HasQueen = ValueNotifier(false);

  bool isQueenAwaitingCover = false;
  bool isQueenCovered = false;
  bool playerAttemptingCover = true;

  final ValueNotifier<String?> gameWinner = ValueNotifier(null);

  TurnResult evaluateTurn(List<CoinType> pocketedCoins, bool strikerFoul);
  
  void checkWinCondition() {
    if (this is ClassicRuleEngine) {
      if (p1WhiteCount.value == 9) gameWinner.value = 'Player 1';
      else if (p2BlackCount.value == 9) gameWinner.value = 'Player 2';
    } else {
      int totalPocketed = p1WhiteCount.value + p2WhiteCount.value + p1BlackCount.value + p2BlackCount.value;
      if (totalPocketed == 18 && isQueenCovered) {
        if (p1Score.value >= p2Score.value) gameWinner.value = 'Player 1';
        else gameWinner.value = 'Player 2';
      }
    }
  }
}

class ClassicRuleEngine extends GameRuleEngine {
  @override
  TurnResult evaluateTurn(List<CoinType> pocketedCoins, bool strikerFoul) {
    bool turnContinues = false;
    List<CoinType> respawnCoins = [];
    bool pocketedCover = false;
    bool pocketedQueenThisTurn = false;

    if (strikerFoul) {
      for (final coin in pocketedCoins) {
        respawnCoins.add(coin);
      }
      
      if (isPlayer1Turn.value && p1WhiteCount.value > 0) {
        p1WhiteCount.value--;
        respawnCoins.add(CoinType.white);
      } else if (!isPlayer1Turn.value && p2BlackCount.value > 0) {
        p2BlackCount.value--;
        respawnCoins.add(CoinType.black);
      }
      
      if (isQueenAwaitingCover && playerAttemptingCover == isPlayer1Turn.value) {
        isQueenAwaitingCover = false;
        if (!respawnCoins.contains(CoinType.red)) respawnCoins.add(CoinType.red);
      }
      
      return TurnResult(changeTurn: true, respawnCoins: respawnCoins);
    }
    
    for (final coin in pocketedCoins) {
      if (coin == CoinType.red) {
        if (!isQueenCovered) {
          pocketedQueenThisTurn = true;
          isQueenAwaitingCover = true;
          playerAttemptingCover = isPlayer1Turn.value;
          turnContinues = true;
        }
      } else if (coin == CoinType.white) {
        if (isPlayer1Turn.value) {
          if (p1WhiteCount.value == 8 && !isQueenCovered && !isQueenAwaitingCover && !pocketedCoins.contains(CoinType.red)) {
            respawnCoins.add(CoinType.white);
          } else {
            p1WhiteCount.value++;
            pocketedCover = true;
            turnContinues = true;
          }
        } else {
          p1WhiteCount.value++;
        }
      } else if (coin == CoinType.black) {
        if (!isPlayer1Turn.value) {
          if (p2BlackCount.value == 8 && !isQueenCovered && !isQueenAwaitingCover && !pocketedCoins.contains(CoinType.red)) {
            respawnCoins.add(CoinType.black);
          } else {
            p2BlackCount.value++;
            pocketedCover = true;
            turnContinues = true;
          }
        } else {
          p2BlackCount.value++;
        }
      }
    }
    
    if (isQueenAwaitingCover && playerAttemptingCover == isPlayer1Turn.value) {
      if (pocketedCover) {
        isQueenCovered = true;
        isQueenAwaitingCover = false;
        if (isPlayer1Turn.value) p1HasQueen.value = true;
        else p2HasQueen.value = true;
      } else if (!pocketedQueenThisTurn) {
        isQueenAwaitingCover = false;
        respawnCoins.add(CoinType.red);
        turnContinues = false;
      }
    }
    
    return TurnResult(changeTurn: !turnContinues, respawnCoins: respawnCoins);
  }
}

class FreestyleRuleEngine extends GameRuleEngine {
  @override
  TurnResult evaluateTurn(List<CoinType> pocketedCoins, bool strikerFoul) {
    bool turnContinues = false;
    List<CoinType> respawnCoins = [];
    bool pocketedCover = false;
    bool pocketedQueenThisTurn = false;
    
    if (strikerFoul) {
      for (final coin in pocketedCoins) {
        respawnCoins.add(coin);
      }
      if (isPlayer1Turn.value) {
        p1Score.value = (p1Score.value >= 10) ? p1Score.value - 10 : 0;
        if (p1WhiteCount.value > 0) {
          p1WhiteCount.value--;
          respawnCoins.add(CoinType.white);
        } else if (p1BlackCount.value > 0) {
          p1BlackCount.value--;
          respawnCoins.add(CoinType.black);
        }
      } else {
        p2Score.value = (p2Score.value >= 10) ? p2Score.value - 10 : 0;
        if (p2WhiteCount.value > 0) {
          p2WhiteCount.value--;
          respawnCoins.add(CoinType.white);
        } else if (p2BlackCount.value > 0) {
          p2BlackCount.value--;
          respawnCoins.add(CoinType.black);
        }
      }
      if (isQueenAwaitingCover && playerAttemptingCover == isPlayer1Turn.value) {
        isQueenAwaitingCover = false;
        if (!respawnCoins.contains(CoinType.red)) respawnCoins.add(CoinType.red);
      }
      return TurnResult(changeTurn: true, respawnCoins: respawnCoins);
    }
    
    for (final coin in pocketedCoins) {
      int points = 0;
      if (coin == CoinType.white) {
        points = 20;
        if (isPlayer1Turn.value) p1WhiteCount.value++; else p2WhiteCount.value++;
        pocketedCover = true;
      } else if (coin == CoinType.black) {
        points = 10;
        if (isPlayer1Turn.value) p1BlackCount.value++; else p2BlackCount.value++;
        pocketedCover = true;
      } else if (coin == CoinType.red) {
        if (!isQueenCovered) {
          pocketedQueenThisTurn = true;
          isQueenAwaitingCover = true;
          playerAttemptingCover = isPlayer1Turn.value;
        }
      }
      
      if (isPlayer1Turn.value) p1Score.value += points;
      else p2Score.value += points;
      
      turnContinues = true;
    }
    
    if (isQueenAwaitingCover && playerAttemptingCover == isPlayer1Turn.value) {
      if (pocketedCover) {
        isQueenCovered = true;
        isQueenAwaitingCover = false;
        if (isPlayer1Turn.value) {
          p1Score.value += 50;
          p1HasQueen.value = true;
        } else {
          p2Score.value += 50;
          p2HasQueen.value = true;
        }
      } else if (!pocketedQueenThisTurn) {
        isQueenAwaitingCover = false;
        respawnCoins.add(CoinType.red);
        turnContinues = false;
      }
    }
    
    return TurnResult(changeTurn: !turnContinues, respawnCoins: respawnCoins);
  }
}
