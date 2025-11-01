import 'package:flutter/material.dart';

import '../models/event_type.dart';
import '../utils/app_text_styles.dart';
import '../utils/icon_utils.dart';

class EventFormPayload {
  EventFormPayload({
    required this.name,
    required this.iconName,
    required this.colorValue,
    required this.targetInterval,
  });

  final String name;
  final String iconName;
  final int colorValue;
  final Duration? targetInterval;
}

class EventFormScreen extends StatefulWidget {
  const EventFormScreen({
    super.key,
    required this.onSubmit,
    this.initialEvent,
  });

  final Future<EventType> Function(EventFormPayload payload) onSubmit;
  final EventType? initialEvent;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _targetController;
  late String _selectedIcon;
  late Color _selectedColor;
  bool _isSaving = false;

  final List<Color> _colorPalette = const [
    Color(0xFF0B3D91), // Dark royal blue
    Color(0xFF1565C0), // Strong blue
    Color(0xFF1A237E), // Indigo
    Color(0xFF4527A0), // Deep purple
    Color(0xFF4A148C), // Royal purple
    Color(0xFF01579B), // Dark cyan-blue
    Color(0xFF1976D2), // Bold blue
    Color(0xFF0D47A1), // Navy
    Color(0xFF004D40), // Teal
    Color(0xFF00695C), // Deep teal
    Color(0xFF1B5E20), // Forest green
    Color(0xFF2E7D32), // Emerald
    Color(0xFF2F3E46), // Blue-gray
    Color(0xFF37474F), // Graphite
    Color(0xFF263238), // Charcoal
    Color(0xFF3E2723), // Dark mahogany
    Color(0xFF4E342E), // Mocha
    Color(0xFF8D6E63), // Warm brown
    Color(0xFF9E9D24), // Dark gold
    Color(0xFFB8860B), // Goldenrod
    Color(0xFF996515), // Bronze
    Color(0xFFB71C1C), // Deep red
    Color(0xFFC62828), // Crimson
    Color(0xFFD32F2F), // Scarlet
  ];

  @override
  void initState() {
    super.initState();
    final event = widget.initialEvent;
    _nameController = TextEditingController(text: event?.name ?? '');
    _targetController = TextEditingController(
      text: event?.targetInterval != null ? (event!.targetInterval!.inHours).toString() : '',
    );
    _selectedIcon = event?.iconName ?? kIconOptions.first.name;
    _selectedColor = event?.color ?? _colorPalette.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialEvent != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Event' : 'New Event'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    hintText: 'e.g. Take medication',
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  'Icon',
                  style: AppTextStyles.sectionHeader(context),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    const spacing = 12.0;
                    const itemSize = 44.0;
                    final tiles = <Widget>[];
                    for (final option in kIconOptions) {
                      final isSelected = _selectedIcon == option.name;
                      tiles.add(
                        SizedBox(
                          width: itemSize,
                          height: itemSize,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                setState(() {
                                  _selectedIcon = option.name;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.18)
                                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? Theme.of(context).colorScheme.primary
                                        : Theme.of(context).colorScheme.outline.withValues(alpha: 0.4),
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  option.icon,
                                  size: 20,
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }

                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: tiles,
                    );
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  'Color',
                  style: AppTextStyles.sectionHeader(context),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final color in _colorPalette)
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedColor = color;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _selectedColor == color
                                  ? Theme.of(context).colorScheme.onPrimary
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: _selectedColor == color
                              ? const Icon(Icons.check, color: Colors.white)
                              : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _targetController,
                  decoration: const InputDecoration(
                    labelText: 'Target interval (hours)',
                    hintText: 'Optional',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isSaving ? null : _submit,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: _isSaving
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5),
                            )
                          : Text(isEditing ? 'Save changes' : 'Create event'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    int? targetHours;
    if (_targetController.text.trim().isNotEmpty) {
      targetHours = int.tryParse(_targetController.text.trim());
      if (targetHours == null || targetHours < 0) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Target interval must be a positive number.')));
        return;
      }
    }
    final payload = EventFormPayload(
      name: _nameController.text.trim(),
      iconName: _selectedIcon,
      colorValue: _selectedColor.toARGB32(),
      targetInterval: targetHours != null && targetHours > 0 ? Duration(hours: targetHours) : null,
    );

    setState(() {
      _isSaving = true;
    });

    try {
      final created = await widget.onSubmit(payload);
      if (mounted) {
        Navigator.of(context).pop(created);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}
