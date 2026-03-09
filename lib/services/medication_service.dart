import '../api/api_client.dart';

class MedicationService {
  final ApiClient _apiClient = ApiClient();

  Future<List<Map<String, dynamic>>> getMedications() async {
    try {
      final response = await _apiClient.get('/medications');
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data['medications']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> getMedication(int id) async {
    try {
      final response = await _apiClient.get('/medications/$id');
      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> createMedication(Map<String, dynamic> medication) async {
    try {
      final response = await _apiClient.post('/medications', data: medication);
      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateMedication(int id, Map<String, dynamic> medication) async {
    try {
      final response = await _apiClient.put('/medications/$id', data: medication);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteMedication(int id) async {
    try {
      final response = await _apiClient.delete('/medications/$id');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getReminders() async {
    try {
      final response = await _apiClient.get('/medications/reminders');
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data['reminders']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> markMedicationTaken(int id) async {
    try {
      final response = await _apiClient.post('/medications/$id/taken');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
