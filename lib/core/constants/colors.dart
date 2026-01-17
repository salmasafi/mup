import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF0E7490); // Main teal background (darker shade at top)
  static const Color primaryLight = Color(0xFF06B6D4); // Lighter teal for gradients or cards
  static const Color secondary = Color(0xFF1E293B); // Dark accents (e.g., top bar shadow)
  static const Color textPrimary = Color(0xFFFFFFFF); // Main white text (titles, numbers)
  static const Color textSecondary = Color(0xFFB3C7D1); // Subtle gray text (descriptions, labels)
  static const Color buttonPrimary = Color(0xFF0EA5E9); // "Create Ticket" button background
  static const Color buttonText = Color(0xFFFFFFFF); // Text on buttons
  static const Color searchBar = Color(0xFFCBD5E1); // Search field background (light gray-blue)
  static const Color cardBackground = Color(0xFF1A6E7D); // Ticket cards/table header (slightly darker teal)
  static const Color icon = Color(0xFFE2E8F0); // Icons (light gray-white)

  // Status colors (from circles and badges)
  static const Color statusOpen = Color(0xFF3B82F6); // Blue for "Open"
  static const Color statusInProgress = Color(0xFFFBBF24); // Yellow for "In Progress"
  static const Color statusClosed = Color(0xFF22C55E); // Green for "Closed"

  // Priority colors (from badges)
  static const Color priorityMedium = Color(0xFFA3E635); // Lime green for "Medium"

  // Category colors (from badges)
  static const Color categoryTechnical = Color(0xFF60A5FA); // Light blue for "Technical"

  // Other accents
  static const Color error = Color(0xFFEF4444); // Red for delete icon
  static const Color success = Color(0xFF22C55E); // Green check
  static const Color warning = Color(0xFFFBBF24); // Yellow clock
}