import 'package:flutter/material.dart';

class IconOption {
  const IconOption({required this.name, required this.icon});

  final String name;
  final IconData icon;
}

const List<IconOption> kIconOptions = [
  // Wellness & health
  IconOption(name: 'medication', icon: Icons.medication),
  IconOption(name: 'vitamin', icon: Icons.local_hospital),
  IconOption(name: 'hydration', icon: Icons.water_drop),
  IconOption(name: 'water', icon: Icons.opacity),
  IconOption(name: 'nutrition', icon: Icons.restaurant),
  IconOption(name: 'sleep', icon: Icons.bedtime),

  // Movement & habits
  IconOption(name: 'exercise', icon: Icons.fitness_center),
  IconOption(name: 'stretch', icon: Icons.accessibility_new),
  IconOption(name: 'mindfulness', icon: Icons.self_improvement),
  IconOption(name: 'steps', icon: Icons.directions_walk),

  // Home & tasks
  IconOption(name: 'plant', icon: Icons.local_florist),
  IconOption(name: 'cleaning', icon: Icons.cleaning_services),
  IconOption(name: 'laundry', icon: Icons.local_laundry_service),
  IconOption(name: 'pets', icon: Icons.pets),

  // learning & hobbies
  IconOption(name: 'piano', icon: Icons.piano),
  IconOption(name: 'journal', icon: Icons.menu_book),
  IconOption(name: 'reading', icon: Icons.menu_book_outlined),
  IconOption(name: 'coding', icon: Icons.computer),
  IconOption(name: 'art', icon: Icons.palette_outlined),

  // Social & admin
  IconOption(name: 'call', icon: Icons.call),
  IconOption(name: 'meeting', icon: Icons.groups),
  IconOption(name: 'finance', icon: Icons.account_balance_wallet),
  IconOption(name: 'custom', icon: Icons.widgets),
];

IconData iconFromName(String name) {
  return kIconOptions.firstWhere(
    (option) => option.name == name,
    orElse: () => kIconOptions.last,
  ).icon;
}
