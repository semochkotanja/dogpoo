import 'package:flutter/foundation.dart';
import '../models/game_models.dart';
import 'level_config.dart';
import '../services/storage_service.dart';

class GameState extends ChangeNotifier {
  final StorageService _storage = StorageService();
  PlayerProgress progress = PlayerProgress();
  CharacterCustomization character = CharacterCustomization();
  DogCustomization dog = DogCustomization();

  bool _initialized = false;
  bool get initialized => _initialized;

  Future<void> init() async {
    progress = await _storage.loadProgress();
    character = await _storage.loadCharacter();
    dog = await _storage.loadDog();
    _initialized = true;
    notifyListeners();
  }

  int currentLevelId = 1;
  int collectedPoop = 0;
  int poopGoal = 0;
  bool allPoopCollected = false;
  bool levelCompleted = false;

  // Active level performance tracking
  DateTime? levelStartTime;
  int playerMovesCount = 0;

  void incrementPlayerMoves() {
    playerMovesCount++;
  }

  void collectPoop() {
    collectedPoop++;
    if (collectedPoop >= poopGoal) {
      allPoopCollected = true;
    }
    notifyListeners();
  }

  void completeLevel() {
    if (levelCompleted) return;
    levelCompleted = true;

    final durationSeconds = levelStartTime != null
        ? DateTime.now().difference(levelStartTime!).inSeconds
        : 30;

    progress.addLevelPerformance(
      durationSeconds: durationSeconds.clamp(3, 600),
      movesCount: playerMovesCount,
    );

    if (currentLevelId == progress.highestLevelUnlocked) {
      progress.highestLevelUnlocked++;
    }
    progress.coins += 100;
    _storage.saveProgress(progress);
    notifyListeners();
  }

  void resetLevel(LevelConfig config, {bool notify = true}) {
    currentLevelId = config.id;
    collectedPoop = 0;
    poopGoal = config.poopToCollect;
    allPoopCollected = false;
    levelCompleted = false;
    levelStartTime = DateTime.now();
    playerMovesCount = 0;
    if (notify) {
      notifyListeners();
    }
  }

  void updateCharacterSkin(int skin) {
    character.skin = skin;
    _storage.saveCharacter(character);
    notifyListeners();
  }

  void updateDogBreed(int breed) {
    dog.breed = breed;
    _storage.saveDog(dog);
    notifyListeners();
  }

  bool spendCoins(int amount) {
    if (progress.coins >= amount) {
      progress.coins -= amount;
      _storage.saveProgress(progress);
      notifyListeners();
      return true;
    }
    return false;
  }
}
