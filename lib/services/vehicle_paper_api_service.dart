import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

class VehiclePaperApiService {
  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();
  static const String apiBaseUrl = 'https://fixirec.com/fixiapp/api';
  static const String storageBaseUrl =
      'https://fixirec.com/fixiapp/storage/app/public';

  VehiclePaperApiService() {
    _initializeDio();
  }

  Future<void> _initializeDio() async {
    final token = await _storage.read(key: 'token');
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
      _dio.options.headers['Accept'] = 'application/json';
      _dio.options.headers['Content-Type'] = 'application/json';
    }
  }

  String _constructImageUrl(String? relativePath) {
    if (relativePath == null || relativePath.isEmpty) {
      return '';
    }
    final cleanPath =
        relativePath.startsWith('/') ? relativePath.substring(1) : relativePath;
    return '$storageBaseUrl/$cleanPath';
  }

  Future<Map<String, dynamic>> getVehiclePapers(String vehicleId) async {
    try {
      // Ensure token is set before making the request
      await _initializeDio();

      print('Fetching papers for vehicle: $vehicleId');
      var response = await _dio.get('$apiBaseUrl/voitures/$vehicleId/papiers');
      print('Papers response: ${response.data}');

      // Check if response is HTML (indicating auth issue)
      if (response.data is String &&
          response.data.toString().contains('<!DOCTYPE html>')) {
        print('Received HTML response, attempting to refresh token and retry');
        // Wait a moment and retry once with fresh token
        await Future.delayed(const Duration(seconds: 1));
        await _initializeDio();
        final retryResponse =
            await _dio.get('$apiBaseUrl/voitures/$vehicleId/papiers');
        if (retryResponse.data is String &&
            retryResponse.data.toString().contains('<!DOCTYPE html>')) {
          return {
            'success': false,
            'message': 'Session expirée, veuillez vous reconnecter',
          };
        }
        response = retryResponse;
      }

      // Direct check for the expected data structure
      if (response.data is Map<String, dynamic> &&
          response.data['status'] == 'success' &&
          response.data['papiers'] != null) {
        // Get the papers data from the paginated response
        final papiers = response.data['papiers'];
        if (papiers is Map<String, dynamic> && papiers['data'] != null) {
          return {
            'success': true,
            'papers': papiers['data'],
          };
        }
      }

      // If we get here, something went wrong
      print('Unexpected response structure: ${response.data}');
      return {
        'success': false,
        'message':
            response.data['message'] ?? 'Erreur lors du chargement des papiers',
      };
    } catch (e) {
      print('Error fetching vehicle papers: $e');
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur',
      };
    }
  }

  Future<Map<String, dynamic>> getVehiclePaper(
      String vehicleId, String paperId) async {
    try {
      print(
          'Fetching vehicle paper with ID: $paperId for vehicle ID: $vehicleId');

      // Try the correct endpoint
      final response =
          await _dio.get('$apiBaseUrl/voitures/$vehicleId/papiers/$paperId');

      if (response.statusCode == 404) {
        print('Endpoint not found, trying alternative');
        // Try alternative endpoint
        final altResponse =
            await _dio.get('$apiBaseUrl/voiture/$vehicleId/papiers/$paperId');
        if (altResponse.statusCode == 200 && altResponse.data != null) {
          return _processVehiclePaperResponse(altResponse.data);
        }
      } else if (response.statusCode == 200 && response.data != null) {
        return _processVehiclePaperResponse(response.data);
      }

      return {
        'success': false,
        'message': 'Papier non trouvé',
      };
    } catch (e) {
      print('Error type: ${e.runtimeType}');
      print('Error details: $e');
      if (e is DioException) {
        print('DioError type: ${e.type}');
        print('DioError message: ${e.message}');
        if (e.response?.data is String &&
            e.response!.data.toString().contains('<!DOCTYPE html>')) {
          print('Received HTML error page instead of JSON');
        } else {
          print('Response data: ${e.response?.data}');
        }
        print('Response status code: ${e.response?.statusCode}');
      }
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur',
      };
    }
  }

  Map<String, dynamic> _processVehiclePaperResponse(dynamic data) {
    try {
      if (data is String && data.contains('<!DOCTYPE html>')) {
        print('Received HTML instead of JSON data');
        return {
          'success': false,
          'message': 'Format de réponse invalide (HTML reçu)',
        };
      }
      print('Processing single paper response: ${jsonEncode(data)}');

      if (data is Map<String, dynamic>) {
        // Check for data wrapper
        if (data.containsKey('data')) {
          print('Found data wrapper in single paper');
          final paperData = data['data'];
          if (paperData is Map<String, dynamic>) {
            paperData['photo'] =
                _constructImageUrl(paperData['photo']?.toString());
          }
          return {
            'success': true,
            'paper': paperData,
          };
        }

        // Check for success status with papier
        if (data['status'] == 'success' && data['papier'] != null) {
          print('Found success status with papier');
          final paperData = data['papier'];
          if (paperData is Map<String, dynamic>) {
            paperData['photo'] =
                _constructImageUrl(paperData['photo']?.toString());
          }
          return {
            'success': true,
            'paper': paperData,
          };
        }

        // Check for direct paper object
        if (data['paper'] != null || data['papier'] != null) {
          print('Found direct paper object');
          final paperData = data['paper'] ?? data['papier'];
          if (paperData is Map<String, dynamic>) {
            paperData['photo'] =
                _constructImageUrl(paperData['photo']?.toString());
          }
          return {
            'success': true,
            'paper': paperData,
          };
        }

        // Check if the data itself is the paper
        if (!data.containsKey('status') && !data.containsKey('message')) {
          print('Treating data as direct paper object');
          if (data is Map<String, dynamic>) {
            data['photo'] = _constructImageUrl(data['photo']?.toString());
          }
          return {
            'success': true,
            'paper': data,
          };
        }

        if (data['message'] != null) {
          print('Found error message in single paper: ${data['message']}');
          return {
            'success': false,
            'message': data['message'],
          };
        }
      }

      print('Invalid single paper response format');
      return {
        'success': false,
        'message': 'Format de réponse invalide',
      };
    } catch (e) {
      print('Error processing single paper response: $e');
      print('Response data was: $data');
      return {
        'success': false,
        'message': 'Erreur lors du traitement des données',
      };
    }
  }

  Future<List<Map<String, dynamic>>> getPaperTypes() async {
    try {
      print('Fetching paper types');
      final response = await _dio.get('$apiBaseUrl/data/typePapierV');
      print('Paper types response: ${response.data}');

      if (response.statusCode == 200 && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      print('Error fetching paper types: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> createVehiclePaper(
      String vehicleId, Map<String, dynamic> paperData) async {
    try {
      await _initializeDio();

      // Create form data
      final formData = FormData();

      // Add text fields
      formData.fields.addAll([
        MapEntry('type', paperData['type']),
        MapEntry('date_debut', paperData['date_debut']),
        MapEntry('date_fin', paperData['date_fin']),
      ]);

      // Add notes if present
      if (paperData['notes'] != null) {
        formData.fields.add(MapEntry('note', paperData['notes']));
      }

      // Add photo if present
      if (paperData['photo'] != null) {
        formData.files.add(
          MapEntry(
            'photo',
            await MultipartFile.fromFile(
              paperData['photo'],
              filename: paperData['photo'].split('/').last,
            ),
          ),
        );
      }

      print('Creating vehicle paper with data: $paperData');
      var response = await _dio.post(
        '$apiBaseUrl/voitures/$vehicleId/papiers',
        data: formData,
      );
      print('Create paper response: ${response.data}');

      if (response.data is String &&
          response.data.toString().contains('<!DOCTYPE html>')) {
        print('Received HTML response, attempting to refresh token and retry');
        await Future.delayed(const Duration(seconds: 1));
        await _initializeDio();
        final retryResponse = await _dio.post(
          '$apiBaseUrl/voitures/$vehicleId/papiers',
          data: formData,
        );
        if (retryResponse.data is String &&
            retryResponse.data.toString().contains('<!DOCTYPE html>')) {
          return {
            'success': false,
            'message': 'Session expirée, veuillez vous reconnecter',
          };
        }
        response = retryResponse;
      }

      if (response.data['status'] == 'success') {
        return {
          'success': true,
          'data': response.data['papier'],
          'message': 'Papier ajouté avec succès',
        };
      }

      return {
        'success': false,
        'message':
            response.data['message'] ?? 'Erreur lors de l\'ajout du papier',
      };
    } catch (e) {
      print('Error creating vehicle paper: $e');
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur',
      };
    }
  }

  Future<Map<String, dynamic>> updateVehiclePaper(
      String vehicleId, String paperId, Map<String, dynamic> paperData) async {
    try {
      await _initializeDio();

      final formData = FormData.fromMap({
        'type': paperData['type'],
        'date_debut': paperData['date_debut'],
        'date_fin': paperData['date_fin'],
        'note': paperData['notes'],
      });

      if (paperData['photo'] != null) {
        formData.files.add(MapEntry(
          'photo',
          await MultipartFile.fromFile(paperData['photo']),
        ));
      }

      final response = await _dio.post(
        '$apiBaseUrl/voitures/$vehicleId/papiers/$paperId',
        data: formData,
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data['papier'],
          'message': 'Papier modifié avec succès',
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Erreur lors de la modification',
      };
    } catch (e) {
      print('Error updating vehicle paper: $e');
      return {
        'success': false,
        'message': 'Erreur lors de la modification: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> deleteVehiclePaper(
      String vehicleId, String paperId) async {
    try {
      await _initializeDio();

      final response = await _dio.delete(
        '$apiBaseUrl/voitures/$vehicleId/papiers/$paperId',
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Document supprimé avec succès',
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Erreur lors de la suppression',
      };
    } catch (e) {
      print('Error deleting vehicle paper: $e');
      return {
        'success': false,
        'message': 'Erreur lors de la suppression: ${e.toString()}',
      };
    }
  }
}
