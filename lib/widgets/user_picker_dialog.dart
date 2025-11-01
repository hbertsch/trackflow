import 'package:flutter/material.dart';

import '../models/user.dart';

Future<String?> showUserPickerDialog({
  required BuildContext context,
  required List<AppUser> users,
  String title = 'Select user',
}) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(title),
      children: [
        for (final user in users)
          SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop(user.id),
            child: Text(user.name),
          ),
        SimpleDialogOption(
          onPressed: () => Navigator.of(ctx).pop(null),
          child: Text(
            'Cancel',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      ],
    ),
  );
}
