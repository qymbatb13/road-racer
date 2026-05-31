import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../services/game_data.dart';
import 'main_menu_screen.dart';
import 'race_screen.dart';

class GameOverScreen extends StatefulWidget {
  final int score;
  final int coins;
  final int distance;

  const GameOverScreen({
    super.key,
    required this.score,
    required this.coins,
    required this.distance,
  });

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _slideIn;
  late Animation<double> _fadeIn;

  bool isNewRecord = false;

  @override
  void initState() {
    super.initState();
    final gd = GameData.instance;
    isNewRecord = widget.score >= gd.highScore && widget.score > 0;

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _slideIn = Tween<double>(begin: 60, end: 0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    _fadeIn = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.2, 1.0)),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gd = GameData.instance;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      body: Stack(
        children: [
          // Background crash effect
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.9,
                  colors: [Color(0xFF2A0A0A), Color(0xFF0A0A1A)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, child) => Transform.translate(
                offset: Offset(0, _slideIn.value),
                child: Opacity(opacity: _fadeIn.value, child: child),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 30),
                  // Crash icon
                  const Text('💥', style: TextStyle(fontSize: 72)),
                  const SizedBox(height: 12),
                  const Text(
                    'GAME OVER',
                    style: TextStyle(
                      color: Color(0xFFFF3C3C),
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 6,
                    ),
                  ),
                  if (isNewRecord) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFFFFD700), width: 1.5),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('🏆', style: TextStyle(fontSize: 16)),
                          SizedBox(width: 8),
                          Text(
                            'НОВЫЙ РЕКОРД!',
                            style: TextStyle(
                              color: Color(0xFFFFD700),
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 36),
                  // Stats
                  _buildStats(gd),
                  const SizedBox(height: 40),
                  // Buttons
                  _buildButton(
                    '🔄  ЕЩЁE РАЗ',
                    const Color(0xFFFF3C3C),
                    () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const RaceScreen()),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildButton(
                    '🏠  В МЕНЮ',
                    const Color(0xFF3C7EFF),
                    () => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const MainMenuScreen()),
                      (_) => false,
                    ),
                  ),
                  const Spacer(),
                  // Total coins
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E33),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🪙', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 8),
                        Text(
                          'Всего монет: ${gd.coins}',
                          style: const TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(GameData gd) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF111122),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF222244)),
      ),
      child: Column(
        children: [
          _StatRow(
              icon: '⭐',
              label: 'ОЧКОВ',
              value: '${widget.score}',
              color: Colors.white),
          const Divider(color: Color(0xFF222244), height: 20),
          _StatRow(
              icon: '🪙',
              label: 'МОНЕТ',
              value: '+${widget.coins}',
              color: kCoinColor),
          const Divider(color: Color(0xFF222244), height: 20),
          _StatRow(
            icon: '📏',
            label: 'РАССТОЯНИЕ',
            value: '${(widget.distance / 100).toStringAsFixed(1)} km',
            color: const Color(0xFF88CCFF),
          ),
          const Divider(color: Color(0xFF222244), height: 20),
          _StatRow(
            icon: '🏆',
            label: 'РЕКОРД',
            value: '${gd.highScore}',
            color: const Color(0xFFFFD700),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(String label, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.8), width: 2),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 17,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color color;

  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(
              color: Color(0xFF888899), fontSize: 13, letterSpacing: 2),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
              color: color, fontSize: 20, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}
