import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../game/game_state.dart';
import 'level_select.dart';
import 'customization_screen.dart';
import 'shop_screen.dart';

class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      body: Consumer<GameState>(
        builder: (context, state, child) {
          if (!state.initialized) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFD9381E)));
          }
          return SafeArea(
            child: Stack(
              children: [
                // Main Content Column
                Column(
                  children: [
                    const SizedBox(height: 24),
                    // Title Box (matching Figma "ХВОСТАТА ПОГОНЯ")
                    Center(
                      child: Container(
                        width: 280,
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7E9CE),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF2B2B2B), width: 3),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFF2B2B2B),
                              offset: Offset(4, 5),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              'ХВОСТАТА',
                              style: GoogleFonts.pressStart2p(
                                fontSize: 20,
                                color: const Color(0xFF2B2B2B),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'ПОГОНЯ',
                              style: GoogleFonts.pressStart2p(
                                fontSize: 24,
                                color: const Color(0xFFD9381E),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Center Park Fence & Characters Illustration Area
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF50),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF2B2B2B), width: 3),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFF2B2B2B),
                              offset: Offset(4, 5),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: CustomPaint(
                          painter: MenuIllustrationPainter(),
                          child: Container(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Instructions / Tagline
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        'знайди і купуй останні інновації... найбільша у світі!',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.vt323(
                          fontSize: 18,
                          color: const Color(0xFF424242),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Buttons Column
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 36),
                      child: Column(
                        children: [
                          _buildRetroButton(
                            label: 'ГРАТИ',
                            icon: Icons.play_arrow_rounded,
                            bgColor: const Color(0xFFD9381E),
                            textColor: Colors.white,
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const LevelSelectScreen()));
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildRetroButton(
                            label: 'КАСТОМІЗУВАТИ',
                            icon: Icons.star_rounded,
                            bgColor: const Color(0xFFF7E9CE),
                            textColor: const Color(0xFF2B2B2B),
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const CustomizationScreen()));
                            },
                          ),
                          const SizedBox(height: 12),
                          _buildRetroButton(
                            label: 'МАГАЗИН',
                            icon: Icons.diamond_rounded,
                            bgColor: const Color(0xFFE5A93C),
                            textColor: const Color(0xFF2B2B2B),
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const ShopScreen()));
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
                // Bottom Right Coins Pill
                Positioned(
                  bottom: 16,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7E9CE),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF2B2B2B), width: 2),
                      boxShadow: const [
                        BoxShadow(color: Color(0xFF2B2B2B), offset: Offset(2, 2)),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.monetization_on_rounded, color: Color(0xFFE5A93C), size: 20),
                        const SizedBox(width: 6),
                        Text(
                          '${state.progress.coins}',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 12,
                            color: const Color(0xFF2B2B2B),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRetroButton({
    required String label,
    required IconData icon,
    required Color bgColor,
    required Color textColor,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2B2B2B), width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFF2B2B2B),
            offset: Offset(3, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: textColor, size: 24),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.pressStart2p(
                  fontSize: 13,
                  color: textColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MenuIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Grass background tiles
    final grassDark = Paint()..color = const Color(0xFF388E3C);
    final grassLight = Paint()..color = const Color(0xFF4CAF50);
    final tileSize = w / 8;
    for (int x = 0; x < 8; x++) {
      for (int y = 0; y < (h / tileSize).ceil(); y++) {
        final isEven = (x + y) % 2 == 0;
        canvas.drawRect(
          Rect.fromLTWH(x * tileSize, y * tileSize, tileSize, tileSize),
          isEven ? grassLight : grassDark,
        );
      }
    }

    // Wooden fence across middle
    final fenceWood = Paint()..color = const Color(0xFF8D6E63);
    final fenceOutline = Paint()
      ..color = const Color(0xFF2B2B2B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final fenceY = h * 0.45;
    canvas.drawRect(Rect.fromLTWH(0, fenceY, w, 14), fenceWood);
    canvas.drawRect(Rect.fromLTWH(0, fenceY, w, 14), fenceOutline);

    for (double x = 12; x < w; x += 36) {
      canvas.drawRect(Rect.fromLTWH(x, fenceY - 20, 14, 44), fenceWood);
      canvas.drawRect(Rect.fromLTWH(x, fenceY - 20, 14, 44), fenceOutline);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
