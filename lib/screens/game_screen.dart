import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../game/dog_chase_game.dart';
import '../game/game_state.dart';
import '../game/level_config.dart';
import '../services/ai_level_service.dart';
import '../widgets/game_ui_controls.dart';

class GameScreen extends StatefulWidget {
  final LevelConfig levelConfig;

  const GameScreen({super.key, required this.levelConfig});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final DogChaseGame _game;
  final AiLevelService _aiService = AiLevelService();
  bool _isGeneratingNextLevel = false;

  @override
  void initState() {
    super.initState();
    final gameState = Provider.of<GameState>(context, listen: false);
    gameState.resetLevel(widget.levelConfig, notify: false);
    _game = DogChaseGame(
      levelConfig: widget.levelConfig,
      gameState: gameState,
    );
  }

  Future<void> _launchNextLevel(GameState gameState) async {
    setState(() {
      _isGeneratingNextLevel = true;
    });

    final nextLevelId = widget.levelConfig.id + 1;
    final nextLevelConfig = await _aiService.generateLevel(
      levelId: nextLevelId,
      progress: gameState.progress,
    );

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => GameScreen(levelConfig: nextLevelConfig),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7E9CE),
      body: SafeArea(
        bottom: false,
        child: SizedBox.expand(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // ── Game canvas (full screen) ──────────────────────────────────
              Positioned.fill(
                child: GameWidget<DogChaseGame>(
                  key: ValueKey('level_${widget.levelConfig.id}'),
                  game: _game,
                ),
              ),

              // ── Top HUD ───────────────────────────────────────────────────
              const Positioned(
                top: 12,
                left: 16,
                right: 16,
                child: GameHud(),
              ),

              // ── Arrow Controls at the bottom ──────────────────────────────
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: ArrowControls(
                  onDirection: (direction) => _game.movePlayer(direction),
                  onCatch: () => _game.catchDog(),
                ),
              ),

              // ── Feedback Banner ───────────────────────────────────────────
              Positioned(
                top: 80,
                left: 20,
                right: 20,
                child: ValueListenableBuilder<String?>(
                  valueListenable: _game.feedbackNotifier,
                  builder: (context, message, child) {
                    if (message == null || message.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2B2B2B),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: const Color(0xFFE5A93C), width: 2),
                          boxShadow: const [
                            BoxShadow(
                                color: Colors.black26, blurRadius: 6),
                          ],
                        ),
                        child: Text(
                          message,
                          style: GoogleFonts.vt323(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  },
                ),
              ),

              // ── Win Modal ─────────────────────────────────────────────────
              Consumer<GameState>(
                builder: (context, state, child) {
                  if (state.levelCompleted) {
                    return Positioned.fill(
                      child: _buildWinDialog(context, state),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),

              if (_isGeneratingNextLevel)
                Positioned.fill(
                  child: Container(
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
                              '🤖 Створення адаптивного рівня ${widget.levelConfig.id + 1}...',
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
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWinDialog(BuildContext context, GameState state) {
    return Container(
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
              BoxShadow(
                  color: Color(0xFF2B2B2B), offset: Offset(4, 5)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'РІВЕНЬ ПРОЙДЕНО!',
                style: GoogleFonts.pressStart2p(
                  fontSize: 16,
                  color: const Color(0xFFD9381E),
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Ти успішно спіймав собаку та прибрав усе сміття! +100 монет',
                textAlign: TextAlign.center,
                style: GoogleFonts.vt323(
                    fontSize: 20, color: const Color(0xFF2B2B2B)),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE5A93C),
                      foregroundColor: const Color(0xFF2B2B2B),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                    child:
                        Text('Меню', style: GoogleFonts.pressStart2p(fontSize: 10)),
                  ),
                  ElevatedButton(
                    onPressed: _isGeneratingNextLevel ? null : () => _launchNextLevel(state),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD9381E),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                    child: Text('Наступний',
                        style: GoogleFonts.pressStart2p(fontSize: 10)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
