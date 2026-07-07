import 'dart:math';
import 'package:flame/events.dart';
import 'package:flame/components.dart';
import 'package:flame/camera.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import 'components/board.dart';
import 'components/coin.dart';
import 'components/pocket.dart';
import 'components/striker.dart';
import 'components/aim_line.dart';

import 'rules/game_rule_engine.dart';

class AITarget {
  final Coin coin;
  final double strikerX;
  final double score;
  AITarget(this.coin, this.strikerX, this.score);
}

class CarromGame extends Forge2DGame with PanDetector {
  final String mode;
  final String rule;
  
  late CarromBoard board;
  late Striker striker;
  final List<Coin> coins = [];
  
  Vector2? dragStart;
  Vector2? dragCurrent;
  Vector2? strikerPreDragPosition;
  
  late final GameRuleEngine ruleEngine;
  final List<CoinType> currentTurnPocketedCoins = [];
  bool currentTurnStrikerFoul = false;

  final ValueNotifier<bool> isBoardResting = ValueNotifier(true);
  bool hasStruckThisTurn = false;

  // The visual baseline Y coordinate for the striker
  double get strikerBaselineY => board.boardSize / 2 - 3.8;

  @override
  void update(double dt) {
    super.update(dt);
    
    bool resting = true;
    
    // Check if striker is moving, pocketing, or user is aiming
    if (striker.body.linearVelocity.length > 0.1 || striker.isPocketing || dragStart != null) {
      resting = false;
    }
    
    // Check if any coins are moving
    if (resting) {
      for (final coin in coins) {
        if (coin.body.linearVelocity.length > 0.1 || coin.isPocketing) {
          resting = false;
          break;
        }
      }
    }

    if (isBoardResting.value != resting) {
      isBoardResting.value = resting;
      if (resting && hasStruckThisTurn) {
        hasStruckThisTurn = false;
        // Board just came to rest, evaluate turn
        TurnResult result = ruleEngine.evaluateTurn(currentTurnPocketedCoins, currentTurnStrikerFoul);
        currentTurnPocketedCoins.clear();
        currentTurnStrikerFoul = false;
        
        for (var coinType in result.respawnCoins) {
          respawnCoin(coinType);
        }
        
        ruleEngine.checkWinCondition();
        if (ruleEngine.gameWinner.value != null) {
          return; // Game over, stop playing turns!
        }
        
        if (result.changeTurn) {
          ruleEngine.isPlayer1Turn.value = !ruleEngine.isPlayer1Turn.value;
        }

        // Spawn striker at correct baseline
        if (!ruleEngine.isPlayer1Turn.value && mode == 'computer') {
          striker.resetPosition(Vector2(0, -strikerBaselineY));
          _playAITurn();
        } else if (!ruleEngine.isPlayer1Turn.value && mode == 'friend') {
          striker.resetPosition(Vector2(0, -strikerBaselineY));
        } else {
          striker.resetPosition(Vector2(0, strikerBaselineY));
        }
      }
    }
  }

  void respawnCoin(CoinType type) {
    // Find an empty spot near the center to avoid physics explosions
    Vector2 spawnPos = Vector2.zero();
    double radius = 2.0;
    
    // Check points in a small spiral
    List<Vector2> checkPoints = [
      Vector2.zero(),
      Vector2(0, radius), Vector2(0, -radius), Vector2(radius, 0), Vector2(-radius, 0),
      Vector2(radius, radius), Vector2(-radius, -radius), Vector2(radius, -radius), Vector2(-radius, radius)
    ];
    
    for (var pos in checkPoints) {
      bool valid = true;
      for (final coin in coins) {
        Vector2 posToCheck = coin.isLoaded ? coin.body.position : coin.initialPosition;
        if (posToCheck.distanceTo(pos) < 1.0) {
          valid = false;
          break;
        }
      }
      if (valid) {
        spawnPos = pos;
        break;
      }
    }

    final newCoin = Coin(type: type, initialPosition: spawnPos);
    coins.add(newCoin);
    world.add(newCoin);
  }

  Future<void> _playAITurn() async {
    // Wait 1 second before starting to feel natural
    await Future.delayed(const Duration(seconds: 1));
    if (coins.isEmpty) return;
    
    // Determine valid target types
    List<Coin> validTargets = [];
    if (rule == 'classic') {
      validTargets = coins.where((c) => c.type == CoinType.black).toList();
      if (!ruleEngine.isQueenCovered && !ruleEngine.isQueenAwaitingCover) {
        final red = coins.where((c) => c.type == CoinType.red).firstOrNull;
        if (red != null) validTargets.add(red);
      }
    } else {
      validTargets = coins.toList();
    }
    
    if (validTargets.isEmpty) validTargets = coins.toList(); // Fallback

    // Pockets positions
    final inset = board.boardSize / 2 - 1.5;
    final List<Vector2> pockets = [
      Vector2(-inset, -inset),
      Vector2(inset, -inset),
      Vector2(-inset, inset),
      Vector2(inset, inset),
    ];

    AITarget? bestTarget;

    for (final coin in validTargets) {
      for (final pocket in pockets) {
        final coinToPocket = pocket - coin.body.position;
        final distToPocket = coinToPocket.length;
        
        // Try multiple striker positions on the baseline
        for (double sx = -8.0; sx <= 8.0; sx += 2.0) {
          Vector2 strikerPos = Vector2(sx, -strikerBaselineY);
          final strikerToCoin = coin.body.position - strikerPos;
          
          // Calculate cut angle (0 is a perfectly straight shot)
          double cutAngle = strikerToCoin.normalized().angleTo(coinToPocket.normalized()).abs();
          
          if (cutAngle > pi / 2.5) continue; // Ignore shots that are too sharp (> ~72 degrees)
          
          // Calculate score: lower angle is better, shorter distance is better
          double score = 1000 - (cutAngle * 500) - (distToPocket * 10);
          
          // Check for obstructions between striker and coin
          bool obstructed = false;
          for (final obstacle in coins) {
            if (obstacle == coin) continue;
            // Point-line distance
            final pathLen = strikerToCoin.length;
            final pathDir = strikerToCoin.normalized();
            final toObstacle = obstacle.body.position - strikerPos;
            final projection = toObstacle.dot(pathDir);
            
            if (projection > 0 && projection < pathLen) {
              final perpDist = (toObstacle - (pathDir * projection)).length;
              if (perpDist < 2.0) { // 1.2 striker + 0.9 coin
                obstructed = true;
                break;
              }
            }
          }
          if (obstructed) score -= 1000; // Heavily penalize obstructed shots
          
          // Check for obstructions between coin and pocket
          bool pocketObstructed = false;
          for (final obstacle in coins) {
            if (obstacle == coin) continue;
            final pathLen = coinToPocket.length;
            final pathDir = coinToPocket.normalized();
            final toObstacle = obstacle.body.position - coin.body.position;
            final projection = toObstacle.dot(pathDir);
            
            if (projection > 0 && projection < pathLen) {
              final perpDist = (toObstacle - (pathDir * projection)).length;
              if (perpDist < 1.8) { // 0.9 + 0.9 coin diameters
                pocketObstructed = true;
                break;
              }
            }
          }
          if (pocketObstructed) score -= 1000;

          if (bestTarget == null || score > bestTarget.score) {
            bestTarget = AITarget(coin, sx, score);
          }
        }
      }
    }

    Coin targetCoin = bestTarget?.coin ?? validTargets.first;
    double targetX = _getValidStrikerX(bestTarget?.strikerX ?? targetCoin.body.position.x, -strikerBaselineY);
    double startX = _getValidStrikerX(0.0, -strikerBaselineY);
    striker.resetPosition(Vector2(startX, -strikerBaselineY));
    
    int slideSteps = 25;
    for (int i = 0; i <= slideSteps; i++) {
      double t = i / slideSteps;
      // Simple ease-out
      double currentX = startX + (targetX - startX) * (t * (2 - t)); 
      currentX = _getValidStrikerX(currentX, -strikerBaselineY);
      striker.resetPosition(Vector2(currentX, -strikerBaselineY));
      await Future.delayed(const Duration(milliseconds: 20));
    }

    // 2. Think for half a second
    await Future.delayed(const Duration(milliseconds: 500));

    // 3. Simulate dragging back to aim
    final toCoin = targetCoin.body.position - striker.body.position;
    final aimDir = toCoin.normalized();
    double pullDistance = 15.0; // Simulate pulling back 15 units
    
    Vector2 fakeDragStart = Vector2.zero();
    dragStart = fakeDragStart;
    
    int pullSteps = 30;
    for (int i = 0; i <= pullSteps; i++) {
      double t = i / pullSteps;
      // Ease-out pull
      double currentPull = pullDistance * (t * (2 - t)); 
      // dragVector = dragStart - dragCurrent => dragCurrent = dragStart - dragVector
      // dragVector = aimDir * (currentPull * 10) since aimLine divides by 10
      Vector2 dragVector = aimDir * (currentPull * 10);
      dragCurrent = fakeDragStart - dragVector;
      
      await Future.delayed(const Duration(milliseconds: 25));
    }

    // 4. Final pause before shooting
    await Future.delayed(const Duration(milliseconds: 300));
    
    // 5. Release and Strike!
    dragStart = null;
    dragCurrent = null;
    // Match the player's max power: pullDistance * 10 * 6.0 = 15.0 * 10 * 6.0 = 900.0
    // We add some randomness to the power so AI doesn't always shoot max power.
    final double aiPower = 600.0 + (Random().nextDouble() * 300.0); 
    final impulse = aimDir * aiPower;
    hasStruckThisTurn = true;
    striker.strike(impulse);
  }

  CarromGame({required this.mode, required this.rule}) : super(
    gravity: Vector2.zero(),
    camera: CameraComponent(
      viewfinder: Viewfinder()
        ..zoom = 9.5 // Adjusted zoom to show full board with edges
        ..anchor = Anchor.center
        ..position = Vector2.zero(),
    ),
  ) {
    if (rule == 'classic') {
      ruleEngine = ClassicRuleEngine();
    } else {
      ruleEngine = FreestyleRuleEngine();
    }
  }

  @override
  Color backgroundColor() => Colors.transparent;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // 1. Add Board
    board = CarromBoard(boardSize: 30);
    await world.add(board);

    // 2. Add Pockets
    final inset = board.boardSize / 2 - 1.5;
    await world.add(Pocket(position: Vector2(-inset, -inset), game: this));
    await world.add(Pocket(position: Vector2(inset, -inset), game: this));
    await world.add(Pocket(position: Vector2(-inset, inset), game: this));
    await world.add(Pocket(position: Vector2(inset, inset), game: this));

    // 3. Add 19 Coins
    _setup19Coins();

    // 4. Add Striker
    striker = Striker(initialPosition: Vector2(0, strikerBaselineY));
    await world.add(striker);

    // 5. Add AimLine
    await world.add(AimLine(this));
  }

  void _setup19Coins() async {
    final double r = 0.9; // Coin radius
    final double padding = 0.1; // Small gap so they don't overlap exactly
    
    // Center: Red Queen
    final redCoin = Coin(initialPosition: Vector2.zero(), type: CoinType.red);
    await world.add(redCoin);
    coins.add(redCoin);

    // Inner ring (6 coins)
    final double innerDist = (r * 2) + padding;
    for (int i = 0; i < 6; i++) {
      final angle = i * (pi / 3);
      final pos = Vector2(cos(angle) * innerDist, sin(angle) * innerDist);
      final type = i % 2 == 0 ? CoinType.white : CoinType.black;
      final coin = Coin(initialPosition: pos, type: type);
      await world.add(coin);
      coins.add(coin);
    }

    // Outer ring (12 coins)
    final double outerDist = (r * 4) + (padding * 2);
    // Outer ring corners
    for (int i = 0; i < 6; i++) {
      final angle = i * (pi / 3);
      final pos = Vector2(cos(angle) * outerDist, sin(angle) * outerDist);
      final type = i % 2 == 0 ? CoinType.black : CoinType.white;
      final coin = Coin(initialPosition: pos, type: type);
      await world.add(coin);
      coins.add(coin);
    }
    
    // Outer ring sides (between corners)
    final double sideDist = innerDist * sqrt(3); // distance to the middle coin
    for (int i = 0; i < 6; i++) {
      final angle = (i * (pi / 3)) + (pi / 6);
      final pos = Vector2(cos(angle) * sideDist, sin(angle) * sideDist);
      final type = i % 2 == 0 ? CoinType.white : CoinType.black;
      final coin = Coin(initialPosition: pos, type: type);
      await world.add(coin);
      coins.add(coin);
    }
  }

  double _getValidStrikerX(double desiredX, double baselineY) {
    double minX = -8.5;
    double maxX = 8.5;
    double targetX = desiredX;

    // Iterative push out to avoid overlapping coins
    for (int iter = 0; iter < 3; iter++) {
      for (final coin in coins) {
        double dist = Vector2(targetX, baselineY).distanceTo(coin.body.position);
        double minRadius = 2.7; // Striker 1.7 + Coin 0.9 + 0.1 margin
        if (dist < minRadius) {
          if (targetX < coin.body.position.x) {
            targetX = coin.body.position.x - minRadius;
          } else {
            targetX = coin.body.position.x + minRadius;
          }
        }
      }
    }
    return targetX.clamp(minX, maxX);
  }

  // Update striker position from UI slider (range 0.0 to 1.0)
  void setStrikerSliderPosition(double value) {
    if (striker.body.linearVelocity.length > 0.1) return; // Don't move if sliding
    
    final minX = -8.5;
    final maxX = 8.5;
    double targetX = minX + (maxX - minX) * value;
    
    targetX = _getValidStrikerX(targetX, strikerBaselineY);
    striker.resetPosition(Vector2(targetX, strikerBaselineY));
  }

  @override
  void onPanStart(DragStartInfo info) {
    if (isBoardResting.value && !hasStruckThisTurn) {
      if (mode == 'computer' && !ruleEngine.isPlayer1Turn.value) return;
      dragStart = info.eventPosition.global;
      dragCurrent = dragStart;
    }
  }

  @override
  void onPanUpdate(DragUpdateInfo info) {
    if (dragStart != null) {
      dragCurrent = info.eventPosition.global;
      Vector2 dragVector = dragStart! - dragCurrent!;
      
      final maxDrag = 150.0;
      if (dragVector.length > maxDrag) {
        dragVector.scale(maxDrag / dragVector.length);
        dragCurrent = dragStart! - dragVector;
      }
    }
  }

  @override
  void onPanEnd(DragEndInfo info) {
    if (dragStart != null && dragCurrent != null) {
      Vector2 dragVector = dragStart! - dragCurrent!;
      
      // If drag distance is very small, cancel the shot
      if (dragVector.length < 5.0) {
        dragStart = null;
        dragCurrent = null;
        return;
      }
      
      final maxDrag = 150.0;
      if (dragVector.length > maxDrag) {
        dragVector.scale(maxDrag / dragVector.length);
      }
      
      hasStruckThisTurn = true;
      striker.strike(dragVector * 6.0);
    }
    dragStart = null;
    dragCurrent = null;
  }
}
