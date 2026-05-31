import 'package:flutter/material.dart';
import 'dart:async';
import '../game/game_engine.dart';
import '../game/game_painter.dart';
import '../models/game_models.dart';
import '../services/game_data.dart';
import 'game_over_screen.dart';

class RaceScreen extends StatefulWidget {
  const RaceScreen({super.key});

  @override
  State<RaceScreen> createState() => _RaceScreenState();
}

class _RaceScreenState extends State<RaceScreen>
    with SingleTickerProviderStateMixin {
  late GameEngine _engine;
  Timer? _gameLoop;
  DateTime _lastUpdate = DateTime.now();
  bool _coinFlash = false;
  bool _nitroFlash = false;
  double _swipeStartX = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initEngine();
    });
  }

  void _initEngine() {
    final size = MediaQuery.of(context).size;
    _engine = GameEngine(screenSize: size);
    _engine.onStateChanged = () => setState(() {});
    _engine.onCoinCollected = () {
      setState(() => _coinFlash = true);
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) setState(() => _coinFlash = false);
      });
    };
    _engine.onNitroCollected = () {
      setState(() => _nitroFlash = true);
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) setState(() => _nitroFlash = false);
      });
    };
    _engine.onCollision = () {
      _gameLoop?.cancel();
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) _showGameOver();
      });
    };

    _lastUpdate = DateTime.now();
    _gameLoop =
        Timer.periodic(const Duration(milliseconds: 16), (_) => _tick());
  }

  void _tick() {
    final now = DateTime.now();
    final dt = now.difference(_lastUpdate).inMicroseconds / 1000000.0;
    _lastUpdate = now;
    _engine.update(dt.clamp(0.0, 0.05));
  }

  void _showGameOver() {
    _gameLoop?.cancel();
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => GameOverScreen(
          score: _engine.state.score,
          coins: _engine.state.coins,
          distance: _engine.state.distance,
        ),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  void dispose() {
    _gameLoop?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isEngineReady()) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0A1A),
        body:
            Center(child: CircularProgressIndicator(color: Color(0xFFFF3C3C))),
      );
    }

    final state = _engine.state;
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onHorizontalDragStart: (d) => _swipeStartX = d.globalPosition.dx,
        onHorizontalDragEnd: (d) {
          final dx = d.globalPosition.dx - _swipeStartX;
          if (dx.abs() > 30) {
            if (dx < 0)
              _engine.swipeLeft();
            else
              _engine.swipeRight();
          }
        },
        child: Stack(
          children: [
            // Game canvas
            CustomPaint(
              size: MediaQuery.of(context).size,
              painter: GamePainter(_engine, GameData.instance),
            ),
            // Coin flash overlay
            if (_coinFlash)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(color: kCoinColor.withValues(alpha: 0.08)),
                ),
              ),
            // Nitro flash overlay
            if (_nitroFlash)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(color: kNitroColor.withValues(alpha: 0.1)),
                ),
              ),
            // HUD
            SafeArea(child: _buildHUD(state)),
            // Pause overlay
            if (state.isPaused) _buildPauseOverlay(),
            // Bottom controls
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SafeArea(child: _buildControls()),
            ),
          ],
        ),
      ),
    );
  }

  bool _isEngineReady() {
    try {
      _engine.state;
      return true;
    } catch (_) {
      return false;
    }
  }

  Widget _buildHUD(GameState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Score
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('СЧЁТ',
                      style: TextStyle(
                          color: Color(0xFF888899),
                          fontSize: 11,
                          letterSpacing: 2)),
                  Text(
                    '${state.score}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // Pause button
              GestureDetector(
                onTap: () => setState(() => _engine.togglePause()),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: Center(
                    child: Icon(
                      state.isPaused
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Speed + coins row
          Row(
            children: [
              // Speed
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.speed_rounded,
                      color: state.nitroActive
                          ? kNitroColor
                          : const Color(0xFFFF9900),
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${state.speedKmh.toInt()} км/ч',
                      style: TextStyle(
                        color: state.nitroActive ? kNitroColor : Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Coins
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Text('🪙', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 4),
                    Text(
                      '${state.coins}',
                      style: TextStyle(
                        color: _coinFlash ? kCoinColor : Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // Distance
              Text(
                '${(state.distance / 100).toStringAsFixed(1)} km',
                style: const TextStyle(color: Color(0xFF888899), fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Nitro bar
          _buildNitroBar(state),
        ],
      ),
    );
  }

  Widget _buildNitroBar(GameState state) {
    return Row(
      children: [
        GestureDetector(
          onTap: _engine.activateNitro,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: state.nitroActive
                  ? kNitroColor.withValues(alpha: 0.2)
                  : Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color:
                    state.nitroActive ? kNitroColor : const Color(0xFF444466),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '⚡',
                  style: TextStyle(
                    fontSize: 14,
                    color: state.nitroActive ? kNitroColor : Colors.white,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'НИТРО',
                  style: TextStyle(
                    color: state.nitroActive
                        ? kNitroColor
                        : const Color(0xFF888899),
                    fontSize: 10,
                    letterSpacing: 1,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(height: 8, color: const Color(0xFF222233)),
                FractionallySizedBox(
                  widthFactor: state.nitroActive
                      ? (state.nitroDuration / (state.nitroMeter * 4.0 + 0.01))
                          .clamp(0.0, 1.0)
                      : state.nitroMeter,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: state.nitroActive
                            ? [kNitroColor, Colors.white]
                            : [const Color(0xFF00BB88), kNitroColor],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24, left: 16, right: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _ControlButton(
            icon: Icons.arrow_back_ios_rounded,
            onTap: _engine.swipeLeft,
          ),
          // Nitro center button
          GestureDetector(
            onTap: _engine.activateNitro,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _engine.state.nitroMeter >= 0.3
                    ? kNitroColor.withValues(alpha: 0.2)
                    : Colors.black.withValues(alpha: 0.3),
                border: Border.all(
                  color: _engine.state.nitroMeter >= 0.3
                      ? kNitroColor
                      : const Color(0xFF333355),
                  width: 2,
                ),
              ),
              child: const Center(
                child: Text('⚡', style: TextStyle(fontSize: 24)),
              ),
            ),
          ),
          _ControlButton(
            icon: Icons.arrow_forward_ios_rounded,
            onTap: _engine.swipeRight,
          ),
        ],
      ),
    );
  }

  Widget _buildPauseOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.75),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'ПАУЗА',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 8,
                ),
              ),
              const SizedBox(height: 40),
              _PauseButton(
                label: 'ПРОДОЛЖИТЬ',
                color: const Color(0xFF00FF88),
                onTap: () => setState(() => _engine.togglePause()),
              ),
              const SizedBox(height: 16),
              _PauseButton(
                label: 'ВЫЙТИ',
                color: const Color(0xFFFF3C3C),
                onTap: () {
                  _gameLoop?.cancel();
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ControlButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}

class _PauseButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _PauseButton(
      {required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 220,
        height: 52,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.8), width: 2),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 3,
            ),
          ),
        ),
      ),
    );
  }
}
