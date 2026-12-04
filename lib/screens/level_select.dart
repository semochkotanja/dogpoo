import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../game/game_state.dart';
import '../services/ai_level_service.dart';
import 'game_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  final AiLevelService _aiService = AiLevelService();
  bool _isGenerating = false;
  int? _generatingLevelId;

  Future<void> _launchAiLevel(int levelId) async {
    setState(() {
      _isGenerating = true;
      _generatingLevelId = levelId;
    });

    final gameState = Provider.of<GameState>(context, listen: false);
    final levelConfig = await _aiService.generateLevel(
      levelId: levelId,
      progress: gameState.progress,
    );

    if (mounted) {
      setState(() {
        _isGenerating = false;
        _generatingLevelId = null;
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GameScreen(levelConfig: levelConfig),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = Provider.of<GameState>(context);
    final progress = gameState.progress;

    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      appBar: AppBar(
        title: Text(
          'ВИБІР РІВНЯ',
          style: GoogleFonts.pressStart2p(
            fontSize: 16,
            color: const Color(0xFF2B2B2B),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFF7E9CE),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2B2B2B)),
        shape: const Border(
          bottom: BorderSide(color: Color(0xFF2B2B2B), width: 3),
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.0,
                ),
                itemCount: 15, // Unlimited dynamic level progression
                itemBuilder: (context, index) {
                  final levelId = index + 1;
                  final isLocked = levelId > progress.highestLevelUnlocked;
                  final formattedId = levelId.toString().padLeft(2, '0');

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: (isLocked || _isGenerating)
                          ? null
                          : () => _launchAiLevel(levelId),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isLocked ? const Color(0xFFD7CCC8) : const Color(0xFFE5A93C),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF2B2B2B), width: 3),
                          boxShadow: [
                            if (!isLocked)
                              const BoxShadow(
                                color: Color(0xFF2B2B2B),
                                offset: Offset(3, 4),
                                blurRadius: 0,
                              ),
                          ],
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (isLocked)
                                const Icon(Icons.lock_rounded, color: Color(0xFF757575), size: 28)
                              else ...[
                                Text(
                                  formattedId,
                                  style: GoogleFonts.pressStart2p(
                                    fontSize: 18,
                                    color: const Color(0xFF2B2B2B),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '🤖 AI',
                                  style: GoogleFonts.vt323(
                                    fontSize: 16,
                                    color: const Color(0xFF5D4037),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            if (_isGenerating)
              Container(
                color: Colors.black54,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.all(28),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7E9CE),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF2B2B2B), width: 3),
                      boxShadow: const [
                        BoxShadow(color: Color(0xFF2B2B2B), offset: Offset(4, 5)),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(color: Color(0xFFD9381E)),
                        const SizedBox(height: 16),
                        Text(
                          '🤖 Створення персоналізованого рівня $_generatingLevelId...',
                          style: GoogleFonts.vt323(
                            fontSize: 20,
                            color: const Color(0xFF2B2B2B),
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
