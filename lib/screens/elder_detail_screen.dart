import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/elder.dart';
import '../services/elder_service.dart';
import '../services/medication_service.dart';
import '../services/appointment_service.dart';
import '../widgets/common_widgets.dart';

class ElderDetailScreen extends StatefulWidget {
  final int elderId;

  const ElderDetailScreen({super.key, required this.elderId});

  @override
  State<ElderDetailScreen> createState() => _ElderDetailScreenState();
}

class _ElderDetailScreenState extends State<ElderDetailScreen> {
  final ElderService _elderService = ElderService();
  final MedicationService _medicationService = MedicationService();
  final AppointmentService _appointmentService = AppointmentService();
  
  Elder? _elder;
  List<Map<String, dynamic>> _medications = [];
  List<Map<String, dynamic>> _appointments = [];
  bool _isLoading = true;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() => _isLoading = true);
    
    final elder = await _elderService.getElder(widget.elderId);
    final medications = await _medicationService.getMedications();
    final appointments = await _appointmentService.getAppointments();
    
    if (mounted) {
      setState(() {
        _elder = elder;
        _medications = medications;
        _appointments = appointments;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cargando...')),
        body: const LoadingIndicator(message: 'Cargando información...'),
      );
    }

    if (_elder == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const EmptyState(
          icon: Icons.error_outline,
          title: 'No se encontró el adulto mayor',
        ),
      );
    }

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: Colors.deepOrange,
              foregroundColor: Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(_elder!.name, style: const TextStyle(fontSize: 20)),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.deepOrange.shade400, Colors.deepOrange.shade700],
                    ),
                  ),
                  child: Center(
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white,
                      backgroundImage: _elder!.photoUrl != null 
                          ? NetworkImage(_elder!.photoUrl!) 
                          : null,
                      child: _elder!.photoUrl == null
                          ? Text(
                              _elder!.name[0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepOrange,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit, size: 28),
                  onPressed: () => context.push('/elder/${widget.elderId}/edit'),
                ),
              ],
            ),
          ];
        },
        body: Column(
          children: [
            // Info cards
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _buildInfoCard(Icons.cake, '${_elder!.age} años', 'Edad'),
                  const SizedBox(width: 12),
                  _buildInfoCard(Icons.bloodtype, _elder!.bloodType ?? 'N/A', 'Tipo sangre'),
                  const SizedBox(width: 12),
                  _buildInfoCard(Icons.medical_services, _elder!.condition ?? 'Sin info', 'Condición'),
                ],
              ),
            ),
            // Tabs
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _buildTab('Medicamentos', 0),
                  _buildTab('Citas', 1),
                  _buildTab('Contacto', 2),
                ],
              ),
            ),
            // Tab content
            Expanded(
              child: IndexedStack(
                index: _currentIndex,
                children: [
                  _buildMedicationsTab(),
                  _buildAppointmentsTab(),
                  _buildContactsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_currentIndex == 0) {
            context.push('/elder/${widget.elderId}/medication/add');
          } else if (_currentIndex == 1) {
            context.push('/elder/${widget.elderId}/appointment/add');
          }
        },
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String value, String label) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: Colors.deepOrange, size: 28),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.deepOrange : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade600,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMedicationsTab() {
    if (_medications.isEmpty) {
      return const EmptyState(
        icon: Icons.medication,
        title: 'No hay medicamentos',
        subtitle: 'Agrega los medicamentos del adulto mayor',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _medications.length,
      itemBuilder: (context, index) {
        final med = _medications[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue.shade100,
              child: const Icon(Icons.medication, color: Colors.blue),
            ),
            title: Text(med['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Dosis: ${med['dosage'] ?? ''}'),
            trailing: StatusChip(
              label: med['taken'] == true ? 'Tomado' : 'Pendiente',
              color: med['taken'] == true ? Colors.green : Colors.orange,
            ),
            onTap: () => context.push('/medication/${med['id']}'),
          ),
        );
      },
    );
  }

  Widget _buildAppointmentsTab() {
    if (_appointments.isEmpty) {
      return const EmptyState(
        icon: Icons.calendar_today,
        title: 'No hay citas',
        subtitle: 'Agenda una cita médica',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _appointments.length,
      itemBuilder: (context, index) {
        final apt = _appointments[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.purple.shade100,
              child: const Icon(Icons.calendar_month, color: Colors.purple),
            ),
            title: Text(apt['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${apt['date'] ?? ''} - ${apt['time'] ?? ''}'),
            trailing: StatusChip(
              label: apt['completed'] == true ? 'Completada' : 'Pendiente',
              color: apt['completed'] == true ? Colors.green : Colors.blue,
            ),
          ),
        );
      },
    );
  }

  Widget _buildContactsTab() {
    if (_elder!.emergencyContacts.isEmpty) {
      return const EmptyState(
        icon: Icons.contact_phone,
        title: 'Sin contactos de emergencia',
        subtitle: 'Agrega un contacto de emergencia',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _elder!.emergencyContacts.length,
      itemBuilder: (context, index) {
        final contact = _elder!.emergencyContacts[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.green.shade100,
              child: const Icon(Icons.person, color: Colors.green),
            ),
            title: Text(contact.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${contact.relationship ?? ''} - ${contact.phone}'),
            trailing: IconButton(
              icon: const Icon(Icons.phone, color: Colors.green),
              onPressed: () {
                // Make phone call
              },
            ),
          ),
        );
      },
    );
  }
}
