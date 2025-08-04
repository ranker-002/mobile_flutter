import 'package:flutter/material.dart';
import '../../../../core/services/reminder_service.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  final ReminderService _reminderService = ReminderService();
  List<Map<String, dynamic>> _reminders = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    setState(() => _isLoading = true);
    final reminders = await _reminderService.getReminders();
    setState(() {
      _reminders = reminders;
      _isLoading = false;
    });
  }

  Future<void> _sendReminder(int reminderId, String type) async {
    setState(() => _isLoading = true);
    final success = await _reminderService.sendReminder(reminderId, type);
    
    if (mounted) {
      if (success) {
        await _loadReminders();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Rappel $type envoyé avec succès')),
        );
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de l\'envoi du rappel')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rappels')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => _sendBulkReminders('sms'),
                            icon: const Icon(Icons.sms),
                            label: const Text('Envoyer SMS'),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _sendBulkReminders('voice'),
                            icon: const Icon(Icons.phone),
                            label: const Text('Envoyer Voix'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _reminders.isEmpty
                        ? const Center(child: Text('Aucun rappel'))
                        : ListView.builder(
                            itemCount: _reminders.length,
                            itemBuilder: (context, index) {
                              final reminder = _reminders[index];
                              return Card(
                                child: ListTile(
                                  leading: Icon(
                                    _getStatusIcon(reminder['status']),
                                    color: _getStatusColor(reminder['status']),
                                  ),
                                  title: Text(reminder['patient_name'] ?? 'Patient inconnu'),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Type: ${reminder['type']}'),
                                      Text('Statut: ${reminder['status']}'),
                                      Text('Date: ${reminder['scheduled_date']}'),
                                    ],
                                  ),
                                  trailing: PopupMenuButton<String>(
                                    onSelected: (value) {
                                      _sendReminder(reminder['id'], value);
                                    },
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                        value: 'sms',
                                        child: Text('Envoyer SMS'),
                                      ),
                                      const PopupMenuItem(
                                        value: 'voice',
                                        child: Text('Envoyer Voix'),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _sendBulkReminders(String type) async {
    setState(() => _isLoading = true);
    final success = await _reminderService.sendBulkReminders(type);
    
    if (mounted) {
      if (success) {
        await _loadReminders();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Rappels $type envoyés en masse')),
        );
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de l\'envoi en masse')),
        );
      }
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status) {
      case 'sent':
        return Icons.check_circle;
      case 'failed':
        return Icons.error;
      case 'pending':
        return Icons.schedule;
      default:
        return Icons.help;
    }
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'sent':
        return Colors.green;
      case 'failed':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}