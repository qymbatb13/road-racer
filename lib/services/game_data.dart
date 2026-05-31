import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CarModel {
  final String id;
  final String name;
  final String emoji;
  final int price;
  final int speed;
  final int handling;
  final Color primaryColor;
  bool isUnlocked;
  int selectedColorIndex;

  CarModel({
    required this.id,
    required this.name,
    required this.emoji,
    required this.price,
    required this.speed,
    required this.handling,
    required this.primaryColor,
    this.isUnlocked = false,
    this.selectedColorIndex = 0,
  });
}

class GameData {
  static final GameData instance = GameData._();
  GameData._();

  late SharedPreferences _prefs;

  int coins = 0;
  int highScore = 0;
  int highDistance = 0;
  String selectedCarId = 'red_sport';
  Map<String, int> carColors = {};

  final List<CarModel> cars = [
    CarModel(
      id: 'red_sport',
      name: 'Red Sport',
      emoji: '🏎️',
      price: 0,
      speed: 6,
      handling: 7,
      primaryColor: const Color(0xFFFF3C3C),
      isUnlocked: true,
    ),
    CarModel(
      id: 'blue_turbo',
      name: 'Blue Turbo',
      emoji: '🚗',
      price: 500,
      speed: 7,
      handling: 8,
      primaryColor: const Color(0xFF3C7EFF),
    ),
    CarModel(
      id: 'neon_gt',
      name: 'Neon GT',
      emoji: '🚙',
      price: 1200,
      speed: 9,
      handling: 6,
      primaryColor: const Color(0xFF00FFB3),
    ),
    CarModel(
      id: 'police_car',
      name: 'Police Car',
      emoji: '🚓',
      price: 2000,
      speed: 8,
      handling: 9,
      primaryColor: const Color(0xFF6666FF),
    ),
    CarModel(
      id: 'cyber_car',
      name: 'Cyber Car',
      emoji: '🤖',
      price: 3500,
      speed: 10,
      handling: 8,
      primaryColor: const Color(0xFFFFD700),
    ),
    CarModel(
      id: 'drift_car',
      name: 'Drift King',
      emoji: '💨',
      price: 5000,
      speed: 9,
      handling: 10,
      primaryColor: const Color(0xFFFF6B00),
    ),
  ];

  final List<List<Color>> carColorPalettes = [
    [
      const Color(0xFFFF3C3C),
      const Color(0xFF3C7EFF),
      const Color(0xFF00FFB3),
      const Color(0xFFFFD700),
      const Color(0xFFFF6B00),
      const Color(0xFFFF3CEA)
    ],
  ];

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    coins = _prefs.getInt('coins') ?? 100;
    highScore = _prefs.getInt('highScore') ?? 0;
    highDistance = _prefs.getInt('highDistance') ?? 0;
    selectedCarId = _prefs.getString('selectedCarId') ?? 'red_sport';

    final unlockedList = _prefs.getStringList('unlockedCars') ?? ['red_sport'];
    for (final car in cars) {
      car.isUnlocked = unlockedList.contains(car.id);
      car.selectedColorIndex = _prefs.getInt('carColor_${car.id}') ?? 0;
    }
  }

  Future<void> save() async {
    await _prefs.setInt('coins', coins);
    await _prefs.setInt('highScore', highScore);
    await _prefs.setInt('highDistance', highDistance);
    await _prefs.setString('selectedCarId', selectedCarId);
    final unlockedList =
        cars.where((c) => c.isUnlocked).map((c) => c.id).toList();
    await _prefs.setStringList('unlockedCars', unlockedList);
    for (final car in cars) {
      await _prefs.setInt('carColor_${car.id}', car.selectedColorIndex);
    }
  }

  CarModel get selectedCar => cars.firstWhere((c) => c.id == selectedCarId);

  bool buyCar(String carId) {
    final car = cars.firstWhere((c) => c.id == carId);
    if (!car.isUnlocked && coins >= car.price) {
      coins -= car.price;
      car.isUnlocked = true;
      save();
      return true;
    }
    return false;
  }

  void addCoins(int amount) {
    coins += amount;
    save();
  }

  void updateHighScore(int score, int distance) {
    bool changed = false;
    if (score > highScore) {
      highScore = score;
      changed = true;
    }
    if (distance > highDistance) {
      highDistance = distance;
      changed = true;
    }
    if (changed) save();
  }
}
