import 'package:flutter/material.dart';

class PortalItem {
  final String id;
  final String titleKey;
  final String descKey;
  final IconData icon;
  final Color accentColor;
  final List<Color> gradient;

  const PortalItem({
    required this.id,
    required this.titleKey,
    required this.descKey,
    required this.icon,
    required this.accentColor,
    required this.gradient,
  });
}
