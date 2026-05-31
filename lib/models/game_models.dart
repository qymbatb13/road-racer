import 'package:flutter/material.dart';

// ─── Lane System ───────────────────────────────────────────
const int kLaneCount = 3;
const double kLaneWidth = 110.0;
const double kRoadWidth = kLaneCount * kLaneWidth;

// ─── Object Sizes ──────────────────────────────────────────
const double kCarWidth = 60.0;
const double kCarHeight = 110.0;
const double kTrafficCarWidth = 58.0;
const double kTrafficCarHeight = 100.0;
const double kCoinSize = 28.0;
const double kNitroSize = 32.0;

// ─── Speed ─────────────────────────────────────────────────
const double kInitialSpeed = 200.0;
const double kMaxSpeed = 700.0;
const double kSpeedIncrement = 0.4;

// ─── Colors ────────────────────────────────────────────────
const Color kRoadColor = Color(0xFF1A1A2E);
const Color kLaneLineColor = Color(0xFF444466);
const Color kGrassColor = Color(0xFF0D2B0D);
const Color kCoinColor = Color(0xFFFFD700);
const Color kNitroColor = Color(0xFF00FFB3);

// ─── Game Object Types ─────────────────────────────────────
enum GameObjectType { trafficCar, coin, nitro }

// ─── Traffic Car colors ────────────────────────────────────
const List<Color> kTrafficColors = [
  Color(0xFFFF6B6B),
  Color(0xFF4ECDC4),
  Color(0xFFFFE66D),
  Color(0xFFA29BFE),
  Color(0xFFFF7675),
  Color(0xFF74B9FF),
  Color(0xFF55EFC4),
  Color(0xFFFD79A8),
];

// ─── Traffic Car shapes ────────────────────────────────────
const List<String> kTrafficEmojis = [
  '🚗',
  '🚕',
  '🚙',
  '🚌',
  '🚎',
  '🏎️',
  '🚑',
  '🚒'
];

class GameObject {
  double x;
  double y;
  GameObjectType type;
  Color color;
  String emoji;
  bool active;
  int laneIndex;

  GameObject({
    required this.x,
    required this.y,
    required this.type,
    this.color = Colors.white,
    this.emoji = '🚗',
    this.active = true,
    this.laneIndex = 0,
  });
}

class GameState {
  double playerLaneX = 0.0; // -1, 0, 1 (lane index offset)
  double playerY = 0.0; // set in game widget
  double speed = kInitialSpeed;
  int score = 0;
  int coins = 0;
  int distance = 0;
  bool isGameOver = false;
  bool isPaused = false;
  bool nitroActive = false;
  double nitroDuration = 0.0;
  double roadOffset = 0.0;
  List<GameObject> objects = [];
  int targetLane = 1; // 0, 1, 2
  int currentLane = 1;
  double laneTransitionProgress = 1.0; // 1.0 = fully in lane
  double nitroMeter = 0.0; // 0..1
  int multiplier = 1;

  double get speedKmh => speed * 0.36;
}
