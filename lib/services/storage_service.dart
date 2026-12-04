import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_models.dart';

class StorageService {
  static const String _keyProgress = 'player_progress';
  static const String _keyCharacter = 'character_customization';
  static const String _keyDog = 'dog_customization';

  Future<void> saveProgress(PlayerProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyProgress, jsonEncode(progress.toJson()));
  }

  Future<PlayerProgress> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_keyProgress);
    if (data == null) return PlayerProgress();
    return PlayerProgress.fromJson(jsonDecode(data));
  }

  Future<void> saveCharacter(CharacterCustomization customization) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCharacter, jsonEncode(customization.toJson()));
  }

  Future<CharacterCustomization> loadCharacter() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_keyCharacter);
    if (data == null) return CharacterCustomization();
    return CharacterCustomization.fromJson(jsonDecode(data));
  }

  Future<void> saveDog(DogCustomization customization) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDog, jsonEncode(customization.toJson()));
  }

  Future<DogCustomization> loadDog() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_keyDog);
    if (data == null) return DogCustomization();
    return DogCustomization.fromJson(jsonDecode(data));
  }
}
