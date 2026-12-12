import 'package:material_ui/material_ui.dart';

import '../models/notification_type.dart';

class NotificationDialog extends StatelessWidget {
  final String message;
  final NotificationType type;

  const NotificationDialog({
    super.key,
    required this.message,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final (titre, icone, couleur) = switch (type) {
      NotificationType.error => (
        'Nous sommes désolés',
        Icons.error_outline,
        Colors.red,
      ),

      NotificationType.success => (
        'Succès',
        Icons.check_circle_outline,
        Colors.green,
      ),

      NotificationType.info => ('Information', Icons.info_outline, Colors.blue),
    };

    return AlertDialog(
      icon: Icon(icone, color: couleur, size: 48),
      title: Text(titre),
      content: Text(message, textAlign: TextAlign.center),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Compris'),
        ),
      ],
    );
  }
}
