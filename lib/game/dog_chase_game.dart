import 'dart:math';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'level_config.dart';
import 'game_entities.dart';
import 'game_state.dart';

class DogChaseGame extends FlameGame
    with HasCollisionDetection, KeyboardEvents, TapCallbacks {
  final LevelConfig levelConfig;
  final GameState gameState;

  // Nullable until spawned
  Player? _player;
  Dog? _dog;
  Player get player => _player!;
  Dog get dog => _dog!;

  final List<Obstacle> obstacles = [];
  final List<Poop> poops = [];

  // Initialized in constructor so it is ready before onGameResize fires
  final List<List<ObstacleType?>> obstacleGrid;

  double cellSize = 0;
  int totalPoopSpawned = 0;

  final ValueNotifier<String?> feedbackNotifier = ValueNotifier<String?>(null);

  DogChaseGame({required this.levelConfig, required this.gameState})
      : obstacleGrid = List.generate(
          levelConfig.gridSize,
          (_) => List.filled(levelConfig.gridSize, null),
        );

  // ── Flame lifecycle ─────────────────────────────────────────────────────────

  @override
  Color backgroundColor() => const Color(0xFFF7E9CE);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _updateLayout(canvasSize);

    // Background grid
    await world.add(GridBackground());

    // Obstacles
    _spawnObstacles();

    // Player at playerStartPos
    final px = levelConfig.playerStartPos.x;
    final py = levelConfig.playerStartPos.y;
    final p = Player()
      ..gridX = px
      ..gridY = py
      ..size = Vector2.all(cellSize * 0.85)
      ..position = gridToWorld(px, py);
    _player = p;
    await world.add(p);

    // Dog at dogStartPos
    final dx = levelConfig.dogStartPos.x;
    final dy = levelConfig.dogStartPos.y;
    final d = Dog(speed: levelConfig.dogSpeed, gridX: dx, gridY: dy)
      ..size = Vector2.all(cellSize * 0.85)
      ..position = gridToWorld(dx, dy);
    _dog = d;
    await world.add(d);

    _updateLayout(canvasSize);
  }

  @override
  void onMount() {
    super.onMount();
    _updateLayout(canvasSize);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (size.x <= 0 || size.y <= 0) return;
    _updateLayout(size);
  }

  void _updateLayout(Vector2 size) {
    if (size.x <= 0 || size.y <= 0) return;

    final availableW = size.x * 0.92;
    final availableH = max(100.0, size.y - 260.0);
    cellSize = min(availableW, availableH) / levelConfig.gridSize;

    if (cellSize <= 0) return;

    // Center the camera on the grid
    final gridCenter = Vector2(
      (levelConfig.gridSize * cellSize) / 2,
      (levelConfig.gridSize * cellSize) / 2,
    );
    camera.viewfinder.anchor = Anchor.center;
    camera.viewfinder.position = gridCenter;

    _repositionAll();
  }

  // ── Internals ───────────────────────────────────────────────────────────────

  void _spawnObstacles() {
    if (levelConfig.presetObstacleGrid != null) {
      final preset = levelConfig.presetObstacleGrid!;
      for (int x = 0; x < levelConfig.gridSize; x++) {
        for (int y = 0; y < levelConfig.gridSize; y++) {
          final type = preset[x][y];
          if (type != null) {
            obstacleGrid[x][y] = type;
            final obs = Obstacle(
              gridX: x,
              gridY: y,
              position: Vector2(x * cellSize, y * cellSize),
              size: Vector2.all(cellSize),
              type: type,
            );
            world.add(obs);
            obstacles.add(obs);
          }
        }
      }
      return;
    }

    final rng = Random();
    final taken = <Point<int>>{
      levelConfig.playerStartPos,
      levelConfig.dogStartPos,
    };
    int placed = 0;
    const types = ObstacleType.values;
    final maxObstacles = min(
      levelConfig.obstacleCount,
      levelConfig.gridSize * levelConfig.gridSize - 2,
    );

    while (placed < maxObstacles) {
      final x = rng.nextInt(levelConfig.gridSize);
      final y = rng.nextInt(levelConfig.gridSize);
      if (taken.add(Point(x, y))) {
        final type = types[rng.nextInt(types.length)];
        obstacleGrid[x][y] = type;
        final obs = Obstacle(
          gridX: x,
          gridY: y,
          position: Vector2(x * cellSize, y * cellSize),
          size: Vector2.all(cellSize),
          type: type,
        );
        world.add(obs);
        obstacles.add(obs);
        placed++;
      }
    }
  }

  void _repositionAll() {
    if (cellSize <= 0) return;

    if (_player != null) {
      _player!
        ..size = Vector2.all(cellSize * 0.85)
        ..position = gridToWorld(_player!.gridX, _player!.gridY);
    }
    if (_dog != null) {
      _dog!
        ..size = Vector2.all(cellSize * 0.85)
        ..position = gridToWorld(_dog!.gridX, _dog!.gridY);
    }

    for (final obs in obstacles) {
      obs
        ..size = Vector2.all(cellSize)
        ..position = Vector2(obs.gridX * cellSize, obs.gridY * cellSize);
    }
    for (final p in poops) {
      p
        ..size = Vector2.all(cellSize * 0.6)
        ..position = gridToWorld(p.gridX, p.gridY);
    }
  }

  // ── Coordinates ─────────────────────────────────────────────────────────────

  /// Center of the given grid cell in world space.
  Vector2 gridToWorld(int gx, int gy) =>
      Vector2(gx * cellSize + cellSize / 2, gy * cellSize + cellSize / 2);

  bool isCellBlocked(int gx, int gy, {required bool isDog}) {
    final type = obstacleGrid[gx][gy];
    if (type == null) return false;
    return isDog ? !type.canDogPass : !type.canPlayerPass;
  }

  bool isCellOccupiedByObstacle(int gx, int gy) =>
      obstacleGrid[gx][gy] != null;

  // ── Game loop ────────────────────────────────────────────────────────────────

  @override
  void update(double dt) {
    if (gameState.levelCompleted) return;
    super.update(dt);
  }

  // ── Input ────────────────────────────────────────────────────────────────────

  @override
  void onTapDown(TapDownEvent event) {
    if (gameState.levelCompleted || _player == null || cellSize <= 0) return;
    final tap = event.localPosition;
    final gridW = cellSize * levelConfig.gridSize;
    final gridH = cellSize * levelConfig.gridSize;
    if (tap.x < 0 || tap.x >= gridW || tap.y < 0 || tap.y >= gridH) return;
    final tGx = (tap.x / cellSize).floor();
    final tGy = (tap.y / cellSize).floor();
    final dx = tGx - _player!.gridX;
    final dy = tGy - _player!.gridY;
    if (dx == 1 && dy == 0) {
      movePlayer(Direction.right);
    } else if (dx == -1 && dy == 0) {
      movePlayer(Direction.left);
    } else if (dx == 0 && dy == 1) {
      movePlayer(Direction.down);
    } else if (dx == 0 && dy == -1) {
      movePlayer(Direction.up);
    }
  }

  @override
  KeyEventResult onKeyEvent(
      KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (gameState.levelCompleted || event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final map = {
      LogicalKeyboardKey.arrowUp: Direction.up,
      LogicalKeyboardKey.arrowDown: Direction.down,
      LogicalKeyboardKey.arrowLeft: Direction.left,
      LogicalKeyboardKey.arrowRight: Direction.right,
    };
    final dir = map[event.logicalKey];
    if (dir == null) return KeyEventResult.ignored;
    movePlayer(dir);
    return KeyEventResult.handled;
  }

  // ── Public API ───────────────────────────────────────────────────────────────

  void movePlayer(Direction dir) {
    if (_player == null || gameState.levelCompleted) return;
    final moved = _player!.moveInDirection(dir);
    if (moved) {
      gameState.incrementPlayerMoves();
    }
  }

  bool catchDog() {
    if (gameState.levelCompleted || _player == null || _dog == null) {
      return false;
    }
    final dx = (_player!.gridX - _dog!.gridX).abs();
    final dy = (_player!.gridY - _dog!.gridY).abs();
    if (dx + dy > 1) {
      showFeedback('Підійди ближче до собаки!');
      return false;
    }
    if (gameState.collectedPoop < levelConfig.poopToCollect) {
      final rem = levelConfig.poopToCollect - gameState.collectedPoop;
      showFeedback('Спочатку збери всі какашки! (залишилось: $rem)');
      return false;
    }
    gameState.completeLevel();
    showFeedback('Собаку спіймано! Рівень пройдено!');
    return true;
  }

  void showFeedback(String msg) => feedbackNotifier.value = msg;

  void onJoystickMove(Offset direction) {
    if (gameState.levelCompleted || direction.distance < 0.3) return;
    if (direction.dx.abs() > direction.dy.abs()) {
      movePlayer(direction.dx > 0 ? Direction.right : Direction.left);
    } else {
      movePlayer(direction.dy > 0 ? Direction.down : Direction.up);
    }
  }
}

// ── Grid background ──────────────────────────────────────────────────────────

class GridBackground extends Component with HasGameReference<DogChaseGame> {
  GridBackground() {
    priority = 0;
  }
  @override
  void render(Canvas canvas) {
    final gridSize = game.levelConfig.gridSize;
    final cs = game.cellSize;
    if (cs <= 0) return;

    final grassLight = Paint()..color = const Color(0xFF4CAF50);
    final grassDark  = Paint()..color = const Color(0xFF388E3C);
    final pathFill   = Paint()..color = const Color(0xFFE0C097);
    final gridLine   = Paint()
      ..color       = Colors.black26
      ..style       = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final pathEdge   = Paint()
      ..color       = const Color(0xFFBCAAA4)
      ..style       = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Checkered grass
    for (int x = 0; x < gridSize; x++) {
      for (int y = 0; y < gridSize; y++) {
        final rect = Rect.fromLTWH(x * cs, y * cs, cs, cs);
        canvas.drawRect(rect, (x + y).isEven ? grassLight : grassDark);
        canvas.drawRect(rect, gridLine);
      }
    }


    const pathCells = [
      Point(0, 0), Point(1, 0), Point(2, 0),
      Point(2, 1), Point(2, 2), Point(3, 2),
      Point(4, 2), Point(4, 3), Point(4, 4), Point(5, 4),
    ];
    for (final pt in pathCells) {
      if (pt.x < gridSize && pt.y < gridSize) {
        final r = Rect.fromLTWH(pt.x * cs + 2, pt.y * cs + 2, cs - 4, cs - 4);
        final rr = RRect.fromRectAndRadius(r, const Radius.circular(5));
        canvas.drawRRect(rr, pathFill);
        canvas.drawRRect(rr, pathEdge);
      }
    }
  }
}
