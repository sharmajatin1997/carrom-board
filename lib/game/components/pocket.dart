import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import 'coin.dart';
import 'striker.dart';
import '../carrom_game.dart';

class Pocket extends BodyComponent with ContactCallbacks {
  final Vector2 position;
  final CarromGame game;
  final double radius = 1.5; // Sensor covers the whole visual hole
  
  final List<Object> _overlappingObjects = [];

  Pocket({required this.position, required this.game});

  @override
  Body createBody() {
    final bodyDef = BodyDef(
      position: position,
      type: BodyType.static,
      userData: this,
    );
    final body = world.createBody(bodyDef);

    final shape = CircleShape()..radius = radius;
    final fixtureDef = FixtureDef(shape)..isSensor = true;
      
    body.createFixture(fixtureDef);
    return body;
  }

  @override
  void beginContact(Object other, Contact contact) {
    if (other is Coin || other is Striker) {
      _overlappingObjects.add(other);
    }
  }

  @override
  void endContact(Object other, Contact contact) {
    _overlappingObjects.remove(other);
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    for (final other in _overlappingObjects.toList()) {
      if (other is Coin) {
        if (other.isPocketing) continue;
        
        final dist = other.body.position.distanceTo(position);
        if (dist < 0.7) {
          _pocketCoin(other);
        }
      } else if (other is Striker) {
        if (other.isPocketing) continue;
        
        final dist = other.body.position.distanceTo(position);
        if (dist < 0.7) {
          _pocketStriker(other);
        }
      }
    }
  }

  void _pocketCoin(Coin other) {
    other.isPocketing = true;
    game.coins.remove(other);
    
    Future.microtask(() {
      other.body.setType(BodyType.kinematic);
      // Suck the coin towards the center of the pocket
      final toCenter = position - other.body.position;
      other.body.linearVelocity = toCenter * 4.0;
      other.body.angularVelocity = 0;
    });

    game.currentTurnPocketedCoins.add(other.type);
  }

  void _pocketStriker(Striker other) {
    other.isPocketing = true;

    Future.microtask(() {
      other.body.setType(BodyType.kinematic);
      // Suck the striker towards the center of the pocket
      final toCenter = position - other.body.position;
      other.body.linearVelocity = toCenter * 4.0;
      other.body.angularVelocity = 0;
    });
    
    game.currentTurnStrikerFoul = true;
  }

  @override
  void render(Canvas canvas) {
    // Invisible
  }
}
