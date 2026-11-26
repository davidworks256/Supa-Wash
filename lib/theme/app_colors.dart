import 'package:flutter/material.dart';

/// Color tokens measured from the SupaWash Figma exports (docs/screens/).
abstract final class AppColors {
  // Brand
  static const primary = Color(0xFF1D4ED8); // royal blue — buttons, selection
  static const primaryPressed = Color(0xFF1E40AF);
  static const primaryContainer = Color(0xFFEFF6FF); // selected chip tint
  static const onPrimaryContainer = primary;

  // Text
  static const ink = Color(0xFF0F172A); // headings / slate-900
  static const body = Color(0xFF334155); // slate-700 secondary text
  static const muted = Color(0xFF64748B); // slate-500 captions
  static const faint = Color(0xFF94A3B8); // disabled text, upcoming timeline

  // Lines & surfaces
  static const border = Color(0xFFCBD5E1); // input/chip outline
  static const borderSoft = Color(0xFFE2E8F0);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFF8FAFC); // info boxes, delivered chip

  // Page background gradient (auth screens)
  static const bgGradientTop = Color(0xFFFFFBFF);
  static const bgGradientBottom = Color(0xFFE5EBFA);

  // Splash gradient
  static const splashTop = Color(0xFFE2F4FD);
  static const splashMid = Color(0xFFBBE5FB);
  static const splashBottom = Color(0xFFB0E1FA);

  // Semantic
  static const success = Color(0xFF059669); // service-area note, discount
  static const successDark = Color(0xFF047857); // "Min. 48h turnaround"
  static const successContainer = Color(0xFFD1FAE5); // PROMO badge fill
  static const error = Color(0xFFDC2626); // log out, errors
  static const errorBright = Color(0xFFFF0000); // mismatch field border
  static const warning = Color(0xFFD97706); // amber "Note:" chip
  static const warningContainer = Color(0xFFFEF3C7);

  // Misc chrome
  static const darkAction = ink; // Apply button
  static const mtnGold = Color(0xFFFFCC00);
  static const airtelRed = Color(0xFFE4002B);
  static const cardShadow = Color(0x331D4ED8);
}
