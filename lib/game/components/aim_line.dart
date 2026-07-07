import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import '../carrom_game.dart';

class AimLine extends Component {
  final CarromGame game;
  
  AimLine(this.game);

  @override
  void render(Canvas canvas) {
    if (game.dragStart != null && game.dragCurrent != null) {
      final dragVector = game.dragStart! - game.dragCurrent!;
      if (dragVector.length > 5) {
        final aimDir = dragVector.normalized();
        final startPos = game.striker.body.position;
        
        // 1. Draw the faint drag circle limit at striker position
        final maxDragRadius = 3.0; // max drag limit mapped to world units
        final circlePaint = Paint()
          ..color = Colors.black.withOpacity(0.15)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(startPos.x, startPos.y), maxDragRadius, circlePaint);
        
        final dashPaint = Paint()
          ..color = Colors.black.withOpacity(0.3)
          ..strokeWidth = 0.05
          ..style = PaintingStyle.stroke;
          
        // Draw dotted edge for the circle
        for (double a = 0; a < pi * 2; a += 0.2) {
          canvas.drawLine(
            Offset(startPos.x + cos(a) * maxDragRadius, startPos.y + sin(a) * maxDragRadius),
            Offset(startPos.x + cos(a + 0.1) * maxDragRadius, startPos.y + sin(a + 0.1) * maxDragRadius),
            dashPaint,
          );
        }

        // Map drag length to line length in world units
        final lineLength = min(dragVector.length / 10, 20.0);
        
        // 2. Draw Orange Arrow extending FORWARD from the striker
        final arrowLength = min(1.5, lineLength);
        final arrowPaint = Paint()
          ..color = Colors.orangeAccent
          ..strokeWidth = 0.2
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
          
        final arrowEnd = startPos + aimDir * arrowLength;
        canvas.drawLine(Offset(startPos.x, startPos.y), Offset(arrowEnd.x, arrowEnd.y), arrowPaint);
        
        // Draw Arrow Head
        if (lineLength > 1.0) {
          final arrowHeadPath = Path();
          final headSize = 0.4;
          final angleL = pi * 0.85;
          final leftX = aimDir.x * cos(angleL) - aimDir.y * sin(angleL);
          final leftY = aimDir.x * sin(angleL) + aimDir.y * cos(angleL);
          final angleR = -pi * 0.85;
          final rightX = aimDir.x * cos(angleR) - aimDir.y * sin(angleR);
          final rightY = aimDir.x * sin(angleR) + aimDir.y * cos(angleR);

          arrowHeadPath.moveTo(arrowEnd.x, arrowEnd.y);
          arrowHeadPath.lineTo(arrowEnd.x + leftX * headSize, arrowEnd.y + leftY * headSize);
          arrowHeadPath.moveTo(arrowEnd.x, arrowEnd.y);
          arrowHeadPath.lineTo(arrowEnd.x + rightX * headSize, arrowEnd.y + rightY * headSize);
          
          final arrowHeadPaint = Paint()
            ..color = Colors.orangeAccent
            ..strokeWidth = 0.2
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke;
          canvas.drawPath(arrowHeadPath, arrowHeadPaint);
        }

        // 3. Draw Dotted White Line extending FORWARD past the arrow
        if (lineLength > arrowLength) {
          final powerRatio = lineLength / 20.0;
          final dotColor = Color.lerp(Colors.white, Colors.redAccent, powerRatio)!;
          
          final dotPaint = Paint()
            ..color = dotColor.withOpacity(0.9)
            ..style = PaintingStyle.fill;

          // Draw dotted line
          for (double i = arrowLength + 0.8; i < lineLength; i += 0.8) {
            final p = startPos + aimDir * i;
            canvas.drawCircle(Offset(p.x, p.y), 0.15, dotPaint); // Increased from 0.08 to 0.15
          }
        }
        
        // 4. Draw Dotted White Line extending BACKWARD (the pull visual)
        final pullDir = -aimDir; // Opposite direction
        // The pull length visually represents the drag
        final visualPullLength = min(dragVector.length / 50.0, maxDragRadius); 
        
        final pullDotPaint = Paint()
          ..color = Colors.white.withOpacity(0.9)
          ..style = PaintingStyle.fill;
          
        // Start drawing dots a little bit behind the striker
        for (double i = 0.6; i < visualPullLength; i += 0.6) {
          final p = startPos + pullDir * i;
          canvas.drawCircle(Offset(p.x, p.y), 0.12, pullDotPaint); // Increased from 0.06 to 0.12
        }
      }
    }
  }
}
