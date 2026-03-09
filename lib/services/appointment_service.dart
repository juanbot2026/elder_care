import '../api/api_client.dart';

class AppointmentService {
  final ApiClient _apiClient = ApiClient();

  Future<List<Map<String, dynamic>>> getAppointments() async {
    try {
      final response = await _apiClient.get('/appointments');
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data['appointments']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> getAppointment(int id) async {
    try {
      final response = await _apiClient.get('/appointments/$id');
      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getUpcomingAppointments() async {
    try {
      final response = await _apiClient.get('/appointments/upcoming');
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data['appointments']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> createAppointment(Map<String, dynamic> appointment) async {
    try {
      final response = await _apiClient.post('/appointments', data: appointment);
      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateAppointment(int id, Map<String, dynamic> appointment) async {
    try {
      final response = await _apiClient.put('/appointments/$id', data: appointment);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteAppointment(int id) async {
    try {
      final response = await _apiClient.delete('/appointments/$id');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> cancelAppointment(int id) async {
    try {
      final response = await _apiClient.post('/appointments/$id/cancel');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
