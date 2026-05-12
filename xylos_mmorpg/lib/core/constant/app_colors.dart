/// AppColors — Dark Sci-Fi Political Terminal palette
/// Ported from Echo of Xylos & extended for Flame game overlay
library;

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Background ───────────────────────────────────────────────
  static const Color backgroundPrimary   = Color(0xFF0E1116);
  static const Color backgroundSecondary = Color(0xFF151A22);
  static const Color panelStroke         = Color(0xFF242B36);
  static const Color dividerLine         = Color(0xFF2E3746);

  // ── Text ────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFFE6EAF0);
  static const Color textSecondary = Color(0xFFAAB2C0);
  static const Color textMuted     = Color(0xFF6F7888);

  // ── Semantic ─────────────────────────────────────────────────
  static const Color success = Color(0xFF4CD964);
  static const Color warning = Color(0xFFF5A623);
  static const Color danger  = Color(0xFFFF4D4F);
  static const Color info    = Color(0xFF4DA3FF);

  // ── Faction Accents ──────────────────────────────────────────
  static const Color factionConcordium      = Color(0xFF5FB3FF);
  static const Color factionArcanumSeekers  = Color(0xFFB084FF);
  static const Color factionIronHegemony    = Color(0xFFC0392B);
  static const Color factionMeridianCartel  = Color(0xFFF1C40F);
  static const Color factionOmniCorp        = Color(0xFF00E5FF);
  static const Color factionChildrenShard   = Color(0xFF7DFF9A);
  static const Color factionStarforged      = Color(0xFFFF7A18);

  // ── Rarity ───────────────────────────────────────────────────
  static const Color rarityCommon    = Color(0xFFB0B6C3);
  static const Color rarityUncommon  = Color(0xFF5CD68D);
  static const Color rarityRare      = Color(0xFF4DA3FF);
  static const Color rarityEpic      = Color(0xFFB084FF);
  static const Color rarityLegendary = Color(0xFFFF9F1C);

  // ── Stat Bars ────────────────────────────────────────────────
  static const Color statHp  = Color(0xFFFF4D4F);
  static const Color statMp  = Color(0xFF4DA3FF);
  static const Color statAtk = Color(0xFFFF7A18);
  static const Color statDef = Color(0xFF5FB3FF);
  static const Color statAgi = Color(0xFF7DFF9A);
  static const Color statPer = Color(0xFFB084FF);

  // ── HUD overlay (semi-transparent) ──────────────────────────
  static const Color hudBackground = Color(0xCC0E1116);
  static const Color hudBorder     = Color(0x554DA3FF);

  // ── Helpers ──────────────────────────────────────────────────
  static Color getFactionColor(int id) {
    switch (id) {
      case 1: return factionConcordium;
      case 2: return factionArcanumSeekers;
      case 3: return factionIronHegemony;
      case 4: return factionMeridianCartel;
      case 5: return factionOmniCorp;
      case 6: return factionChildrenShard;
      case 7: return factionStarforged;
      default: return textMuted;
    }
  }

  static Color getFactionColorByTag(String tag) {
    switch (tag.toUpperCase().replaceAll(' ', '_')) {
      case 'CONCORDIUM':           return factionConcordium;
      case 'THE_ARCANUM_SEEKERS':  return factionArcanumSeekers;
      case 'IRON_HEGEMONY':        return factionIronHegemony;
      case 'MERIDIAN_CARTEL':      return factionMeridianCartel;
      case 'OMNICORP':             return factionOmniCorp;
      case 'CHILDREN_OF_THE_SHARD': return factionChildrenShard;
      case 'STARFORGED_LEGION':
      case 'STARFORGED':           return factionStarforged;
      default:                     return info;
    }
  }

  static Color getStatColor(String code) {
    switch (code.toLowerCase()) {
      case 'hp':  return statHp;
      case 'mp':  return statMp;
      case 'atk': return statAtk;
      case 'def': return statDef;
      case 'agi': return statAgi;
      case 'per': return statPer;
      default:    return textMuted;
    }
  }

  static Color getRarityColor(String rarity) {
    switch (rarity.toLowerCase()) {
      case 'common':    return rarityCommon;
      case 'uncommon':  return rarityUncommon;
      case 'rare':      return rarityRare;
      case 'epic':      return rarityEpic;
      case 'legendary': return rarityLegendary;
      default:          return rarityCommon;
    }
  }
}
