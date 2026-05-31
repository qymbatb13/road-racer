import 'package:flutter/material.dart';
import '../services/game_data.dart';

class GarageScreen extends StatefulWidget {
  const GarageScreen({super.key});

  @override
  State<GarageScreen> createState() => _GarageScreenState();
}

class _GarageScreenState extends State<GarageScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgCtrl;
  int _selectedIndex = 0;
  final PageController _pageCtrl = PageController(viewportFraction: 0.75);

  final List<Color> _colorPalette = [
    const Color(0xFFFF3C3C),
    const Color(0xFF3C7EFF),
    const Color(0xFF00FFB3),
    const Color(0xFFFFD700),
    const Color(0xFFFF6B00),
    const Color(0xFFFF3CEA),
    const Color(0xFFFFFFFF),
    const Color(0xFF888899),
  ];

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    final gd = GameData.instance;
    _selectedIndex = gd.cars.indexWhere((c) => c.id == gd.selectedCarId);
    if (_selectedIndex < 0) _selectedIndex = 0;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pageCtrl.jumpToPage(_selectedIndex);
    });
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gd = GameData.instance;
    final car = gd.cars[_selectedIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      body: Stack(
        children: [
          // Animated BG
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) => Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(
                        const Color(0xFF0A0A1A),
                        car.primaryColor.withValues(alpha: 0.15),
                        _bgCtrl.value)!,
                    const Color(0xFF0A0A1A),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.arrow_back_ios_rounded,
                              color: Colors.white, size: 20),
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        'ГАРАЖ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 6,
                        ),
                      ),
                      const Spacer(),
                      // Coins
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E33),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFFFFD700)
                                  .withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          children: [
                            const Text('🪙', style: TextStyle(fontSize: 16)),
                            const SizedBox(width: 4),
                            Text(
                              '${gd.coins}',
                              style: const TextStyle(
                                color: Color(0xFFFFD700),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // Car carousel
                SizedBox(
                  height: 240,
                  child: PageView.builder(
                    controller: _pageCtrl,
                    itemCount: gd.cars.length,
                    onPageChanged: (i) => setState(() => _selectedIndex = i),
                    itemBuilder: (_, i) {
                      final c = gd.cars[i];
                      final isSelected = i == _selectedIndex;
                      return AnimatedScale(
                        scale: isSelected ? 1.0 : 0.85,
                        duration: const Duration(milliseconds: 300),
                        child: _CarCard(car: c, colorPalette: _colorPalette),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                // Car name & stats
                Text(
                  car.name.toUpperCase(),
                  style: TextStyle(
                    color: car.primaryColor,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 12),
                // Stat bars
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    children: [
                      _StatBar(
                          label: 'СКОРОСТЬ',
                          value: car.speed / 10,
                          color: const Color(0xFFFF3C3C)),
                      const SizedBox(height: 8),
                      _StatBar(
                          label: 'УПРАВЛЕНИЕ',
                          value: car.handling / 10,
                          color: const Color(0xFF3C7EFF)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Color picker
                if (car.isUnlocked) ...[
                  const Text(
                    'ЦВЕТ',
                    style: TextStyle(
                        color: Color(0xFF888899),
                        fontSize: 11,
                        letterSpacing: 3),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 44,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      itemCount: _colorPalette.length,
                      itemBuilder: (_, i) => GestureDetector(
                        onTap: () {
                          setState(() {
                            car.selectedColorIndex = i;
                          });
                          GameData.instance.save();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 36,
                          height: 36,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: _colorPalette[i],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: car.selectedColorIndex == i
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 3,
                            ),
                            boxShadow: car.selectedColorIndex == i
                                ? [
                                    BoxShadow(
                                        color: _colorPalette[i],
                                        blurRadius: 8,
                                        spreadRadius: 1)
                                  ]
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                // Action button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: _buildActionButton(gd, car),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(GameData gd, car) {
    if (car.isUnlocked) {
      final isSelected = gd.selectedCarId == car.id;
      return GestureDetector(
        onTap: () {
          if (!isSelected) {
            setState(() {
              gd.selectedCarId = car.id;
              gd.save();
            });
          }
        },
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF00FF88).withValues(alpha: 0.15)
                : const Color(0xFF3C7EFF).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF00FF88)
                  : const Color(0xFF3C7EFF),
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              isSelected ? '✅  ВЫБРАНО' : '🚗  ВЫБРАТЬ',
              style: TextStyle(
                color: isSelected
                    ? const Color(0xFF00FF88)
                    : const Color(0xFF3C7EFF),
                fontSize: 17,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
      );
    } else {
      final canAfford = gd.coins >= car.price;
      return GestureDetector(
        onTap: () {
          if (canAfford) {
            setState(() {
              gd.buyCar(car.id);
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${car.name} куплена! 🎉'),
                backgroundColor: const Color(0xFF00FF88),
                duration: const Duration(seconds: 2),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Недостаточно монет 🪙'),
                backgroundColor: Color(0xFFFF3C3C),
                duration: Duration(seconds: 2),
              ),
            );
          }
        },
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: canAfford
                ? const Color(0xFFFFD700).withValues(alpha: 0.15)
                : const Color(0xFF333344),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color:
                  canAfford ? const Color(0xFFFFD700) : const Color(0xFF444455),
              width: 2,
            ),
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🪙', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(
                  'КУПИТЬ  ${car.price}',
                  style: TextStyle(
                    color: canAfford
                        ? const Color(0xFFFFD700)
                        : const Color(0xFF555566),
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }
}

class _CarCard extends StatelessWidget {
  final CarModel car;
  final List<Color> colorPalette;

  const _CarCard({required this.car, required this.colorPalette});

  @override
  Widget build(BuildContext context) {
    final carColor =
        colorPalette[car.selectedColorIndex.clamp(0, colorPalette.length - 1)];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF111122),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
            color: car.primaryColor.withValues(alpha: 0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: car.primaryColor.withValues(alpha: 0.15),
              blurRadius: 20,
              spreadRadius: 2),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              // Glow circle
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: carColor.withValues(alpha: 0.1),
                ),
              ),
              Text(car.emoji, style: const TextStyle(fontSize: 64)),
              // Lock badge
              if (!car.isUnlocked)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: const Color(0xFF333344),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF555566)),
                    ),
                    child: const Center(
                      child: Text('🔒', style: TextStyle(fontSize: 14)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            car.name,
            style: TextStyle(
              color: carColor,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _StatBar(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
                color: Color(0xFF888899), fontSize: 11, letterSpacing: 1),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(height: 8, color: const Color(0xFF222233)),
                FractionallySizedBox(
                  widthFactor: value,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color.withValues(alpha: 0.7), color],
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(value * 10).toInt()}/10',
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
