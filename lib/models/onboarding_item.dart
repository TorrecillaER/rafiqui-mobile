import 'package:flutter/material.dart';

class OnboardingItem {
  final String title;
  final String highlightedWord;
  final String description;
  final List<OnboardingFeature> features;
  final Widget illustration;

  OnboardingItem({
    required this.title,
    required this.highlightedWord,
    required this.description,
    required this.features,
    required this.illustration,
  });
}

class OnboardingFeature {
  final IconData icon;
  final String label;
  final Color? iconColor;

  OnboardingFeature({
    required this.icon,
    required this.label,
    this.iconColor,
  });
}
