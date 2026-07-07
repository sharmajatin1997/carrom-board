import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../managers/board_manager.dart';

class CarromBoard extends BodyComponent {
  final double boardSize;
  final double imageSize;

  CarromBoard({required this.boardSize}) : imageSize = boardSize * 1.35;

  @override
  Body createBody() {
    final bodyDef = BodyDef(
      position: Vector2.zero(),
      type: BodyType.static,
    );
    final body = world.createBody(bodyDef);

    final shape = PolygonShape();
    final halfSize = boardSize / 2;
    
    // Top border
    shape.setAsBox(halfSize, 1, Vector2(0, -halfSize - 1), 0);
    body.createFixtureFromShape(shape)..restitution = 0.5 ..friction = 0.2;

    // Bottom border
    shape.setAsBox(halfSize, 1, Vector2(0, halfSize + 1), 0);
    body.createFixtureFromShape(shape)..restitution = 0.5 ..friction = 0.2;

    // Left border
    shape.setAsBox(1, halfSize, Vector2(-halfSize - 1, 0), 0);
    body.createFixtureFromShape(shape)..restitution = 0.5 ..friction = 0.2;

    // Right border
    shape.setAsBox(1, halfSize, Vector2(halfSize + 1, 0), 0);
    body.createFixtureFromShape(shape)..restitution = 0.5 ..friction = 0.2;

    return body;
  }

  late Sprite boardSprite;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Path looks like 'assets/images/board.png'. Sprite.load expects just the filename/path inside 'assets/images/'.
    // E.g., 'board.png' or 'boards/lotus.png'
    String fullPath = BoardManager().selectedBoard.value;
    String flamePath = fullPath.replaceFirst('assets/images/', '');
    boardSprite = await Sprite.load(flamePath);
  }

  @override
  void render(Canvas canvas) {
    boardSprite.renderRect(
      canvas,
      Rect.fromCenter(center: Offset.zero, width: imageSize, height: imageSize),
    );
  }
}
