import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';

enum CoinType { white, black, red }

class Coin extends BodyComponent {
  final Vector2 initialPosition;
  final CoinType type;
  final double radius = 0.9;

  bool isPocketing = false;
  double renderScale = 1.0;

  Coin({required this.initialPosition, required this.type});

  Body createBody() {
    final bodyDef = BodyDef(
      position: initialPosition,
      type: BodyType.dynamic,
      linearDamping: 0.8, // Increased from 0.4 for faster stopping
      angularDamping: 2.0, // Increased from 1.5
      userData: this,
    );
    final body = world.createBody(bodyDef);

    final shape = CircleShape()..radius = radius;
    final fixtureDef = FixtureDef(shape)
      ..restitution = 0.5
      ..density = 1.0
      ..friction = 0.2;
      
    body.createFixture(fixtureDef);
    return body;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isPocketing) {
      renderScale -= dt * 2.5; // Shrink slightly faster
      if (renderScale <= 0) {
        removeFromParent();
      }
    } else {
      // Force stop if moving very slowly to prevent endless crawling
      if (body.linearVelocity.length < 0.5 && body.linearVelocity.length > 0) {
        body.linearVelocity = Vector2.zero();
        body.angularVelocity = 0;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.scale(renderScale);
    final paint = Paint()
      ..color = type == CoinType.white 
          ? Colors.white 
          : (type == CoinType.black ? Colors.black : Colors.red);
          
    // Draw outer coin
    canvas.drawCircle(Offset.zero, radius, paint);
    
    // Draw inner details
    final innerPaint = Paint()
      ..color = type == CoinType.white ? Colors.grey[300]! : Colors.grey[800]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.1;
    canvas.drawCircle(Offset.zero, radius * 0.7, innerPaint);
    canvas.restore();
  }
}
