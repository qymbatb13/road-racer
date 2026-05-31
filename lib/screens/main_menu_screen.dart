import 'package:flutter/material.dart';
import '../services/game_data.dart';
import 'race_screen.dart';
import 'garage_screen.dart';
import 'settings_screen.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgCtrl;
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..repeat(reverse: true);
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gd = GameData.instance;
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      body: Stack(
        children: [
          // Animated gradient bg
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) => Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(const Color(0xFF0A0A1A), const Color(0xFF1A0A2E),
                        _bgCtrl.value)!,
                    Color.lerp(const Color(0xFF0A0A1A), const Color(0xFF0A1A2E),
                        1 - _bgCtrl.value)!,
                  ],
                ),
              ),
            ),
          ),
          // Road lines decoration
          Positioned.fill(
            child: CustomPaint(painter: _MenuBgPainter()),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 24),
                // Coins display
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E33),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color:
                                const Color(0xFFFFD700).withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🪙', style: TextStyle(fontSize: 18)),
                          const SizedBox(width: 6),
                          Text(
                            '${gd.coins}',
                            style: const TextStyle(
                              color: Color(0xFFFFD700),
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                // Logo
                ShaderMask(
                  shaderCallback: (b) => const LinearGradient(
                    colors: [Color(0xFFFF3C3C), Color(0xFFFF9900)],
                  ).createShader(b),
                  child: const Text(
                    'ROAD\nRACER',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 0.9,
                      letterSpacing: 6,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                // High score
                if (gd.highScore > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD700).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🏆', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 6),
                        Text(
                          'РЕКОРД: ${gd.highScore}',
                          style: const TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 13,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),
                // Car preview
                AnimatedBuilder(
                  animation: _pulseCtrl,
                  builder: (_, __) => Transform.scale(
                    scale: 1.0 + _pulseCtrl.value * 0.04,
                    child: Text(
                      gd.selectedCar.emoji,
                      style: const TextStyle(fontSize: 64),
                    ),
                  ),
                ),
                Text(
                  gd.selectedCar.name.toUpperCase(),
                  style: TextStyle(
                    color: gd.selectedCar.primaryColor,
                    fontSize: 13,
                    letterSpacing: 3,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 36),
                // Buttons
                _MenuButton(
                  label: 'ИГРАТЬ',
                  icon: '🚀',
                  color: const Color(0xFFFF3C3C),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RaceScreen()),
                  ).then((_) => setState(() {})),
                ),
                const SizedBox(height: 14),
                _MenuButton(
                  label: 'ГАРАЖ',
                  icon: '🔧',
                  color: const Color(0xFF3C7EFF),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GarageScreen()),
                  ).then((_) => setState(() {})),
                ),
                const SizedBox(height: 14),
                _MenuButton(
                  label: 'НАСТРОЙКИ',
                  icon: '⚙️',
                  color: const Color(0xFF888899),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
                const Spacer(),
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text(
                    'v1.0.0  •  ROAD RACER',
                    style: TextStyle(color: Color(0xFF444455), fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatefulWidget {
  final String label;
  final String icon;
  final Color color;
  final VoidCallback onTap;

  const _MenuButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<_MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<_MenuButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween<double>(begin: 1.0, end: 0.95).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: GestureDetector(
        onTapDown: (_) => _ctrl.forward(),
        onTapUp: (_) {
          _ctrl.reverse();
          widget.onTap();
        },
        onTapCancel: () => _ctrl.reverse(),
        child: AnimatedBuilder(
          animation: _scale,
          builder: (_, child) =>
              Transform.scale(scale: _scale.value, child: child),
          child: Container(
            width: double.infinity,
            height: 58,
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: widget.color.withValues(alpha: 0.7), width: 2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(widget.icon, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 12),
                Text(
                  widget.label,
                  style: TextStyle(
                    color: widget.color,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuBgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final paint = Paint()
      ..color = const Color(0xFF222233)
      ..strokeWidth = 2;
    // Perspective road lines
    for (int i = -2; i <= 2; i++) {
      if (i == 0) continue;
      final topX = cx + i * 30.0;
      final botX = cx + i * 200.0;
      canvas.drawLine(Offset(topX, 0), Offset(botX, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
