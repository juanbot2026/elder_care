import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/elder.dart';
import '../services/elder_service.dart';
import '../widgets/common_widgets.dart';

class ElderFormScreen extends StatefulWidget {
  final int? elderId;

  const ElderFormScreen({super.key, this.elderId});

  @override
  State<ElderFormScreen> createState() => _ElderFormScreenState();
}

class _ElderFormScreenState extends State<ElderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ElderService _elderService = ElderService();
  
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _conditionController = TextEditingController();
  final _notesController = TextEditingController();
  final _photoUrlController = TextEditingController();
  
  String? _selectedBloodType;
  DateTime? _birthDate;
  bool _isLoading = false;
  bool _isSaving = false;
  Elder? _existingElder;

  final List<String> _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  bool get isEditing => widget.elderId != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      loadElder();
    }
  }

  Future<void> loadElder() async {
    setState(() => _isLoading = true);
    final elder = await _elderService.getElder(widget.elderId!);
    if (elder != null && mounted) {
      setState(() {
        _existingElder = elder;
        _nameController.text = elder.name;
        _ageController.text = elder.age.toString();
        _conditionController.text = elder.condition ?? '';
        _notesController.text = elder.notes ?? '';
        _photoUrlController.text = elder.photoUrl ?? '';
        _selectedBloodType = elder.bloodType;
        _birthDate = elder.birthDate;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _conditionController.dispose();
    _notesController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Adulto Mayor' : 'Agregar Adulto Mayor'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const LoadingIndicator()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Foto
                    Center(
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.grey.shade200,
                            backgroundImage: _photoUrlController.text.isNotEmpty
                                ? NetworkImage(_photoUrlController.text)
                                : null,
                            child: _photoUrlController.text.isEmpty
                                ? const Icon(Icons.person, size: 60, color: Colors.grey)
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.deepOrange,
                              child: IconButton(
                                icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                                onPressed: _showPhotoOptions,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Nombre
                    LargeTextField(
                      label: 'Nombre completo *',
                      hint: 'Ingresa el nombre',
                      controller: _nameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'El nombre es requerido';
                        }
                        return null;
                      },
                    ),
                    
                    // Edad
                    LargeTextField(
                      label: 'Edad *',
                      hint: 'Ingresa la edad',
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'La edad es requerida';
                        }
                        final age = int.tryParse(value);
                        if (age == null || age < 1 || age > 150) {
                          return 'Ingresa una edad válida';
                        }
                        return null;
                      },
                    ),
                    
                    // Fecha de nacimiento
                    LargeTextField(
                      label: 'Fecha de nacimiento',
                      hint: 'Selecciona la fecha',
                      controller: TextEditingController(
                        text: _birthDate != null
                            ? '${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}'
                            : '',
                      ),
                      keyboardType: TextInputType.none,
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _birthDate ?? DateTime(1950),
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) {
                          setState(() => _birthDate = date);
                        }
                      },
                    ),
                    
                    // Tipo de sangre
                    const Text('Tipo de sangre', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _bloodTypes.map((type) {
                        final isSelected = _selectedBloodType == type;
                        return ChoiceChip(
                          label: Text(type),
                          selected: isSelected,
                          selectedColor: Colors.deepOrange.shade200,
                          onSelected: (selected) {
                            setState(() => _selectedBloodType = selected ? type : null);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    
                    // Condición médica
                    LargeTextField(
                      label: 'Condición médica',
                      hint: 'Ej: Diabetes, Hipertensión',
                      controller: _conditionController,
                    ),
                    
                    // Notas
                    LargeTextField(
                      label: 'Notas adicionales',
                      hint: 'Información relevante',
                      controller: _notesController,
                      maxLines: 3,
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Botón guardar
                    PrimaryButton(
                      label: isEditing ? 'Guardar cambios' : 'Crear Adulto Mayor',
                      onPressed: _saveElder,
                      isLoading: _isSaving,
                      icon: Icons.save,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('Ingresar URL de imagen'),
              onTap: () {
                Navigator.pop(context);
                _showUrlDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Elegir de galería'),
              onTap: () {
                Navigator.pop(context);
                // Implementar selección de galería
              },
            ),
            if (_photoUrlController.text.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Eliminar foto', style: TextStyle(color: Colors.red)),
                onTap: () {
                  setState(() => _photoUrlController.clear());
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showUrlDialog() {
    final controller = TextEditingController(text: _photoUrlController.text);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('URL de imagen'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'https://ejemplo.com/imagen.jpg',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              setState(() => _photoUrlController.text = controller.text);
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveElder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final elderData = {
      'name': _nameController.text.trim(),
      'age': int.parse(_ageController.text),
      'condition': _conditionController.text.trim().isEmpty ? null : _conditionController.text.trim(),
      'notes': _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      'photo_url': _photoUrlController.text.trim().isEmpty ? null : _photoUrlController.text.trim(),
      'blood_type': _selectedBloodType,
      'birth_date': _birthDate?.toIso8601String(),
    };

    Elder? result;
    
    if (isEditing) {
      result = await _elderService.updateElder(widget.elderId!, elderData);
    } else {
      result = await _elderService.createElder(elderData);
    }

    setState(() => _isSaving = false);

    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? 'Adulto mayor actualizado' : 'Adulto mayor creado'),
        ),
      );
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al guardar. Intenta de nuevo.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
