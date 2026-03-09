import 'package:url_launcher/url_launcher.dart';
import '../api/api_client.dart';

class ContactService {
  final ApiClient _apiClient = ApiClient();

  Future<List<Map<String, dynamic>>> getContacts() async {
    try {
      final response = await _apiClient.get('/contacts');
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data['contacts']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> getContact(int id) async {
    try {
      final response = await _apiClient.get('/contacts/$id');
      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> createContact(Map<String, dynamic> contact) async {
    try {
      final response = await _apiClient.post('/contacts', data: contact);
      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateContact(int id, Map<String, dynamic> contact) async {
    try {
      final response = await _apiClient.put('/contacts/$id', data: contact);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteContact(int id) async {
    try {
      final response = await _apiClient.delete('/contacts/$id');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> callEmergencyNumber(String number) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: number);
    try {
      return await launchUrl(phoneUri);
    } catch (e) {
      return false;
    }
  }

  Future<bool> callContact(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      return await launchUrl(phoneUri);
    } catch (e) {
      return false;
    }
  }
}
