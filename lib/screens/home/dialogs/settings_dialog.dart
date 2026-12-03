import 'package:flutter/material.dart';
import '../../../state/app_state_manager.dart';
import '../../../services/alarm_notification_service.dart';
import '../../alarm/dialogs/alarm_catalog_dialog.dart';

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({super.key});

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  bool _notifGranted = true;
  bool _exactAlarmGranted = true;

  @override
  void initState() {
    super.initState();
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    final status = await AlarmNotificationService.instance.getPermissionStatus();
    if (mounted) {
      setState(() {
        _notifGranted = status['notifications'] ?? true;
        _exactAlarmGranted = status['exactAlarms'] ?? true;
      });
    }
  }

  void _confirmResetData(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Schedules & Tasks?'),
        content: const Text(
          'This action will permanently delete all courses, schedules, and tasks stored on this device. Your imported alarm audio files will be preserved. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await AppStateManager.instance.resetAllData();
              if (context.mounted) {
                Navigator.pop(context); // Close settings dialog
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All schedules and tasks have been successfully cleared.'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Reset Data'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'App Settings',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),

              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.music_note_outlined, color: Colors.blue),
                title: const Text('Alarm Sounds Catalog'),
                subtitle: const Text('Manage default tones & custom device audio imports'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => const AlarmCatalogDialog(),
                  );
                },
              ),
              const Divider(height: 1),

              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  (_notifGranted && _exactAlarmGranted)
                      ? Icons.notifications_active_outlined
                      : Icons.warning_amber_rounded,
                  color: (_notifGranted && _exactAlarmGranted) ? Colors.blue : Colors.orange,
                ),
                title: const Text('Test Alarm & Permissions'),
                subtitle: Text(
                  (_notifGranted && _exactAlarmGranted)
                      ? 'Tap to test alarm outside app (5s)'
                      : 'Exact Alarm / Notification permission needed!',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!_notifGranted || !_exactAlarmGranted)
                      TextButton(
                        onPressed: () async {
                          await AlarmNotificationService.instance.requestPermissions();
                          await _loadPermissions();
                        },
                        child: const Text('Allow'),
                      ),
                    FilledButton.tonal(
                      onPressed: () async {
                        await AlarmNotificationService.instance.requestPermissions();
                        await AlarmNotificationService.instance.scheduleTestAlarmIn5Seconds();
                        await _loadPermissions();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Test alarm set for 5 seconds! Close/minimize app to test.'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      child: const Text('Test 5s'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.wifi_off_outlined, color: Colors.green),
                title: const Text('Architecture Mode'),
                subtitle: const Text('100% Offline-First SQLite Storage'),
              ),
              const Divider(height: 1),

              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.delete_forever_outlined, color: Colors.red),
                title: const Text('Clear & Reset Schedules & Tasks', style: TextStyle(color: Colors.red)),
                subtitle: const Text('Delete all local courses, schedules, and tasks (audio preserved)'),
                onTap: () => _confirmResetData(context),
              ),
              const SizedBox(height: 16),

              Center(
                child: Column(
                  children: [
                    Text(
                      'DayNix v1.0.0',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'College Schedule Management & Task Reminders',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
