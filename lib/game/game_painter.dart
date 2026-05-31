import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../game/game_engine.dart';
import '../services/game_data.dart';

class GamePainter extends CustomPainter {
  final GameEngine engine;
  final GameData gd;

  GamePainter(this.engine, this.gd);

  @override
  void paint(Canvas canvas, Size size) {
    final state = engine.state;
    _drawBackground(canvas, size);
    _drawRoad(canvas, size, state);
    _drawObjects(canvas, state);
    _drawPlayerCar(canvas, size, state);
  }

  void _drawBackground(Canvas canvas, Size size) {
    // Sky/ground gradient
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0A0A1A), Color(0xFF0D1A0D)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    // Grass strips
    final grassPaint = Paint()..color = const Color(0xFF0B1F0B);
    final roadLeft = (size.width - kRoadWidth) / 2;
    canvas.drawRect(Rect.fromLTWH(0, 0, roadLeft, size.height), grassPaint);
    canvas.drawRect(
        Rect.fromLTWH(roadLeft + kRoadWidth, 0,
            size.width - roadLeft - kRoadWidth, size.height),
        grassPaint);

    // Grass texture lines
    final linePaint = Paint()
      ..color = const Color(0xFF0E280E)
      ..strokeWidth = 2;
    for (int i = 0; i < 5; i++) {
      canvas.drawLine(
        Offset(roadLeft / 2 + i * 6, 0),
        Offset(roadLeft / 2 + i * 6, size.height),
        linePaint,
      );
    }
  }

  void _drawRoad(Canvas canvas, Size size, GameState state) {
    final roadLeft = (size.width - kRoadWidth) / 2;

    // Road base
    final roadPaint = Paint()..color = const Color(0xFF1C1C2E);
    canvas.drawRect(
        Rect.fromLTWH(roadLeft, 0, kRoadWidth, size.height), roadPaint);

    // Road edges
    final edgePaint = Paint()
      ..color = const Color(0xFFFF9900)
      ..strokeWidth = 4;
    canvas.drawLine(
        Offset(roadLeft, 0), Offset(roadLeft, size.height), edgePaint);
    canvas.drawLine(
      Offset(roadLeft + kRoadWidth, 0),
      Offset(roadLeft + kRoadWidth, size.height),
      edgePaint,
    );

    // Dashed lane lines
    final dashPaint = Paint()
      ..color = const Color(0xFF3A3A55)
      ..strokeWidth = 2;
    const dashLen = 30.0;
    const dashGap = 20.0;
    final totalDash = dashLen + dashGap;

    for (int lane = 1; lane < kLaneCount; lane++) {
      final x = roadLeft + lane * kLaneWidth;
      double y = (state.roadOffset % totalDash) - dashLen;
      while (y < size.height) {
        canvas.drawLine(Offset(x, y), Offset(x, y + dashLen), dashPaint);
        y += totalDash;
      }
    }

    // Nitro glow effect on road
    if (state.nitroActive) {
      final glowPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF00FFB3).withValues(alpha: 0.0),
            const Color(0xFF00FFB3).withValues(alpha: 0.08),
          ],
        ).createShader(Rect.fromLTWH(roadLeft, 0, kRoadWidth, size.height));
      canvas.drawRect(
          Rect.fromLTWH(roadLeft, 0, kRoadWidth, size.height), glowPaint);
    }
  }

  void _drawObjects(Canvas canvas, GameState state) {
    final tp = TextPainter(textDirection: TextDirection.ltr);

    for (final obj in state.objects) {
      if (!obj.active) continue;

      if (obj.type == GameObjectType.trafficCar) {
        _drawTrafficCar(canvas, obj, tp);
      } else if (obj.type == GameObjectType.coin) {
        _drawCoin(canvas, obj);
      } else if (obj.type == GameObjectType.nitro) {
        _drawNitro(canvas, obj);
      }
    }
  }

  void _drawTrafficCar(Canvas canvas, GameObject obj, TextPainter tp) {
    // Shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawOval(
      Rect.fromCenter(
        center:
            Offset(obj.x + kTrafficCarWidth / 2, obj.y + kTrafficCarHeight - 8),
        width: kTrafficCarWidth * 0.8,
        height: 16,
      ),
      shadowPaint,
    );

    // Car body
    final bodyPaint = Paint()..color = obj.color;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
          obj.x + 4, obj.y + 10, kTrafficCarWidth - 8, kTrafficCarHeight - 20),
      const Radius.circular(8),
    );
    canvas.drawRRect(rect, bodyPaint);

    // Car roof
    final roofPaint = Paint()..color = obj.color.withValues(alpha: 0.7);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(obj.x + 10, obj.y + 20, kTrafficCarWidth - 20,
            kTrafficCarHeight * 0.45),
        const Radius.circular(6),
      ),
      roofPaint,
    );

    // Windshield
    final windPaint = Paint()
      ..color = const Color(0xFF88CCFF).withValues(alpha: 0.6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(obj.x + 13, obj.y + 24, kTrafficCarWidth - 26, 22),
        const Radius.circular(4),
      ),
      windPaint,
    );

    // Taillights
    final lightPaint = Paint()..color = const Color(0xFFFF4444);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(obj.x + 5, obj.y + kTrafficCarHeight - 22, 10, 8),
        const Radius.circular(2),
      ),
      lightPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(obj.x + kTrafficCarWidth - 15,
            obj.y + kTrafficCarHeight - 22, 10, 8),
        const Radius.circular(2),
      ),
      lightPaint,
    );
  }

  void _drawCoin(Canvas canvas, GameObject obj) {
    final cx = obj.x + kCoinSize / 2;
    final cy = obj.y + kCoinSize / 2;

    // Glow
    final glowPaint = Paint()
      ..color = kCoinColor.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(Offset(cx, cy), kCoinSize * 0.7, glowPaint);

    // Coin body
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0xFFFFFF88), kCoinColor, const Color(0xFFCC8800)],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(
          Rect.fromCircle(center: Offset(cx, cy), radius: kCoinSize / 2));
    canvas.drawCircle(Offset(cx, cy), kCoinSize / 2, paint);

    // $ symbol
    final tp = TextPainter(
      text: const TextSpan(
        text: '🪙',
        style: TextStyle(fontSize: 20),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  void _drawNitro(Canvas canvas, GameObject obj) {
    final cx = obj.x + kNitroSize / 2;
    final cy = obj.y + kNitroSize / 2;

    // Glow
    final glowPaint = Paint()
      ..color = kNitroColor.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(Offset(cx, cy), kNitroSize * 0.8, glowPaint);

    // Nitro body
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.white, kNitroColor, const Color(0xFF006644)],
      ).createShader(
          Rect.fromCircle(center: Offset(cx, cy), radius: kNitroSize / 2));
    canvas.drawCircle(Offset(cx, cy), kNitroSize / 2, paint);

    // N icon
    final tp = TextPainter(
      text: const TextSpan(
        text: '⚡',
        style: TextStyle(fontSize: 18),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  void _drawPlayerCar(Canvas canvas, Size size, GameState state) {
    final x = state.playerLaneX;
    final y = state.playerY;
    final car = gd.selectedCar;

    // Speed lines when nitro
    if (state.nitroActive) {
      final linePaint = Paint()
        ..color = kNitroColor.withValues(alpha: 0.6)
        ..strokeWidth = 2;
      for (int i = 0; i < 5; i++) {
        final lx = x + 10 + i * 10.0;
        canvas.drawLine(Offset(lx, y + kCarHeight),
            Offset(lx - 5, y + kCarHeight + 30 + i * 8), linePaint);
      }
    }

    // Shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + kCarWidth / 2, y + kCarHeight - 5),
        width: kCarWidth * 0.85,
        height: 18,
      ),
      shadowPaint,
    );

    // Exhaust flames
    if (state.nitroActive || state.speed > 300) {
      _drawExhaust(canvas, x, y, state.nitroActive);
    }

    // Car body
    final carColor = _getCarColor(car);
    final bodyPaint = Paint()..color = carColor;

    // Main body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + 5, y + 15, kCarWidth - 10, kCarHeight - 25),
        const Radius.circular(10),
      ),
      bodyPaint,
    );

    // Roof
    final roofPaint = Paint()..color = carColor.withValues(alpha: 0.85);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + 12, y + 8, kCarWidth - 24, kCarHeight * 0.5),
        const Radius.circular(8),
      ),
      roofPaint,
    );

    // Windshield
    final windPaint = Paint()
      ..color = const Color(0xFF88DDFF).withValues(alpha: 0.7);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + 14, y + 12, kCarWidth - 28, 28),
        const Radius.circular(5),
      ),
      windPaint,
    );

    // Rear window
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + 14, y + kCarHeight * 0.42, kCarWidth - 28, 22),
        const Radius.circular(4),
      ),
      windPaint,
    );

    // Headlights (bottom, facing forward)
    final headPaint = Paint()..color = const Color(0xFFFFFFAA);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + 6, y + kCarHeight - 18, 14, 9),
        const Radius.circular(3),
      ),
      headPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + kCarWidth - 20, y + kCarHeight - 18, 14, 9),
        const Radius.circular(3),
      ),
      headPaint,
    );

    // Taillights (top, since car moves up)
    final tailPaint = Paint()
      ..color = const Color(0xFFFF3333)
      ..maskFilter =
          state.nitroActive ? const MaskFilter.blur(BlurStyle.normal, 4) : null;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + 6, y + 16, 12, 7),
        const Radius.circular(2),
      ),
      tailPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + kCarWidth - 18, y + 16, 12, 7),
        const Radius.circular(2),
      ),
      tailPaint,
    );

    // Wheels
    _drawWheel(canvas, x + 4, y + 20);
    _drawWheel(canvas, x + kCarWidth - 14, y + 20);
    _drawWheel(canvas, x + 4, y + kCarHeight - 28);
    _drawWheel(canvas, x + kCarWidth - 14, y + kCarHeight - 28);

    // Nitro glow around car
    if (state.nitroActive) {
      final glowPaint = Paint()
        ..color = kNitroColor.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 6, y - 6, kCarWidth + 12, kCarHeight + 12),
          const Radius.circular(14),
        ),
        glowPaint,
      );
    }
  }

  void _drawWheel(Canvas canvas, double x, double y) {
    final wheelPaint = Paint()..color = const Color(0xFF111122);
    final rimPaint = Paint()..color = const Color(0xFF888899);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, 10, 14), const Radius.circular(3)),
      wheelPaint,
    );
    canvas.drawCircle(Offset(x + 5, y + 7), 4, rimPaint);
  }

  void _drawExhaust(Canvas canvas, double x, double y, bool nitro) {
    final colors = nitro
        ? [kNitroColor, const Color(0xFF00FF88), Colors.transparent]
        : [
            const Color(0xFFFF6600),
            const Color(0xFFFF3300),
            Colors.transparent
          ];
    final flamePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ).createShader(Rect.fromLTWH(x + 15, y - 5, kCarWidth - 30, 28));
    // Left exhaust
    canvas.drawOval(
      Rect.fromLTWH(x + 16, y - 20 - (nitro ? 10 : 0), 10, nitro ? 28 : 20),
      flamePaint,
    );
    // Right exhaust
    canvas.drawOval(
      Rect.fromLTWH(
          x + kCarWidth - 26, y - 20 - (nitro ? 10 : 0), 10, nitro ? 28 : 20),
      flamePaint,
    );
  }

  Color _getCarColor(car) {
    final colors = [
      const Color(0xFFFF3C3C),
      const Color(0xFF3C7EFF),
      const Color(0xFF00FFB3),
      const Color(0xFFFFD700),
      const Color(0xFFFF6B00),
      const Color(0xFFFF3CEA),
    ];
    final idx = car.selectedColorIndex.clamp(0, colors.length - 1);
    return colors[idx];
  }

  @override
  bool shouldRepaint(covariant GamePainter oldDelegate) => true;
}
