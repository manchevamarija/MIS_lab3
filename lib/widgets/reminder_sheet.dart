import 'package:flutter/material.dart';

import '../services/notification_service.dart';

class ReminderSheet extends StatefulWidget {
  final NotificationService notifications;

  const ReminderSheet(this.notifications, {super.key});

  @override
  State<ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<ReminderSheet> {
  String? message;
  bool busy = false;

  Future<void> _update(bool? value) async {
    setState(() {
      busy = true;
      message = null;
    });
    try {
      if (value == null) {
        await widget.notifications.showNow();
        message = 'Известувањето е испратено.';
      } else if (!await widget.notifications.setEnabled(value)) {
        message = 'Известувањата се исклучени во поставките на телефонот.';
      }
    } catch (_) {
      message = 'Потсетникот не е достапен.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.notifications;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
        child: ListenableBuilder(
          listenable: service,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Дневен потсетник', style: Theme.of(context).textTheme.headlineSmall),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.notifications_active_outlined),
                title: const Text('Рецепт на денот'),
                subtitle: const Text('12:00 · секој ден'),
                value: service.enabled,
                onChanged: busy || !service.ready ? null : _update,
              ),
              if (service.enabled) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1B2A41)),
                  onPressed: busy ? null : () => _update(null),
                  icon: const Icon(Icons.send_outlined),
                  label: const Text('Пробно известување'),
                ),
              ],
              if (message != null || !service.ready)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(message ?? 'Потсетникот не е достапен во моментов.'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
