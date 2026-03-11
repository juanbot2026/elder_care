import '../api/api_client.dart';
import '../models/elder.dart';

class ElderService {
  final ApiClient _apiClient = ApiClient();

  Future<List<Elder>> getElders() async {
    try {
      final response = await _apiClient.get('/elders');
      if (response.statusCode == 200) {
        final List<dynamic> eldersJson = response.data['elders'] ?? [];
        return eldersJson.map((json) => Elder.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Elder?> getElder(int id) async {
    try {
      final response = await _apiClient.get('/elders/$id');
      if (response.statusCode == 200) {
        return Elder.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Elder?> createElder(Map<String, dynamic> elderData) async {
    try {
      final response = await _apiClient.post('/elders', data: elderData);
      if (response.statusCode == 201) {
        return Elder.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Elder?> updateElder(int id, Map<String, dynamic> elderData) async {
    try {
      final response = await _apiClient.put('/elders/$id', data: elderData);
      if (response.statusCode == 200) {
        return Elder.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> deleteElder(int id) async {
    try {
      final response = await _apiClient.delete('/elders/$id');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
