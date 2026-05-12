/// GameConfig — Centralized multipliers & game-wide constants
/// Ported from Echo of Xylos with Flame/MMORPG extensions
library;

class GameConfig {
  GameConfig._();

  // ── World ────────────────────────────────────────────────────
  static const int   tileSize         = 32;       // px per tile
  static const double cameraZoom      = 2.0;       // default zoom
  static const double cameraLerpSpeed = 5.0;       // smooth follow
  static const int   fogRadius        = 6;         // fog-of-war tile radius

  // ── Character ────────────────────────────────────────────────
  static const double playerSpeed     = 80.0;      // pixels/sec
  static const int    maxPlayerLevel  = 100;
  static const int    spriteFrameSize = 32;        // sprite sheet frame size (px)

  // ── EXP Rates ────────────────────────────────────────────────
  static double expMultiplier         = 1.0;
  static int    applyExp(int base)    => (base * expMultiplier).round();

  // ── Combat ───────────────────────────────────────────────────
  /// Total_Damage = (Base_Atk × Ras_Modifier) - (Target_Def × 0.5)
  static double calcDamage({
    required int baseAtk,
    required double raceModifier,
    required int targetDef,
  }) {
    final raw = (baseAtk * raceModifier) - (targetDef * 0.5);
    return raw < 1 ? 1 : raw;
  }

  static double dropRateMultiplier    = 1.0;
  static double multiEnemyExpBonus    = 1.3;
  static double eliteEnemyExpBonus    = 1.6;

  // ── Race Modifiers ───────────────────────────────────────────
  static const Map<String, double> raceAtkModifier = {
    'SOLAN':     1.0,
    'PROGENOI':  1.2,
    'DRAKONID':  1.4,
    'NORDARI':   1.1,
    'FELYNE':    0.9,
    'MACHINAE':  1.3,
    'LUMINARY':  1.0,
  };

  static double getRaceModifier(String raceCode) =>
      raceAtkModifier[raceCode.toUpperCase()] ?? 1.0;

  // ── Economy ──────────────────────────────────────────────────
  static double creditMultiplier      = 1.0;
  static double foreignTradeTax       = 8.0;
  static double currencyExchangeTax   = 5.0;
  static int    applyCredits(int base) => (base * creditMultiplier).round();

  // ── Network ──────────────────────────────────────────────────
  static const Duration tickRate   = Duration(milliseconds: 100);
  static const Duration syncInterval = Duration(seconds: 2);
}
