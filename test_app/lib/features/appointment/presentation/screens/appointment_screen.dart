import 'package:flutter/material.dart';
import '../../../../core/services/appointment_service.dart';

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key});

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  final AppointmentService _appointmentService = AppointmentService();
  List<Map<String, dynamic>> _appointments = [];
  bool _isLoading = false;

  final _patientController = TextEditingController();
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    setState(() => _isLoading = true);
    final appointments = await _appointmentService.getAppointments();
    setState(() {
      _appointments = appointments;
      _isLoading = false;
    });
  }

  Future<void> _addAppointment() async {
    if (_patientController.text.isNotEmpty && _selectedDate != null) {
      setState(() => _isLoading = true);
      final success = await _appointmentService.createAppointment(
        _patientController.text,
        _selectedDate!,
      );
      
      if (mounted) {
        if (success) {
          _patientController.clear();
          _selectedDate = null;
          await _loadAppointments();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Rendez-vous ajouté avec succès')),
          );
        } else {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Erreur lors de l\'ajout du rendez-vous')),
          );
        }
      }
    }
  }

  Future<void> _removeAppointment(int appointmentId, int index) async {
    setState(() => _isLoading = true);
    final success = await _appointmentService.deleteAppointment(appointmentId);
    
    if (mounted) {
      if (success) {
        await _loadAppointments();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rendez-vous supprimé avec succès')),
        );
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de la suppression')),
        );
      }
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rendez-vous')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _patientController,
                    decoration: const InputDecoration(labelText: 'Nom du patient'),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _pickDate(context),
                  child: Text(_selectedDate == null ? 'Choisir date' : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addAppointment,
                  child: const Text('Ajouter'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _appointments.isEmpty
                      ? const Center(child: Text('Aucun rendez-vous'))
                      : ListView.builder(
                          itemCount: _appointments.length,
                          itemBuilder: (context, index) {
                            final appt = _appointments[index];
                            final date = DateTime.parse(appt['appointment_date'] ?? appt['date']?.toString() ?? DateTime.now().toString());
                            return Card(
                              child: ListTile(
                                title: Text(appt['patient_name'] ?? appt['patient'] ?? 'Patient inconnu'),
                                subtitle: Text('Date: ${date.day}/${date.month}/${date.year}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => _removeAppointment(appt['id'] ?? index, index),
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
}
