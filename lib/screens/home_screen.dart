import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/event_type.dart';
import '../state/event_controller.dart';
import '../widgets/event_tile.dart';
import 'event_detail_screen.dart';
import 'event_form_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SinceThen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _showAccessibilityDialog(context),
            tooltip: 'Accessibility',
          ),
        ],
      ),
      body: Consumer<EventController>(
        builder: (context, controller, _) {
          if (!controller.isInitialized) {
            return const Center(child: CircularProgressIndicator());
          }
          final events = controller.events;
          if (events.isEmpty) {
            return const _EmptyState();
          }
          return ListView.builder(
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return EventTile(
                event: event,
                onOpenDetails: () => _openDetails(context, event),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createEvent(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Event'),
      ),
    );
  }

  Future<void> _createEvent(BuildContext context) async {
    final controller = context.read<EventController>();
    final result = await Navigator.of(context).push<EventType?>(
      MaterialPageRoute(
        builder: (_) => EventFormScreen(
          onSubmit: (payload) async {
            final event = await controller.createEvent(
              name: payload.name,
              iconName: payload.iconName,
              colorValue: payload.colorValue,
              targetInterval: payload.targetInterval,
            );
            return event;
          },
        ),
      ),
    );
    if (result != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Created "${result.name}"')),
      );
    }
  }

  Future<void> _openDetails(BuildContext context, EventType event) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: event.id)),
    );
  }

  void _showAccessibilityDialog(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Accessibility',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 16),
            Text(
              '• Respects system text scaling.\n'
              '• Provides high-contrast color ramp per event.\n'
              '• Supports screen reader labels on all key controls.',
            ),
            SizedBox(height: 16),
            Text(
              'Adjust text size via system accessibility settings for best results.',
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.timer_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Build your first timer',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Add an activity like “Took medication” or “Watered plants”. Tap the tile anytime to log it instantly.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
