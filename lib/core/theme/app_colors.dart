import 'package:flutter/material.dart';

class AppColors {
  // ── Brand ───────────────────────────────────────────────────
  static const Color primary       = Color(0xFF6C63FF);   // Purple — premium
  static const Color primaryDark   = Color(0xFF4F46E5);
  static const Color primaryLight  = Color(0xFFEEEDFF);

  // ── Sidebar ──────────────────────────────────────────────────
  static const Color sidebarBg     = Color(0xFF0F0E1A);   // Near-black
  static const Color sidebarSurface = Color(0xFF1A1929);  // Card hover
  static const Color sidebarBorder = Color(0xFF2A2840);

  // ── Page ─────────────────────────────────────────────────────
  static const Color background    = Color(0xFFF4F6FB);
  static const Color surface       = Colors.white;
  static const Color border        = Color(0xFFE8ECF4);

  // ── Text ─────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFF12122A);
  static const Color textSecondary = Color(0xFF8490A8);
  static const Color textMuted     = Color(0xFFB5BFD0);

  // ── Accent palette ───────────────────────────────────────────
  static const Color statPurple    = Color(0xFF8B5CF6);
  static const Color statBlue      = Color(0xFF3B82F6);
  static const Color statGreen     = Color(0xFF10B981);
  static const Color statOrange    = Color(0xFFF97316);
  static const Color statPink      = Color(0xFFEC4899);
  static const Color statTeal      = Color(0xFF14B8A6);

  // ── Status ───────────────────────────────────────────────────
  static const Color danger        = Color(0xFFEF4444);
  static const Color warning       = Color(0xFFF59E0B);
  static const Color success       = Color(0xFF22C55E);

  // Legacy alias for compatibility
  static const Color sidebarBackground = sidebarBg;
  static const Color sidebarItemHover  = sidebarSurface;
}
