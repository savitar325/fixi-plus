import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/api_config.dart';

class DriverPaperApiService {
  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();
  static const String apiBaseUrl = 'https://fixirec.com/fixiapp/api';
  static const String storageBaseUrl =
      'https://fixirec.com/fixiapp/storage/app/public';

  DriverPaperApiService() {
    _dio.options.baseUrl = apiBaseUrl;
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

  String _constructImageUrl(String? relativePath) {
    if (relativePath == null || relativePath.isEmpty) {
      return '';
    }
    // Remove any leading slashes to avoid double slashes in the URL
    final cleanPath =
        relativePath.startsWith('/') ? relativePath.substring(1) : relativePath;
    return '$storageBaseUrl/$cleanPath';
  }

  Future<Map<String, dynamic>> getDriverPapers() async {
    try {
      final response = await _dio.get('/user-papers');
      print('Driver papers response: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'success' && data['papiersConducteur'] != null) {
          final papers = data['papiersConducteur']['data'] as List;

          final mappedPapers = papers.map((paper) {
            // Parse dates safely
            DateTime? startDate;
            DateTime? expiryDate;

            try {
              if (paper['date_debut'] != null) {
                startDate = DateTime.parse(paper['date_debut'].toString());
              }
              if (paper['date_fin'] != null) {
                expiryDate = DateTime.parse(paper['date_fin'].toString());
              }
            } catch (e) {
              print('Error parsing dates: $e');
            }

            // If expiryDate failed to parse, set it to a future date to avoid crashes
            expiryDate ??= DateTime.now().add(const Duration(days: 365));

            // Construct full image URL
            final imageUrl = _constructImageUrl(paper['photo']?.toString());
            print(
                'Constructed image URL: $imageUrl from relative path: ${paper['photo']}');

            return {
              'id': paper['id']?.toString() ?? '',
              'name': paper['type'] ?? 'Document sans nom',
              'startDate': startDate?.toIso8601String(),
              'expiryDate': expiryDate.toIso8601String(),
              'imageUrl': imageUrl,
              'notes': paper['note']?.toString(),
              'isExpired': expiryDate.isBefore(DateTime.now()),
            };
          }).toList();

          return {
            'success': true,
            'papers': mappedPapers,
          };
        }
      }

      return {
        'success': false,
        'message': 'Erreur lors de la récupération des papiers',
        'papers': [],
      };
    } on DioException catch (e) {
      print('DioError fetching driver papers: $e');
      if (e.response?.statusCode == 401) {
        return {
          'success': false,
          'message': 'Session expirée. Veuillez vous reconnecter.',
          'needsReauth': true,
          'papers': [],
        };
      }
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur: ${e.message}',
        'papers': [],
      };
    } catch (e) {
      print('Error fetching driver papers: $e');
      return {
        'success': false,
        'message': 'Erreur inattendue: ${e.toString()}',
        'papers': [],
      };
    }
  }

  Future<Map<String, dynamic>> getDriverPaper(String id) async {
    try {
      final response = await _dio.get('/user-papers/$id');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data['status'] == 'success' && data['papierConducteur'] != null) {
          final paper = data['papierConducteur'];

          // Parse dates safely
          DateTime? startDate;
          DateTime? expiryDate;

          try {
            if (paper['date_debut'] != null) {
              startDate = DateTime.parse(paper['date_debut'].toString());
            }
            if (paper['date_fin'] != null) {
              expiryDate = DateTime.parse(paper['date_fin'].toString());
            }
          } catch (e) {
            print('Error parsing dates: $e');
          }

          // If expiryDate failed to parse, set it to a future date to avoid crashes
          expiryDate ??= DateTime.now().add(const Duration(days: 365));

          // Construct full image URL
          final imageUrl =
              _constructImageUrl(paper['document_url']?.toString());
          print(
              'Constructed image URL: $imageUrl from relative path: ${paper['document_url']}');

          return {
            'success': true,
            'paper': {
              'id': paper['id']?.toString() ?? '',
              'name': paper['type']?.toString() ?? 'Document sans nom',
              'startDate': startDate?.toIso8601String(),
              'expiryDate': expiryDate.toIso8601String(),
              'imageUrl': imageUrl,
              'notes': paper['notes']?.toString(),
              'isExpired': expiryDate.isBefore(DateTime.now()),
            },
          };
        }

        return {
          'success': false,
          'message': data['message'] ?? 'Papier non trouvé',
        };
      }

      return {
        'success': false,
        'message': 'Papier non trouvé',
      };
    } catch (e) {
      print('Error fetching driver paper: $e');
      if (e is DioException) {
        if (e.response?.statusCode == 401) {
          return {
            'success': false,
            'message': 'Session expirée. Veuillez vous reconnecter.',
            'needsReauth': true,
          };
        }
        if (e.response?.statusCode == 404) {
          return {
            'success': false,
            'message': 'Ce document est introuvable ou ne vous appartient pas.',
          };
        }
      }
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur',
      };
    }
  }

  Future<Map<String, dynamic>> addDriverPaper(
      Map<String, dynamic> paperData) async {
    try {
      print('Adding driver paper with data: $paperData');

      // Create FormData instance
      final formData = FormData.fromMap({
        'type': paperData['name'],
        'note': paperData['notes'],
        'date_debut': paperData['startDate'],
        'date_fin': paperData['expiryDate'],
      });

      // Add photo if present
      if (paperData['photo'] != null) {
        formData.files.add(MapEntry(
          'photo',
          await MultipartFile.fromFile(
            paperData['photo'],
            filename: paperData['photo'].split('/').last,
          ),
        ));
      }

      final response = await _dio.post(
        '/user-papers',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
            'Accept': 'application/json',
          },
        ),
      );

      print('Add paper response: ${response.data}');

      if (response.statusCode == 201) {
        final data = response.data;
        if (data['status'] == 'success') {
          return {
            'success': true,
            'paper': data['papier'],
            'message': 'Document ajouté avec succès',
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
        'message': 'Erreur lors de l\'ajout du document',
      };
    } catch (e) {
      print('Error adding driver paper: $e');
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur',
      };
    }
  }

  Future<Map<String, dynamic>> updateDriverPaper(
      String id, Map<String, dynamic> paperData) async {
    try {
      print('Updating driver paper with ID: $id');
      print('Update data: $paperData');

      // Create FormData instance
      final formData = FormData.fromMap({
        'type': paperData['name'],
        'note': paperData['notes'],
        'date_debut': paperData['startDate'],
        'date_fin': paperData['expiryDate'],
      });

      // Add photo if present and it's a new file (not a URL)
      if (paperData['photo'] != null &&
          paperData['photo'].toString().isNotEmpty &&
          !paperData['photo'].toString().startsWith('http')) {
        try {
          formData.files.add(MapEntry(
            'photo',
            await MultipartFile.fromFile(
              paperData['photo'],
              filename: paperData['photo'].split('/').last,
            ),
          ));
        } catch (e) {
          print('Error adding photo to form data: $e');
          // Continue without the photo if there's an error
        }
      }

      final response = await _dio.post(
        '/user-papers/$id',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
            'Accept': 'application/json',
          },
        ),
      );

      print('Update response: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['status'] == 'success') {
          return {
            'success': true,
            'paper': data['papier'],
            'message': 'Document mis à jour avec succès',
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

      // Handle not found error
      if (response.statusCode == 404) {
        return {
          'success': false,
          'message': 'Document non trouvé ou non autorisé',
        };
      }

      return {
        'success': false,
        'message': 'Erreur lors de la mise à jour du document',
      };
    } catch (e) {
      print('Error updating driver paper: $e');
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur',
      };
    }
  }

  Future<Map<String, dynamic>> deleteDriverPaper(String id) async {
    try {
      // Create FormData with _method=DELETE for method spoofing
      final formData = FormData.fromMap({
        '_method': 'DELETE',
      });

      // Use POST with _method=DELETE for proper method spoofing
      final response = await _dio.post(
        '/user-papers/$id',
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
            'message': data['message'] ?? 'Document supprimé avec succès',
          };
        }
      }

      // Handle not found error
      if (response.statusCode == 404) {
        return {
          'success': false,
          'message': 'Document non trouvé ou non autorisé',
        };
      }

      // Handle already deleted error
      if (response.statusCode == 410) {
        return {
          'success': false,
          'message': 'Ce document a déjà été supprimé',
        };
      }

      return {
        'success': false,
        'message': 'Erreur lors de la suppression du document',
      };
    } catch (e) {
      print('Error deleting driver paper: $e');
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur',
      };
    }
  }
}
