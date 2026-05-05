import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/api_config.dart';

class VehicleApiService {
  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();
  static const String apiBaseUrl = 'https://fixirec.com/fixiapp/api';

  VehicleApiService() {
    _dio.options.baseUrl = apiBaseUrl;
    _dio.options.connectTimeout =
        Duration(milliseconds: ApiConfig.connectTimeout);
    _dio.options.receiveTimeout =
        Duration(milliseconds: ApiConfig.receiveTimeout);
    _dio.options.headers = Map.from(ApiConfig.defaultHeaders);
    _dio.options.validateStatus = (status) {
      return status! < 500;
    };

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
          print('Token found and added to request headers');
        } else {
          print('No token found in storage');
        }
        print('Making request to: ${options.uri}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('Response status: ${response.statusCode}');
        if (response.data is String &&
            response.data.toString().contains('<!DOCTYPE html>')) {
          print('Received HTML response instead of JSON');
          // If we get HTML response, treat it as an authentication error
          final error = DioException(
            requestOptions: response.requestOptions,
            response: Response(
              requestOptions: response.requestOptions,
              statusCode: 401,
              data: {'message': 'Session expired or invalid'},
            ),
            type: DioExceptionType.badResponse,
          );
          return handler.reject(error);
        }
        return handler.next(response);
      },
      onError: (DioException e, ErrorInterceptorHandler handler) async {
        print('API Error: ${e.message}');
        if (e.response?.data != null) {
          print('Error Response Data: ${e.response?.data}');
        }

        if (e.response?.statusCode == 401) {
          print('Unauthorized access - clearing token');
          await _storage.delete(key: 'token');
        }
        return handler.next(e);
      },
    ));
  }

  Future<Map<String, dynamic>> getVehicles() async {
    try {
      print('Fetching vehicles...');
      final response = await _dio.get('/voitures');
      print('Vehicles Response: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'success') {
          if (data['voitures'] != null) {
            // Extract the vehicles data and ensure proper type conversion
            final rawVehicles = data['voitures'] as List? ?? [];
            final processedVehicles = rawVehicles.map((vehicle) {
              // Convert all numeric fields to strings to prevent type mismatches
              String? photoUrl = vehicle['photo']?.toString();
              if (photoUrl != null && photoUrl.isNotEmpty) {
                // If the photo path is relative, make it absolute
                if (photoUrl.startsWith('/')) {
                  // Use the correct storage path
                  photoUrl =
                      'https://fixirec.com/fixiapp/storage/app/public${photoUrl}';
                  print('Constructed image URL: $photoUrl');
                }
              }
              return {
                'id': vehicle['id']?.toString() ?? '',
                'marque': vehicle['marque']?.toString() ?? '',
                'modele': vehicle['modele']?.toString() ?? '',
                'numero_immatriculation':
                    vehicle['numero_immatriculation']?.toString() ??
                        'Sans immatriculation',
                'photo': photoUrl,
                'date_de_première_mise_en_circulation':
                    vehicle['date_de_première_mise_en_circulation']?.toString(),
                'date_achat': vehicle['date_achat']?.toString(),
                'date_dedouanement':
                    vehicle['date_de_dédouanement']?.toString(),
                'kilometrage': vehicle['kilometrage']?.toString() ?? '0',
                'type_carburant': vehicle['type_carburant']?.toString(),
                'consommation_carburant':
                    vehicle['consommation_carburant']?.toString() ?? '0',
                'conducteur_id': vehicle['user_id']?.toString(),
              };
            }).toList();

            print('Processed vehicles data: $processedVehicles');

            return {
              'success': true,
              'vehicles': processedVehicles,
              'count': processedVehicles.length,
            };
          }
        }
      }

      return {
        'success': false,
        'message': 'Erreur lors de la récupération des véhicules',
        'vehicles': [],
        'count': 0,
      };
    } on DioException catch (e) {
      print('DioError fetching vehicles: $e');
      print('Response data: ${e.response?.data}');
      if (e.response?.statusCode == 401) {
        return {
          'success': false,
          'message': 'Session expirée. Veuillez vous reconnecter.',
          'needsReauth': true,
          'vehicles': [],
          'count': 0,
        };
      }
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur: ${e.message}',
        'vehicles': [],
        'count': 0,
      };
    } catch (e) {
      print('Error fetching vehicles: $e');
      return {
        'success': false,
        'message': 'Erreur inattendue: ${e.toString()}',
        'vehicles': [],
        'count': 0,
      };
    }
  }

  Future<Map<String, dynamic>> getVehicle(String id) async {
    try {
      final response = await _dio.get('/voitures/$id');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'success') {
          var vehicleData = data['voiture'];
          // Process the photo URL
          if (vehicleData != null && vehicleData['photo'] != null) {
            String photoUrl = vehicleData['photo'].toString();
            if (photoUrl.startsWith('/')) {
              // Use the correct storage path
              vehicleData['photo'] =
                  'https://fixirec.com/fixiapp/storage/app/public${photoUrl}';
            }
          }
          return {
            'success': true,
            'vehicle': vehicleData,
          };
        }
      }

      return {
        'success': false,
        'message': 'Véhicule non trouvé',
      };
    } catch (e) {
      print('Error fetching vehicle: $e');
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur',
      };
    }
  }

  Future<Map<String, dynamic>> addVehicle(
      Map<String, dynamic> vehicleData) async {
    try {
      // Extract immatriculation parts from the registration number
      final parts = vehicleData['numero_immatriculation'].toString().split('-');
      if (parts.length != 3) {
        return {
          'success': false,
          'message': 'Format d\'immatriculation invalide',
          'errors': {
            'numero_immatriculation': 'Le format doit être XXXXXX-X-XX'
          }
        };
      }

      // Create FormData instance
      final formData = FormData.fromMap({
        'part1': parts[0],
        'part2': parts[1],
        'part3': parts[2],
        'marque': vehicleData['marque'],
        'modele': vehicleData['modele'],
        'date_de_première_mise_en_circulation':
            vehicleData['date_de_première_mise_en_circulation'],
        'date_achat': vehicleData['date_achat'],
        'date_de_dédouanement': vehicleData['date_dedouanement'],
      });

      // Handle photo if present
      if (vehicleData['photo'] != null) {
        formData.files.add(MapEntry(
          'photo',
          await MultipartFile.fromFile(
            vehicleData['photo'],
            filename: vehicleData['photo'].split('/').last,
          ),
        ));
      }

      final response = await _dio.post(
        '/voitures',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 201) {
        final data = response.data;
        if (data['status'] == 'success') {
          return {
            'success': true,
            'vehicle': data['voiture'],
            'message': 'Véhicule ajouté avec succès',
          };
        }
      }

      // Handle validation errors
      if (response.statusCode == 422) {
        return {
          'success': false,
          'message': 'Erreur de validation',
          'errors': response.data['errors'],
        };
      }

      return {
        'success': false,
        'message': 'Erreur lors de l\'ajout du véhicule',
      };
    } catch (e) {
      print('Error adding vehicle: $e');
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur',
      };
    }
  }

  Future<Map<String, dynamic>> updateVehicle(
      String id, Map<String, dynamic> vehicleData) async {
    try {
      print('Updating vehicle with ID: $id');
      print('Vehicle data: $vehicleData');

      // Create FormData instance with required fields
      final formData = FormData();

      // Add registration number parts with the exact field names from Laravel
      formData.fields.addAll([
        MapEntry('part1', vehicleData['part1'].toString()),
        MapEntry('part2', vehicleData['part2'].toString()),
        MapEntry('part3', vehicleData['part3'].toString()),
        MapEntry('marque', vehicleData['marque'].toString()),
        MapEntry('modele', vehicleData['modele'].toString()),
        // Add _method field to force PUT method
        MapEntry('_method', 'PUT'),
      ]);

      // Add optional dates if they are set
      if (vehicleData['date_de_première_mise_en_circulation'] != null) {
        formData.fields.add(MapEntry(
          'date_de_première_mise_en_circulation',
          vehicleData['date_de_première_mise_en_circulation'].toString(),
        ));
      }

      if (vehicleData['date_achat'] != null) {
        formData.fields.add(MapEntry(
          'date_achat',
          vehicleData['date_achat'].toString(),
        ));
      }

      if (vehicleData['date_de_dédouanement'] != null) {
        formData.fields.add(MapEntry(
          'date_de_dédouanement',
          vehicleData['date_de_dédouanement'].toString(),
        ));
      }

      // Handle photo if present and it's a new file (not a URL)
      if (vehicleData['photo'] != null &&
          !vehicleData['photo'].toString().startsWith('http')) {
        formData.files.add(MapEntry(
          'photo',
          await MultipartFile.fromFile(
            vehicleData['photo'],
            filename: vehicleData['photo'].split('/').last,
          ),
        ));
      }

      print('Sending form data: ${formData.fields}');
      if (formData.files.isNotEmpty) {
        print('Files to upload: ${formData.files.length}');
      }

      // Use POST with _method=PUT for proper file upload handling
      final response = await _dio.post(
        '/voitures/$id/update',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
            'Accept': 'application/json',
          },
        ),
      );

      print('Update response status: ${response.statusCode}');
      print('Update response data: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'success') {
          return {
            'success': true,
            'vehicle': data['voiture'],
            'message': 'Véhicule mis à jour avec succès',
          };
        }
      }

      // Handle validation errors from server
      if (response.statusCode == 422) {
        print('Validation errors from server: ${response.data}');
        return {
          'success': false,
          'message': response.data['message'] ?? 'Erreur de validation',
          'errors': response.data['errors'] ?? {},
        };
      }

      // Handle not found error
      if (response.statusCode == 404) {
        return {
          'success': false,
          'message': 'Voiture introuvable ou non autorisée',
        };
      }

      return {
        'success': false,
        'message': 'Erreur lors de la mise à jour du véhicule',
      };
    } catch (e) {
      print('Error updating vehicle: $e');
      if (e is DioException) {
        print('DioError response: ${e.response?.data}');
        if (e.response?.statusCode == 401) {
          return {
            'success': false,
            'message': 'Session expirée. Veuillez vous reconnecter.',
            'needsReauth': true,
          };
        }
      }
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur',
      };
    }
  }

  Future<Map<String, dynamic>> deleteVehicle(String id) async {
    try {
      // Create FormData with _method=DELETE for method spoofing
      final formData = FormData.fromMap({
        '_method': 'DELETE',
      });

      // Use POST with _method=DELETE for proper method spoofing
      final response = await _dio.post(
        '/voitures/$id/delete',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'success') {
          return {
            'success': true,
            'message': 'Véhicule supprimé avec succès',
          };
        }
      }

      // Handle not found error
      if (response.statusCode == 404) {
        return {
          'success': false,
          'message': 'Voiture non trouvée ou non autorisée',
        };
      }

      return {
        'success': false,
        'message': 'Erreur lors de la suppression du véhicule',
      };
    } catch (e) {
      print('Error deleting vehicle: $e');
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur',
      };
    }
  }

  Future<Map<String, dynamic>> getBrandsAndModels() async {
    try {
      final response = await _dio.get('$apiBaseUrl/data/marque');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;

        // Transform the data into a more usable format
        final Map<String, List<String>> carModels = {};
        final List<String> brands = [];

        for (var brand in data) {
          final String brandName = brand['marque'];
          brands.add(brandName);

          final List<dynamic> models = brand['modeles'];
          carModels[brandName] =
              models.map((model) => model['modele'] as String).toList();
        }

        return {
          'success': true,
          'brands': brands,
          'models': carModels,
        };
      }

      return {
        'success': false,
        'message': 'Erreur lors de la récupération des marques et modèles',
        'brands': <String>[],
        'models': <String, List<String>>{},
      };
    } catch (e) {
      print('Error fetching brands and models: $e');
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur',
        'brands': <String>[],
        'models': <String, List<String>>{},
      };
    }
  }
}
