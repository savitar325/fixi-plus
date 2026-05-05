import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/user_profile.dart';

class ApiService {
  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();

  ApiService() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'token');
        if (token != null) {
          print('Token found in storage: $token');
          options.headers['Authorization'] = 'Bearer $token';
        } else {
          print('No token found in storage');
        }
        print('Making request to: ${options.uri}');
        return handler.next(options);
      },
      onError: (DioException e, ErrorInterceptorHandler handler) {
        if (e.response?.statusCode == 401) {
          // Handle unauthorized error (e.g., logout user)
          _handleUnauthorized();
        }
        print('Dio Error: ${e.message}');
        if (e.response != null) {
          print('Dio Error Response Data: ${e.response?.data}');
        }
        return handler.next(e);
      },
    ));
  }

  Future<void> _handleUnauthorized() async {
    await _storage.delete(key: 'token');
    // You might want to add navigation logic here to redirect to login
  }

  Future<Response> get(String path,
      {Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.get('$apiBaseUrl$path',
          queryParameters: queryParameters);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> post(String path, {dynamic data}) async {
    try {
      return await _dio.post('$apiBaseUrl$path', data: data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> put(String path, {dynamic data}) async {
    try {
      return await _dio.put('$apiBaseUrl$path', data: data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> delete(String path) async {
    try {
      return await _dio.delete('$apiBaseUrl$path');
    } catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(dynamic error) {
    if (error is DioException) {
      if (error.response != null) {
        // Handle server error response
        final data = error.response?.data;
        final message = data is Map ? data['message'] : 'An error occurred';
        // Include status code if available
        final statusCode = error.response?.statusCode;
        return Exception(
            'Server error [Status: ${statusCode ?? 'N/A'}]: ${message ?? 'No message provided'}');
      } else if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return Exception(
            'Connection timeout. Please check your internet connection.');
      } else if (error.message != null) {
        // Include Dio error message if no response
        return Exception('Network error: ${error.message}');
      } else {
        return Exception('An unknown Dio error occurred');
      }
    }
    return Exception('An unexpected error occurred: ${error.toString()}');
  }

  static const String apiBaseUrl =
      'https://fixirec.com/fixiapp/api'; // Updated to use the production URL

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String telephone,
    required String ville,
    String? quartier,
  }) async {
    try {
      print('Sending request to: ${Uri.parse('$apiBaseUrl/register')}');
      final response = await http.post(
        Uri.parse('$apiBaseUrl/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'telephone': telephone,
          'ville': ville,
          'quartier': quartier,
        }),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Store token securely
        await _storage.write(key: 'token', value: data['token']);
        return {
          'success': true,
          'user': User.fromJson(data['data']),
          'token': data['token'],
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Une erreur est survenue',
        };
      }
    } catch (e) {
      print('Error during registration: $e');
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur: $e',
      };
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      print('Sending login request to: ${Uri.parse('$apiBaseUrl/login')}');
      final response = await http.post(
        Uri.parse('$apiBaseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      print('Login response status: ${response.statusCode}');
      print('Login response body: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        // Store token securely
        await _storage.write(key: 'token', value: data['token']);
        return {
          'success': true,
          'user': User.fromJson(data['user']),
          'token': data['token'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Email ou mot de passe incorrect',
        };
      }
    } catch (e) {
      print('Error during login: $e');
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur',
      };
    }
  }

  Future<Map<String, dynamic>> logout(String token) async {
    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/logout'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Déconnexion réussie',
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur lors de la déconnexion',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion au serveur',
      };
    }
  }

  Future<Map<String, dynamic>> signInWithGoogle(String accessToken) async {
    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/auth/google/callback'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'access_token': accessToken,
          'photo_url': await _storage.read(key: 'google_photo_url'),
        }),
      );

      print('Google sign-in response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = User.fromJson(data['user']);

        // Store additional user data
        await _storage.write(key: 'user_name', value: user.name);
        final photoUrl = await _storage.read(key: 'google_photo_url');
        if (photoUrl != null) {
          await _storage.write(key: 'user_image', value: photoUrl);
        }

        return {
          'status': 'success',
          'token': data['token'],
          'user': user,
          'needs_profile_completion': data['needs_profile_completion'] ?? false,
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'status': 'error',
          'error': error['message'] ??
              'Une erreur est survenue lors de la connexion Google',
        };
      }
    } catch (e) {
      print('Error during Google sign-in: $e');
      return {
        'status': 'error',
        'error': 'Erreur de connexion au serveur',
      };
    }
  }

  // Get all cities
  Future<List<String>> getCities() async {
    try {
      final response = await http.get(
        Uri.parse('https://fixirec.com/fixiapp/api/data/ville'),
        headers: {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((city) => city['ville'].toString()).toList();
      } else {
        throw Exception('Failed to load cities');
      }
    } catch (e) {
      print('Error fetching cities: $e');
      return [];
    }
  }

  // Get neighborhoods for a city
  Future<List<String>> getNeighborhoods(String city) async {
    try {
      final response = await http.get(
        Uri.parse('https://fixirec.com/fixiapp/api/data/ville'),
        headers: {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final cityData = data.firstWhere(
          (c) => c['ville'] == city,
          orElse: () => {'quartiers': []},
        );
        return (cityData['quartiers'] as List)
            .map((quartier) => quartier['quartier'].toString())
            .toList();
      } else {
        throw Exception('Failed to load neighborhoods');
      }
    } catch (e) {
      print('Error fetching neighborhoods: $e');
      return [];
    }
  }

  // Profile related methods
  Future<Map<String, dynamic>> getUserProfile() async {
    try {
      print('Fetching user profile...');
      final response = await get('/profile');
      print('Profile Response Status: ${response.statusCode}');
      print('Profile Response Data: ${response.data}');

      // Get the stored profile image if it exists
      final userImage = await _storage.read(key: 'user_image');

      if (userImage != null) {
        // If we have a stored profile image, add it to the response data
        if (response.data['user'] is Map) {
          response.data['user']['provider_token'] = userImage;
        }
      }

      return {
        'success': true,
        'data': response.data,
      };
    } catch (e) {
      print('Error fetching user profile: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    required String telephone,
    required String ville,
    String? quartier,
  }) async {
    try {
      final response = await put('/user/profile', data: {
        'name': name,
        'email': email,
        'telephone': telephone,
        'ville': ville,
        'quartier': quartier,
      });
      return {
        'success': true,
        'data': response.data,
      };
    } catch (e) {
      String errorMessage = 'Erreur lors de la mise à jour du profil';
      if (e is DioException) {
        if (e.response != null) {
          // Extract error message from backend response if available
          final data = e.response?.data;
          if (data is Map && data.containsKey('message')) {
            errorMessage = data['message'];
          } else if (data != null) {
            // If no 'message' key but data exists, use the data string representation
            errorMessage = data.toString();
          }
          // Optionally, add status code to the error message
          if (e.response?.statusCode != null) {
            errorMessage =
                'Server error [Status: ${e.response!.statusCode}]: $errorMessage';
          }
        } else {
          // Network error (e.g., timeout, no internet)
          errorMessage = 'Network error: ${e.message}';
        }
      } else {
        // Other unexpected errors
        errorMessage = 'An unexpected error occurred: ${e.toString()}';
      }
      return {
        'success': false,
        'message': errorMessage,
      };
    }
  }

  Future<Map<String, dynamic>> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    try {
      final response = await put('/user/password', data: {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': newPasswordConfirmation,
      });
      return {
        'success': true,
        'message': 'Mot de passe mis à jour avec succès',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur lors de la mise à jour du mot de passe',
      };
    }
  }

  Future<void> handleLogout() async {
    try {
      final token = await _storage.read(key: 'token');
      if (token != null) {
        await logout(token);
      }
      await _storage.delete(key: 'token');
    } catch (e) {
      print('Error during logout: $e');
    }
  }

  Future<UserProfile> fetchUserProfile() async {
    final token = await _storage.read(key: 'token');
    final response = await http.get(
      Uri.parse('$apiBaseUrl/user/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return UserProfile.fromJson(data);
    } else {
      throw Exception('Erreur lors du chargement du profil');
    }
  }

  Future<Map<String, dynamic>> completeProfile({
    required String telephone,
    required String ville,
  }) async {
    try {
      final response = await _dio.post('$apiBaseUrl/complete-profile', data: {
        'telephone': telephone,
        'ville': ville,
      });

      print('Complete profile response: ${response.data}');

      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return {
          'status': 'success',
          'user': response.data['user'],
        };
      } else {
        final message = response.data['errors'] ??
            response.data['message'] ??
            'Une erreur est survenue';
        return {
          'status': 'error',
          'message': message is Map ? message.values.join('\n') : message,
        };
      }
    } catch (e) {
      print('Error completing profile: $e');
      if (e is DioException && e.response != null) {
        final data = e.response?.data;
        String message = 'Erreur de connexion au serveur';
        if (data != null && data['errors'] != null) {
          if (data['errors'] is Map) {
            message = (data['errors'] as Map).values.join('\n');
          } else {
            message = data['errors'].toString();
          }
        } else if (data != null && data['message'] != null) {
          message = data['message'];
        }
        return {
          'status': 'error',
          'message': message,
        };
      }
      return {
        'status': 'error',
        'message': 'Erreur de connexion au serveur',
      };
    }
  }
}
