import 'package:flutter/material.dart';
import '../services/medication_service.dart';

class MedicationFormScreen extends StatefulWidget {
  final Map<String, dynamic>? medication;

  const MedicationFormScreen({super.key, this.medication});

  @override
  State<MedicationFormScreen> createState() => _MedicationFormScreenState();
}

class _MedicationFormScreenState extends State<MedicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final MedicationService _medicationService = MedicationService();

  late TextEditingController _nameController;
  late TextEditingController _dosageController;
  late TextEditingController _instructionsController;
  String _frequency = 'Diario';
  List<String> _selectedDays = [];
  TimeOfDay _reminderTime = const TimeOfDay(hour: 8, minute: 0);

  bool get isEditing => widget.medication != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.medication?['name'] ?? '');
    _dosageController = TextEditingController(text: widget.medication?['dosage'] ?? '');
    _instructionsController = TextEditingController(text: widget.medication?['instructions'] ?? '');
    _frequency = widget.medication?['frequency'] ?? 'Diario';
    _selectedDays = List<String>.from(widget.medication?['days'] ?? []);
    final timeParts = (widget.medication?['time'] ?? '08:00').split(':');
    _reminderTime = TimeOfDay(
      hour: int.tryParse(timeParts[0]) ?? 8,
      minute: int.tryParse(timeParts[1]) ?? 0,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
    }
  }

  Future<void> _saveMedication() async {
    if (!_formKey.currentState!.validate()) return;

    final medication = {
      'name': _nameController.text,
      'dosage': _dosageController.text,
      'instructions': _instructionsController.text,
      'frequency': _frequency,
      'days': _selectedDays,
      'time': '${_reminderTime.hour.toString().padLeft(2, '0')}:${_reminderTime.minute.toString().padLeft(2, '0')}',
    };

    bool success;
    if (isEditing) {
      success = await _medicationService.updateMedication(
        widget.medication!['id'],
        medication,
      );
    } else {
      success = await _medicationService.createMedication(medication);
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing ? 'Medicamento actualizado' : 'Medicamento agregado',
            style: const TextStyle(fontSize: 18),
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _deleteMedication() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar medicamento?', style: TextStyle(fontSize: 22)),
        content: const Text(
          'Esta acción no se puede deshacer.',
          style: TextStyle(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar', style: TextStyle(fontSize: 18)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await _medicationService.deleteMedication(widget.medication!['id']);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medicamento eliminado', style: TextStyle(fontSize: 18)),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Editar Medicamento' : 'Nuevo Medicamento',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: isEditing
            ? [
                IconButton(
                  icon: const Icon(Icons.delete, size: 28),
                  onPressed: _deleteMedication,
                ),
              ]
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel('Nombre del medicamento'),
              TextFormField(
                controller: _nameController,
                style: const TextStyle(fontSize: 20),
                decoration: _inputDecoration('Ej: Aspirina'),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Ingrese el nombre' : null,
              ),
              const SizedBox(height: 24),
              _buildLabel('Dosis'),
              TextFormField(
                controller: _dosageController,
                style: const TextStyle(fontSize: 20),
                decoration: _inputDecoration('Ej: 1 comprimido'),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Ingrese la dosis' : null,
              ),
              const SizedBox(height: 24),
              _buildLabel('Frecuencia'),
              _buildFrequencySelector(),
              const SizedBox(height: 24),
              _buildLabel('Horario'),
              _buildTimeSelector(),
              const SizedBox(height: 24),
              _buildLabel('Instrucciones (opcional)'),
              TextFormField(
                controller: _instructionsController,
                style: const TextStyle(fontSize: 20),
                decoration: _inputDecoration('Ej: Tomar con comida'),
                maxLines: 3,
              ),
              const SizedBox(height: 40),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 18, color: Colors.grey),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.all(20),
    );
  }

  Widget _buildFrequencySelector() {
    final frequencies = ['Diario', 'Semanal', 'Mensual'];
    return Wrap(
      spacing: 12,
      children: frequencies.map((freq) {
        final isSelected = _frequency == freq;
        return ChoiceChip(
          label: Text(
            freq,
            style: TextStyle(
              fontSize: 18,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          selected: isSelected,
          selectedColor: Colors.deepOrange,
          backgroundColor: Colors.grey.shade200,
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
          ),
          onSelected: (selected) {
            if (selected) setState(() => _frequency = freq);
          },
        );
      }).toList(),
    );
  }

  Widget _buildTimeSelector() {
    return InkWell(
      onTap: _selectTime,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time, size: 28, color: Colors.deepOrange),
            const SizedBox(width: 16),
            Text(
              _reminderTime.format(context),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            const Icon(Icons.edit, size: 24, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: _saveMedication,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepOrange,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          isEditing ? 'Guardar Cambios' : 'Agregar Medicamento',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
