import 'package:flutter/material.dart';



/// 60-30-10 Rule Visual Control System Design Tokens
class AppColors {
  // 60% Dominant Neutral: Canvas space and primary enclosures
  static const Color scaffoldBackground = Color(0xFFF8F9FA);
  static const Color cardHousing = Color(0xFFFFFFFF);

  // 30% Secondary Structure: Readability, unselected states, and framework frames
  static const Color structuralText = Color(0xFF212529);
  static const Color mutedLabel = Color(0xFF4A5568);
  static const Color borderUnselected = Color(0xFFCBD5E1);
  
  // --- SOLID UNSELECTED HOUSING TOKENS ---
  static const Color switchBackgroundUnselected = Color(0xFFE2E8F0);

  // 10% Intentional Accent: High-visibility kinetic tracks and failure states
  static const Color switchBackgroundSelected = Color(0xFF0056B3);
  static const Color coreAccentBlue = Color(0xFF0056B3);
  static const Color textSelected = Color(0xFFFFFFFF);
  static const Color criticalErrorAlert = Color(0xFFDC3545);

  /// The flat uncompleted baseline progress border track layout rail.
  static const Color timerProgressTrack = Color(0xFF0056B3); 

  /// The distinct active progress stroke segment.
  static const Color timerProgressSegment = Color(0xFF81C784); // Material Light Green 300

  /// The high-visibility indicator text for frozen stopwatch displays.
  static const Color timerFreezeText = Color(0xFF388E3C); // Material Dark Green 700

  /// Deep, heavy blue for endurance/long-distance trials
  static const Color longSwimTrack = Color(0xFF0056B3); 
  
  /// Sharp, bright cyan/light blue for sprint/short-distance trials
  static const Color shortSwimTrack = Color(0xFF00BFFF); 
  
  /// The absolute zero-line for CSS pace normalisation
  static const Color cssBaseline = Color(0xFFDC3545);
}