/// GameDatabase — local persistence via SharedPreferences
library;

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xylos_mmorpg/data/models/player_data.dart';

class GameDatabase {
  GameDatabase._();
  static final GameDatabase instance = GameDatabase._();

  static const _keyPlayer  = 'player_data';
  static const _keySession = 'nakama_session_token';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Player ───────────────────────────────────────────────────
  Future<void> savePlayerData(PlayerData player) async {
    final p = _prefs ?? await SharedPreferences.getInstance();
    await p.setString(_keyPlayer, jsonEncode(player.toJson()));
  }

  PlayerData? getPlayerData() {
    final raw = _prefs?.getString(_keyPlayer);
    if (raw == null) return null;
    try { return PlayerData.fromJson(jsonDecode(raw)); } catch (_) { return null; }
  }

  bool get hasCharacter => _prefs?.containsKey(_keyPlayer) ?? false;

  Future<void> deletePlayerData() async {
    await _prefs?.remove(_keyPlayer);
  }

  // ── Session ──────────────────────────────────────────────────
  Future<void> saveSessionToken(String token) async {
    final p = _prefs ?? await SharedPreferences.getInstance();
    await p.setString(_keySession, token);
  }

  String? getSessionToken() => _prefs?.getString(_keySession);

  Future<void> clearSession() async {
    await _prefs?.remove(_keySession);
  }
}
