import 'package:flutter/material.dart';

class AppTextStyles {
  /// Bold event title style used for event names
  static TextStyle eventTitle(BuildContext context) =>
      Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ) ?? const TextStyle(fontWeight: FontWeight.w700);

  /// Bold elapsed time style for duration displays
  static TextStyle elapsedTime(BuildContext context) =>
      Theme.of(context).textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.bold,
      ) ?? const TextStyle(fontWeight: FontWeight.bold);

  /// Section header style for form labels and screen sections
  static TextStyle sectionHeader(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ) ?? const TextStyle(fontWeight: FontWeight.w600);

  /// Headline style for screen titles and major headings
  static TextStyle headline(BuildContext context) =>
      Theme.of(context).textTheme.headlineSmall ?? const TextStyle();

  /// Body text style for descriptions and content
  static TextStyle body(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium ?? const TextStyle();

  /// Small body text style for secondary content
  static TextStyle bodySmall(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall ?? const TextStyle();

  /// Label style for form inputs and chips
  static TextStyle label(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium ?? const TextStyle();
}