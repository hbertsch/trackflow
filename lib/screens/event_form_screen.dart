import 'package:flutter/material.dart';
import 'package:medi_tracker/l10n/app_localizations.dart';

import '../models/event_type.dart';
import '../utils/app_localizations_extension.dart';
import '../utils/app_message.dart';
import '../utils/app_text_styles.dart';
import '../utils/icon_utils.dart';

enum TimeUnit {
  minutes,
  hours,
  days;

  int get microsecondsPerUnit {
    switch (this) {
      case TimeUnit.minutes:
        return Duration.microsecondsPerMinute;
      case TimeUnit.hours:
        return Duration.microsecondsPerHour;
      case TimeUnit.days:
        return Duration.microsecondsPerDay;
    }
  }

  Duration toDuration(int value) =>
      Duration(microseconds: value * microsecondsPerUnit);

  int fromDuration(Duration duration) =>
      duration.inMicroseconds ~/ microsecondsPerUnit;

  String label(AppLocalizations l10n) {
    switch (this) {
      case TimeUnit.minutes:
        return l10n.timeUnitMinutes;
      case TimeUnit.hours:
        return l10n.timeUnitHours;
      case TimeUnit.days:
        return l10n.timeUnitDays;
    }
  }

  String shortLabel(AppLocalizations l10n) {
    switch (this) {
      case TimeUnit.minutes:
        return l10n.timeUnitShortMinutes;
      case TimeUnit.hours:
        return l10n.timeUnitShortHours;
      case TimeUnit.days:
        return l10n.timeUnitShortDays;
    }
  }
}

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
  late TimeUnit _selectedTimeUnit;
  bool _isSaving = false;

  final List<Color> _colorPalette = const [
    Color(0xFFFF5252), // Vivid red
    Color(0xFFDF323B), // Dark red
    Color(0xFF9F0010), // Dark red
    Color(0xFF610000), // Deep red

    Color(0xFFFF6D00), // Vivid orange
    Color(0xFFFF6D00), // Vivid orange (corrected duplicate)
    Color(0xFFA04500), // Dark orange

    Color(0xFF7DAF42), // Light green
    Color(0xFF648c34), // Medium green
    Color(0xFF4b6927), // Dark green
    Color(0xFF028900), // Deep green

    Color(0xFF00A0B2), // Light teal
    Color(0xFF00808e), // Medium teal
    Color(0xFF00606a), // Dark teal

    Color(0xFF7C4DFF), // Deep violet
    Color(0xFF633dcc), // Deep violet
    Color(0xFF4a2e99), // Deep violet

    Color(0xFFF50057), // Deep pink
    Color(0xFFc40045), // Deep pink
    Color(0xFF930034), // Deep pink

    Color(0xFFBE6F1A), // Orange brown
    Color(0xFF985814), // Medium brown
    Color(0xFF72420f), // Dark brown

    Color(0xFF878B8C), // Light gray
    Color(0xFF5e6162), // Dark gray
  ];

  @override
  void initState() {
    super.initState();
    final event = widget.initialEvent;
    _nameController = TextEditingController(text: event?.name ?? '');
    
    // Handle target interval with smart unit detection
    if (event?.targetInterval != null) {
      final duration = event!.targetInterval!;
      if (duration.inDays > 0 && duration.inDays * Duration.microsecondsPerDay == duration.inMicroseconds) {
        _selectedTimeUnit = TimeUnit.days;
        _targetController = TextEditingController(text: duration.inDays.toString());
      } else if (duration.inHours > 0 && duration.inHours * Duration.microsecondsPerHour == duration.inMicroseconds) {
        _selectedTimeUnit = TimeUnit.hours;
        _targetController = TextEditingController(text: duration.inHours.toString());
      } else {
        _selectedTimeUnit = TimeUnit.minutes;
        _targetController = TextEditingController(text: duration.inMinutes.toString());
      }
    } else {
      _selectedTimeUnit = TimeUnit.hours; // Default to hours
      _targetController = TextEditingController();
    }
    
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
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.eventFormEditTitle : l10n.eventFormCreateTitle),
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
                  decoration: InputDecoration(
                    labelText: l10n.eventFormNameLabel,
                    hintText: l10n.eventFormNameHint,
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.eventFormNameValidation;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.eventFormIconSection,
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
                  l10n.eventFormColorSection,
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
               Text(
                  l10n.eventFormTargetSection,
                  style: AppTextStyles.sectionHeader(context),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.eventFormTargetSubtitle,
                  style: AppTextStyles.bodySmall(context),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                       controller: _targetController,
                        decoration: InputDecoration(
                          hintText: l10n.eventFormTargetHintValue,
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<TimeUnit>(
                        value: _selectedTimeUnit,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        items: TimeUnit.values.map((unit) {
                          return DropdownMenuItem(
                            value: unit,
                            child: Text(unit.label(l10n)),
                          );
                        }).toList(),
                        onChanged: (TimeUnit? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _selectedTimeUnit = newValue;
                            });
                          }
                        },
                      ),
                    ),
                  ],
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
                          : Text(isEditing ? l10n.eventFormSaveChanges : l10n.eventFormCreateEvent),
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
    final l10n = context.l10n;
    
    Duration? targetInterval;
    if (_targetController.text.trim().isNotEmpty) {
      final targetValue = int.tryParse(_targetController.text.trim());
      if (targetValue == null || targetValue <= 0) {
        AppMessage.show(
          context,
          message: l10n.eventFormInvalidInterval,
          isError: true,
        );
        return;
      }
      targetInterval = _selectedTimeUnit.toDuration(targetValue);
    }
    
    final payload = EventFormPayload(
      name: _nameController.text.trim(),
      iconName: _selectedIcon,
      colorValue: _selectedColor.toARGB32(),
      targetInterval: targetInterval,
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
