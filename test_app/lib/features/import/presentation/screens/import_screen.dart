import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/services/import_service.dart';

class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  final ImportService _importService = ImportService();
  String? _selectedFilePath;
  bool _isLoading = false;
  List<Map<String, dynamic>> _previewData = [];
  Map<String, String> _columnMapping = {};

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'xlsx'],
    );

    if (result != null) {
      setState(() {
        _selectedFilePath = result.files.single.path;
      });
      await _previewFile();
    }
  }

  Future<void> _previewFile() async {
    if (_selectedFilePath == null) return;

    setState(() => _isLoading = true);
    final preview = await _importService.previewFile(_selectedFilePath!);
    setState(() {
      _previewData = preview;
      _isLoading = false;
    });
  }

  Future<void> _importData() async {
    if (_selectedFilePath == null) return;

    setState(() => _isLoading = true);
    final success = await _importService.importFile(_selectedFilePath!, _columnMapping);
    
    setState(() => _isLoading = false);
    
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Données importées avec succès')),
        );
        setState(() {
          _selectedFilePath = null;
          _previewData = [];
          _columnMapping = {};
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de l\'importation')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Importation de données')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sélectionner un fichier',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _pickFile,
                          icon: const Icon(Icons.file_upload),
                          label: const Text('Choisir fichier CSV/Excel'),
                        ),
                        const SizedBox(width: 16),
                        if (_selectedFilePath != null)
                          Expanded(
                            child: Text(
                              'Fichier: ${_selectedFilePath!.split('/').last}',
                              style: const TextStyle(fontStyle: FontStyle.italic),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_previewData.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mapping des colonnes',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      ...((_previewData.isNotEmpty ? _previewData.first.keys : <String>[])
                          .map((column) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4.0),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Text(column),
                                    ),
                                    const Icon(Icons.arrow_forward),
                                    Expanded(
                                      flex: 2,
                                      child: DropdownButton<String>(
                                        value: _columnMapping[column],
                                        hint: const Text('Choisir champ'),
                                        items: const [
                                          DropdownMenuItem(value: 'patient_name', child: Text('Nom patient')),
                                          DropdownMenuItem(value: 'phone', child: Text('Téléphone')),
                                          DropdownMenuItem(value: 'appointment_date', child: Text('Date RDV')),
                                          DropdownMenuItem(value: 'vaccine_type', child: Text('Type vaccin')),
                                        ],
                                        onChanged: (value) {
                                          setState(() {
                                            if (value != null) {
                                              _columnMapping[column] = value;
                                            }
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              )))
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Aperçu des données',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          itemCount: _previewData.take(5).length,
                          itemBuilder: (context, index) {
                            final row = _previewData[index];
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: row.entries
                                      .map((entry) => Text('${entry.key}: ${entry.value}'))
                                      .toList(),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton.icon(
                        onPressed: _importData,
                        icon: const Icon(Icons.cloud_upload),
                        label: const Text('Importer les données'),
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}