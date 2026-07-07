import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import '../../managers/striker_manager.dart';

class Striker extends BodyComponent {
  Vector2 initialPosition;
  final double radius = 1.7; // Sweet spot between 1.2 and 2.0
  bool isPocketing = false;
  double renderScale = 1.0;
  
  Sprite? sprite;

  Striker({required this.initialPosition});

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Load the selected sprite
    String fullPath = StrikerManager().selectedStriker.value;
    // Flame's load method automatically prefixes 'assets/images/'
    String flamePath = fullPath.replaceFirst('assets/images/', '');
    sprite = await Sprite.load(flamePath);
  }

  @override
  Body createBody() {
    final bodyDef = BodyDef(
      position: initialPosition,
      type: BodyType.dynamic,
      linearDamping: 0.8,
      angularDamping: 2.0,
      userData: this,
    );
    final body = world.createBody(bodyDef);

    final shape = CircleShape()..radius = radius;
    final fixtureDef = FixtureDef(shape)
      ..restitution = 0.6
      ..density = 3.0
      ..friction = 0.2;
      
    body.createFixture(fixtureDef);
    return body;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isPocketing) {
      renderScale -= dt * 2.5;
      if (renderScale <= 0) {
        isPocketing = false;
        renderScale = 1.0;
        body.setType(BodyType.dynamic);
        body.setTransform(initialPosition, 0);
        body.linearVelocity = Vector2.zero();
        body.angularVelocity = 0;
      }
    } else {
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
    
    if (sprite != null) {
      // Create a circular clipping path to ensure the image stays perfectly round
      final path = Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: radius));
      canvas.clipPath(path);
      
      sprite!.render(
        canvas,
        position: Vector2(-radius, -radius),
        size: Vector2(radius * 2, radius * 2),
      );
      
      // Draw a sleek metallic border ring to cover any jagged clipped edges
      final borderPaint = Paint()
        ..color = const Color(0xFFFFD700) // Golden
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.1;
      canvas.drawCircle(Offset.zero, radius, borderPaint);
    } else {
      // Fallback
      final paint = Paint()..color = Colors.blue;
      canvas.drawCircle(Offset.zero, radius, paint);
      
      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.2;
      canvas.drawCircle(Offset.zero, radius, borderPaint);
      
      canvas.drawLine(Offset(-radius + 0.2, 0), Offset(radius - 0.2, 0), borderPaint);
      canvas.drawLine(Offset(0, -radius + 0.2), Offset(0, radius - 0.2), borderPaint);
    }
    
    canvas.restore();
  }

  void resetPosition(Vector2 pos) {
    body.setTransform(pos, 0);
    body.linearVelocity = Vector2.zero();
    body.angularVelocity = 0;
  }

  void strike(Vector2 impulse) {
    body.applyLinearImpulse(impulse);
  }
}
