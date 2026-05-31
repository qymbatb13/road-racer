import 'dart:math';
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../services/game_data.dart';

class GameEngine {
  final GameState state = GameState();
  final Random _rng = Random();
  final Size screenSize;

  double _spawnTimer = 0;
  double _spawnInterval = 1.4;

  // Callbacks
  VoidCallback? onStateChanged;
  VoidCallback? onCollision;
  VoidCallback? onCoinCollected;
  VoidCallback? onNitroCollected;

  GameEngine({required this.screenSize}) {
    state.playerY = screenSize.height * 0.72;
    _resetPlayerLane();
  }

  void _resetPlayerLane() {
    state.currentLane = 1;
    state.targetLane = 1;
    state.playerLaneX = _laneToX(1);
    state.laneTransitionProgress = 1.0;
  }

  double _laneToX(int lane) {
    final roadLeft = (screenSize.width - kRoadWidth) / 2;
    return roadLeft + lane * kLaneWidth + kLaneWidth / 2 - kCarWidth / 2;
  }

  double get playerX => state.playerLaneX;

  // ─── Input ─────────────────────────────────────────────
  void swipeLeft() {
    if (state.isGameOver || state.isPaused) return;
    if (state.targetLane > 0) {
      state.targetLane--;
      state.laneTransitionProgress = 0.0;
    }
  }

  void swipeRight() {
    if (state.isGameOver || state.isPaused) return;
    if (state.targetLane < kLaneCount - 1) {
      state.targetLane++;
      state.laneTransitionProgress = 0.0;
    }
  }

  void activateNitro() {
    if (state.isGameOver || state.isPaused) return;
    if (state.nitroMeter >= 0.3) {
      state.nitroActive = true;
      state.nitroDuration = state.nitroMeter * 4.0;
      state.nitroMeter = 0;
    }
  }

  void togglePause() {
    state.isPaused = !state.isPaused;
  }

  // ─── Update ────────────────────────────────────────────
  void update(double dt) {
    if (state.isGameOver || state.isPaused) return;

    _updateSpeed(dt);
    _updateLaneTransition(dt);
    _updateNitro(dt);
    _updateRoadScroll(dt);
    _spawnObjects(dt);
    _updateObjects(dt);
    _checkCollisions();
    _updateScore(dt);
    onStateChanged?.call();
  }

  void _updateSpeed(double dt) {
    final baseSpeed = kInitialSpeed + state.score * 0.12;
    final targetSpeed = min(baseSpeed, kMaxSpeed);
    final boost = state.nitroActive ? 1.7 : 1.0;
    state.speed = targetSpeed * boost;
  }

  void _updateLaneTransition(double dt) {
    if (state.laneTransitionProgress < 1.0) {
      final speed = 6.0;
      state.laneTransitionProgress =
          min(1.0, state.laneTransitionProgress + dt * speed);
      final startX = _laneToX(state.currentLane);
      final endX = _laneToX(state.targetLane);
      final t = Curves.easeInOut.transform(state.laneTransitionProgress);
      state.playerLaneX = startX + (endX - startX) * t;
      if (state.laneTransitionProgress >= 1.0) {
        state.currentLane = state.targetLane;
        state.playerLaneX = endX;
      }
    }
  }

  void _updateNitro(double dt) {
    if (state.nitroActive) {
      state.nitroDuration -= dt;
      if (state.nitroDuration <= 0) {
        state.nitroActive = false;
        state.nitroDuration = 0;
      }
    }
  }

  void _updateRoadScroll(double dt) {
    state.roadOffset =
        (state.roadOffset + state.speed * dt) % (screenSize.height);
  }

  void _spawnObjects(double dt) {
    _spawnTimer += dt;
    _spawnInterval = max(0.5, 1.6 - state.score * 0.0008);

    if (_spawnTimer >= _spawnInterval) {
      _spawnTimer = 0;
      _doSpawn();
    }
  }

  void _doSpawn() {
    final roll = _rng.nextDouble();
    final lane = _rng.nextInt(kLaneCount);
    final x = _laneToX(lane);

    if (roll < 0.55) {
      // Traffic car
      _spawnTrafficCar(lane, x);
    } else if (roll < 0.75) {
      // Coin row
      _spawnCoinRow();
    } else if (roll < 0.88) {
      // Single coin
      state.objects.add(GameObject(
        x: x + (kLaneWidth - kCoinSize) / 2,
        y: -kCoinSize,
        type: GameObjectType.coin,
        laneIndex: lane,
      ));
    } else {
      // Nitro
      state.objects.add(GameObject(
        x: x + (kLaneWidth - kNitroSize) / 2,
        y: -kNitroSize,
        type: GameObjectType.nitro,
        laneIndex: lane,
      ));
    }
  }

  void _spawnTrafficCar(int lane, double x) {
    final color = kTrafficColors[_rng.nextInt(kTrafficColors.length)];
    final emoji = kTrafficEmojis[_rng.nextInt(kTrafficEmojis.length)];
    state.objects.add(GameObject(
      x: x,
      y: -kTrafficCarHeight - 20,
      type: GameObjectType.trafficCar,
      color: color,
      emoji: emoji,
      laneIndex: lane,
    ));
  }

  void _spawnCoinRow() {
    for (int i = 0; i < kLaneCount; i++) {
      if (_rng.nextDouble() > 0.4) {
        final x = _laneToX(i);
        state.objects.add(GameObject(
          x: x + (kLaneWidth - kCoinSize) / 2,
          y: -kCoinSize - i * 50.0,
          type: GameObjectType.coin,
          laneIndex: i,
        ));
      }
    }
  }

  void _updateObjects(double dt) {
    final effectiveSpeed = state.speed;
    for (final obj in state.objects) {
      if (!obj.active) continue;
      // Traffic moves slower (relative motion)
      if (obj.type == GameObjectType.trafficCar) {
        obj.y += (effectiveSpeed - 80) * dt;
      } else {
        obj.y += effectiveSpeed * dt;
      }
    }
    state.objects
        .removeWhere((o) => o.y > screenSize.height + 100 || !o.active);
  }

  void _checkCollisions() {
    final px = state.playerLaneX;
    final py = state.playerY;

    for (final obj in state.objects) {
      if (!obj.active) continue;

      if (obj.type == GameObjectType.trafficCar) {
        // Tight collision box
        final overlapX =
            px < obj.x + kTrafficCarWidth - 12 && px + kCarWidth > obj.x + 12;
        final overlapY =
            py < obj.y + kTrafficCarHeight - 10 && py + kCarHeight > obj.y + 10;
        if (overlapX && overlapY) {
          obj.active = false;
          _triggerGameOver();
          return;
        }
      } else if (obj.type == GameObjectType.coin) {
        const margin = 10.0;
        final overlapX =
            px + margin < obj.x + kCoinSize && px + kCarWidth - margin > obj.x;
        final overlapY =
            py + margin < obj.y + kCoinSize && py + kCarHeight - margin > obj.y;
        if (overlapX && overlapY) {
          obj.active = false;
          state.coins++;
          onCoinCollected?.call();
        }
      } else if (obj.type == GameObjectType.nitro) {
        const margin = 8.0;
        final overlapX =
            px + margin < obj.x + kNitroSize && px + kCarWidth - margin > obj.x;
        final overlapY = py + margin < obj.y + kNitroSize &&
            py + kCarHeight - margin > obj.y;
        if (overlapX && overlapY) {
          obj.active = false;
          state.nitroMeter = min(1.0, state.nitroMeter + 0.35);
          onNitroCollected?.call();
        }
      }
    }
  }

  void _updateScore(double dt) {
    state.score += (state.speed * dt * 0.1).toInt();
    state.distance += (state.speed * dt / 10).toInt();
  }

  void _triggerGameOver() {
    state.isGameOver = true;
    final gd = GameData.instance;
    gd.addCoins(state.coins);
    gd.updateHighScore(state.score, state.distance);
    onCollision?.call();
  }

  void restart() {
    state.isGameOver = false;
    state.isPaused = false;
    state.score = 0;
    state.coins = 0;
    state.distance = 0;
    state.speed = kInitialSpeed;
    state.roadOffset = 0;
    state.objects.clear();
    state.nitroActive = false;
    state.nitroMeter = 0;
    state.nitroDuration = 0;
    _spawnTimer = 0;
    _spawnInterval = 1.4;
    _resetPlayerLane();
  }
}
