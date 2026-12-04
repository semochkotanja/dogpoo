import 'dart:math';

enum DogBehavior {
  random,
  evasive,
  patrol,
  jumper;

  String get displayName {
    switch (this) {
      case DogBehavior.random:
        return 'Хаотичний біг';
      case DogBehavior.evasive:
        return 'Обережна втеча';
      case DogBehavior.patrol:
        return 'Патрулювання парком';
      case DogBehavior.jumper:
        return 'Акробат із стрибками';
    }
  }
}

enum ObstacleType {
  bushRound,
  bushWide,
  bushBloom,
  barJump,
  tireJump,
  weavePoles,
  woodBarrier,
  parkBench;

  /// Bushes: NOBODY can pass (neither player nor dog).
  /// Other obstacles: ONLY DOG can pass (player blocked, dog allowed).
  bool get isBush {
    switch (this) {
      case ObstacleType.bushRound:
      case ObstacleType.bushWide:
      case ObstacleType.bushBloom:
        return true;
      default:
        return false;
    }
  }

  /// Nobody can pass through bushes, and player cannot pass through any obstacle.
  bool get canPlayerPass => false;

  /// Only the dog can pass through the rest of the obstacles (jumps, barriers, poles, benches).
  /// Dog CANNOT pass through bushes.
  bool get canDogPass => !isBush;
}

class LevelConfig {
  final int id;
  final int gridSize;
  final int poopToCollect;
  final int obstacleCount;
  final double dogSpeed;
  final DogBehavior dogBehavior;
  final Point<int> playerStartPos;
  final Point<int> dogStartPos;
  final List<List<ObstacleType?>>? presetObstacleGrid;
  final String? title;
  final String? description;

  LevelConfig({
    required this.id,
    required this.gridSize,
    required this.poopToCollect,
    required this.obstacleCount,
    required this.dogSpeed,
    this.dogBehavior = DogBehavior.random,
    Point<int>? playerStartPos,
    Point<int>? dogStartPos,
    this.presetObstacleGrid,
    this.title,
    this.description,
  })  : playerStartPos = playerStartPos ?? const Point(0, 0),
        dogStartPos = dogStartPos ?? Point(gridSize - 1, gridSize - 1);

  static List<LevelConfig> getDefaultLevels() {
    return List.generate(10, (i) {
      final levelId = i + 1;
      final size = (6 + i).clamp(6, 15);
      return LevelConfig(
        id: levelId,
        gridSize: size,
        poopToCollect: 3 + i,
        obstacleCount: 4 + (i * 2),
        dogSpeed: 100.0 + (i * 20),
        dogBehavior: DogBehavior.values[i % DogBehavior.values.length],
        playerStartPos: const Point(0, 0),
        dogStartPos: Point(size - 1, size - 1),
      );
    });
  }
}
