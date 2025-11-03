import 'package:flutter/material.dart';

import '../models/user.dart';
import '../utils/app_localizations_extension.dart';

Future<String?> showUserPickerDialog({
  required BuildContext context,
  required List<AppUser> users,
  String? title,
}) {
  final l10n = context.l10n;
  return showDialog<String>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(title ?? l10n.userPickerTitleSelect),
      children: [
        for (final user in users)
          SimpleDialogOption(
            onPressed: () => Navigator.of(ctx).pop(user.id),
            child: Text(user.name),
          ),
        SimpleDialogOption(
          onPressed: () => Navigator.of(ctx).pop(null),
          child: Text(
            l10n.userPickerCancel,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      ],
    ),
  );
}
