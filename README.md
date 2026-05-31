# 🏎️ Road Racer — Flutter Infinite Racing Game

A complete Flutter racing game with infinite road, traffic avoidance, coins, nitro boost, and a full garage system.

---

## 📦 Project Structure

```
road_racer/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── models/
│   │   └── game_models.dart         # GameState, GameObject, constants
│   ├── game/
│   │   ├── game_engine.dart         # All game logic (physics, spawning, collision)
│   │   └── game_painter.dart        # CustomPainter — renders road, cars, coins
│   ├── screens/
│   │   ├── loading_screen.dart      # Splash + loading bar
│   │   ├── main_menu_screen.dart    # Main menu with Play/Garage/Settings
│   │   ├── race_screen.dart         # Main gameplay screen with HUD
│   │   ├── game_over_screen.dart    # Results screen with records
│   │   ├── garage_screen.dart       # Car carousel, color picker, shop
│   │   └── settings_screen.dart    # Sound/vibration toggles, reset
│   └── services/
│       └── game_data.dart           # SharedPreferences persistence
├── pubspec.yaml
└── README.md
```

---

## 🚀 Setup & Run

### Prerequisites
- Flutter SDK 3.10+
- Dart 3.0+
- Android Studio / VS Code with Flutter plugin

### Steps

```bash
# 1. Create new Flutter project
flutter create road_racer
cd road_racer

# 2. Replace lib/ folder with provided files
# (copy all files from this zip into the corresponding folders)

# 3. Replace pubspec.yaml with provided one

# 4. Install dependencies
flutter pub get

# 5. Run on device or emulator
flutter run
```

### For Android release:
```bash
flutter build apk --release
```

### For iOS:
```bash
flutter build ios --release
```

---

## 🎮 Controls

| Action | Control |
|--------|---------|
| Move left | Swipe left OR tap ← button |
| Move right | Swipe right OR tap → button |
| Nitro | Tap ⚡ button (needs charge) |
| Pause | Tap ⏸ top-right |

---

## 🎯 Gameplay Features

- **3-lane road** with smooth lane switching (animated easing)
- **Traffic cars** — avoid them or it's game over
- **Coins 🪙** — collect them, use to buy new cars
- **Nitro ⚡** — collect nitro pickups, press button to boost speed 1.7x
- **Score** — based on distance + speed
- **Increasing difficulty** — speed and traffic density grow over time
- **High score tracking** — persisted across sessions

---

## 🚗 Cars

| Car | Price | Speed | Handling |
|-----|-------|-------|----------|
| Red Sport 🏎️ | Free | 6/10 | 7/10 |
| Blue Turbo 🚗 | 500 🪙 | 7/10 | 8/10 |
| Neon GT 🚙 | 1200 🪙 | 9/10 | 6/10 |
| Police Car 🚓 | 2000 🪙 | 8/10 | 9/10 |
| Cyber Car 🤖 | 3500 🪙 | 10/10 | 8/10 |
| Drift King 💨 | 5000 🪙 | 9/10 | 10/10 |

---

## 🎨 Car Colors
Each car can be painted in 8 colors from the garage.

---

## 📱 Screens

1. **Loading** — Logo + animated car + progress bar
2. **Main Menu** — Play, Garage, Settings + high score display
3. **Race** — Gameplay with HUD (score, speed, coins, nitro bar)
4. **Pause** — Overlay with resume/quit
5. **Game Over** — Stats (score, coins, distance, record) + restart
6. **Garage** — PageView car carousel + stats + color picker + buy
7. **Settings** — Toggles + version info + reset progress

---

## 🔧 Dependencies

```yaml
shared_preferences: ^2.2.2   # Saving game data
google_fonts: ^6.1.0          # Optional fonts
flutter_animate: ^4.5.0       # Animations
audioplayers: ^5.2.1          # Sound (ready to integrate)
```

---

## 🔊 Adding Sound (optional)

The `audioplayers` dependency is included. To add sounds:

1. Add audio files to `assets/sounds/`
2. Update `pubspec.yaml`:
   ```yaml
   assets:
     - assets/sounds/
   ```
3. In `race_screen.dart`:
   ```dart
   import 'package:audioplayers/audioplayers.dart';
   
   final _player = AudioPlayer();
   // In onCoinCollected:
   _player.play(AssetSource('sounds/coin.mp3'));
   ```

---

## 📝 Notes

- The game uses `CustomPainter` for all rendering — no sprites/image assets needed
- All cars are drawn programmatically with geometric shapes
- The game loop runs at ~60 FPS using `Timer.periodic(16ms)`
- Road scroll uses modulo math for seamless infinite scrolling
- Collision detection uses axis-aligned bounding box (AABB)
