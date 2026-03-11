import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/elder.dart';
import '../services/elder_service.dart';
import '../widgets/common_widgets.dart';

class ElderListScreen extends StatefulWidget {
  const ElderListScreen({super.key});

  @override
  State<ElderListScreen> createState() => _ElderListScreenState();
}

class _ElderListScreenState extends State<ElderListScreen> {
  final ElderService _elderService = ElderService();
  List<Elder> _elders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadElders();
  }

  Future<void> loadElders() async {
    setState(() => _isLoading = true);
    final elders = await _elderService.getElders();
    if (mounted) {
      setState(() {
        _elders = elders;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Adultos Mayores', style: TextStyle(fontSize: 24)),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 28),
            onPressed: loadElders,
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Cargando adultos mayores...')
          : _elders.isEmpty
              ? EmptyState(
                  icon: Icons.people,
                  title: 'No hay adultos mayores',
                  subtitle: 'Agrega tu primer adulto mayor para comenzar',
                  actionLabel: 'Agregar Adulto Mayor',
                  onAction: () => context.push('/elder/add'),
                )
              : RefreshIndicator(
                  onRefresh: loadElders,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    itemCount: _elders.length,
                    itemBuilder: (context, index) {
                      final elder = _elders[index];
                      return ElderCard(
                        name: elder.name,
                        age: elder.age,
                        condition: elder.condition,
                        photoUrl: elder.photoUrl,
                        onTap: () => context.push('/elder/${elder.id}'),
                        onEdit: () => context.push('/elder/${elder.id}/edit'),
                        onDelete: () => _confirmDelete(elder),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/elder/add'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, size: 28),
        label: const Text('Agregar', style: TextStyle(fontSize: 16)),
      ),
    );
  }

  Future<void> _confirmDelete(Elder elder) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar adulto mayor?'),
        content: Text('¿Estás seguro de eliminar a ${elder.name}? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await _elderService.deleteElder(elder.id);
      if (success) {
        loadElders();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Adulto mayor eliminado')),
          );
        }
      }
    }
  }
}
