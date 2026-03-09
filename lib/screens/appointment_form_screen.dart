import 'package:flutter/material.dart';
import '../services/appointment_service.dart';

class AppointmentFormScreen extends StatefulWidget {
  final Map<String, dynamic>? appointment;

  const AppointmentFormScreen({super.key, this.appointment});

  @override
  State<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final AppointmentService _appointmentService = AppointmentService();

  late TextEditingController _titleController;
  late TextEditingController _doctorController;
  late TextEditingController _locationController;
  late TextEditingController _notesController;

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);

  bool get isEditing => widget.appointment != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.appointment?['title'] ?? '');
    _doctorController = TextEditingController(text: widget.appointment?['doctor'] ?? '');
    _locationController = TextEditingController(text: widget.appointment?['location'] ?? '');
    _notesController = TextEditingController(text: widget.appointment?['notes'] ?? '');

    if (widget.appointment != null) {
      final dateStr = widget.appointment!['date'];
      if (dateStr != null) {
        try {
          _selectedDate = DateTime.parse(dateStr);
        } catch (e) {
          _selectedDate = DateTime.now().add(const Duration(days: 1));
        }
      }
      final timeStr = widget.appointment!['time'];
      if (timeStr != null) {
        final parts = timeStr.split(':');
        if (parts.length == 2) {
          _selectedTime = TimeOfDay(
            hour: int.tryParse(parts[0]) ?? 9,
            minute: int.tryParse(parts[1]) ?? 0,
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _doctorController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return '${date.day} de ${months[date.month - 1]} de ${date.year}';
  }

  Future<void> _saveAppointment() async {
    if (!_formKey.currentState!.validate()) return;

    final appointment = {
      'title': _titleController.text,
      'doctor': _doctorController.text,
      'location': _locationController.text,
      'notes': _notesController.text,
      'date': _selectedDate.toIso8601String().split('T')[0],
      'time': '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
    };

    bool success;
    if (isEditing) {
      success = await _appointmentService.updateAppointment(
        widget.appointment!['id'],
        appointment,
      );
    } else {
      success = await _appointmentService.createAppointment(appointment);
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing ? 'Cita actualizada' : 'Cita agendada',
            style: const TextStyle(fontSize: 18),
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _deleteAppointment() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar cita?', style: TextStyle(fontSize: 22)),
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
      final success = await _appointmentService.deleteAppointment(widget.appointment!['id']);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cita eliminada', style: TextStyle(fontSize: 18)),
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
          isEditing ? 'Editar Cita' : 'Nueva Cita',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: isEditing
            ? [
                IconButton(
                  icon: const Icon(Icons.delete, size: 28),
                  onPressed: _deleteAppointment,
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
              _buildLabel('Tipo de cita'),
              TextFormField(
                controller: _titleController,
                style: const TextStyle(fontSize: 20),
                decoration: _inputDecoration('Ej: Control médico, Dentista'),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Ingrese el tipo de cita' : null,
              ),
              const SizedBox(height: 24),
              _buildLabel('Doctor (opcional)'),
              TextFormField(
                controller: _doctorController,
                style: const TextStyle(fontSize: 20),
                decoration: _inputDecoration('Ej: Dr. Pérez'),
              ),
              const SizedBox(height: 24),
              _buildLabel('Fecha'),
              _buildDateSelector(),
              const SizedBox(height: 24),
              _buildLabel('Hora'),
              _buildTimeSelector(),
              const SizedBox(height: 24),
              _buildLabel('Ubicación (opcional)'),
              TextFormField(
                controller: _locationController,
                style: const TextStyle(fontSize: 20),
                decoration: _inputDecoration('Ej: Clínica Santa María'),
              ),
              const SizedBox(height: 24),
              _buildLabel('Notas (opcional)'),
              TextFormField(
                controller: _notesController,
                style: const TextStyle(fontSize: 20),
                decoration: _inputDecoration('Ej: Llevar exámenes previos'),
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

  Widget _buildDateSelector() {
    return InkWell(
      onTap: _selectDate,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, size: 28, color: Colors.blue),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                _formatDate(_selectedDate),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
            ),
            const Icon(Icons.edit, size: 24, color: Colors.grey),
          ],
        ),
      ),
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
            const Icon(Icons.access_time, size: 28, color: Colors.blue),
            const SizedBox(width: 16),
            Text(
              _selectedTime.format(context),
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
        onPressed: _saveAppointment,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          isEditing ? 'Guardar Cambios' : 'Agendar Cita',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
