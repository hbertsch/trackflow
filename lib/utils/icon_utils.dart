import 'package:flutter/material.dart';

class IconOption {
  const IconOption({required this.name, required this.icon});

  final String name;
  final IconData icon;
}

const List<IconOption> kIconOptions = [
  // Health & Medical (8 icons)
  IconOption(name: 'medication', icon: Icons.medication),
  IconOption(name: 'vitamins', icon: Icons.science),
  IconOption(name: 'thermometer', icon: Icons.thermostat),
  IconOption(name: 'doctor', icon: Icons.local_hospital),
  IconOption(name: 'therapy', icon: Icons.psychology),
  IconOption(name: 'phone', icon: Icons.phone),
  IconOption(name: 'heart_rate', icon: Icons.monitor_heart),
  IconOption(name: 'timer', icon: Icons.timer),

  // Personal Care & Hygiene (6 icons)
  IconOption(name: 'shower', icon: Icons.shower),
  IconOption(name: 'toothbrush', icon: Icons.sanitizer), // Best available alternative
  IconOption(name: 'skincare', icon: Icons.face),
  IconOption(name: 'haircut', icon: Icons.content_cut),
  IconOption(name: 'sleep', icon: Icons.bedtime),
  IconOption(name: 'spa', icon: Icons.spa),

  // Nutrition & Hydration (5 icons)
  IconOption(name: 'water', icon: Icons.water_drop),
  IconOption(name: 'meal', icon: Icons.restaurant),
  IconOption(name: 'coffee', icon: Icons.coffee),
  IconOption(name: 'snack', icon: Icons.fastfood),
  IconOption(name: 'supplement', icon: Icons.science),

  // Exercise & Movement (6 icons)
  IconOption(name: 'workout', icon: Icons.fitness_center),
  IconOption(name: 'running', icon: Icons.directions_run),
  IconOption(name: 'walking', icon: Icons.directions_walk),
  IconOption(name: 'cycling', icon: Icons.directions_bike),
  IconOption(name: 'yoga', icon: Icons.self_improvement),
  IconOption(name: 'stretching', icon: Icons.accessibility_new),

  // Home & Chores (5 icons)
  IconOption(name: 'cleaning', icon: Icons.cleaning_services),
  IconOption(name: 'laundry', icon: Icons.local_laundry_service),
  IconOption(name: 'plant_care', icon: Icons.local_florist),
  IconOption(name: 'pet_care', icon: Icons.pets),
  IconOption(name: 'groceries', icon: Icons.shopping_cart),

  // Work & Productivity (4 icons)
  IconOption(name: 'work', icon: Icons.work),
  IconOption(name: 'meeting', icon: Icons.groups),
  IconOption(name: 'email', icon: Icons.email),
  IconOption(name: 'deadline', icon: Icons.schedule),

  // Hobbies & Learning (6 icons)
  IconOption(name: 'reading', icon: Icons.menu_book),
  IconOption(name: 'music', icon: Icons.music_note),
  IconOption(name: 'art', icon: Icons.palette),
  IconOption(name: 'photography', icon: Icons.photo_camera),
  IconOption(name: 'gaming', icon: Icons.sports_esports),
  IconOption(name: 'cooking', icon: Icons.restaurant_menu),
];

IconData iconFromName(String name) {
  return kIconOptions.firstWhere(
    (option) => option.name == name,
    orElse: () => kIconOptions.last,
  ).icon;
}
