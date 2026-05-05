import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../models/user.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../models/user_profile.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ApiService _apiService = ApiService();
  User? _user;
  bool _isLoading = true;
  String? _error;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  String? _selectedCity;
  String? _selectedNeighborhood;
  List<String> _cities = [];
  List<String> _neighborhoods = [];

  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isCurrentPasswordVisible = false;
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  UserProfile? userProfile;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
    try {
      final userResponse = await _apiService.getUserProfile();
      final citiesResponse = await _apiService.getCities();

      setState(() {
        _user = User.fromJson(userResponse['data']['user']);
        _nameController.text = _user?.name ?? '';
        _emailController.text = _user?.email ?? '';
        _phoneController.text = _user?.telephone ?? '';

        _cities = citiesResponse.map((city) => city.trim()).toSet().toList();

        String? userCity = _user?.ville?.trim();
        String? matchingCityInList;
        if (userCity != null) {
          for (String city in _cities) {
            if (city.toLowerCase() == userCity.toLowerCase()) {
              matchingCityInList = city;
              break;
            }
          }
        }

        _selectedCity = matchingCityInList;

        _isLoading = false;
      });

      if (_selectedCity != null) {
        await _fetchNeighborhoods(_selectedCity!);
        setState(() {
          String? userNeighborhood = _user?.quartier?.trim();
          String? matchingNeighborhoodInList;
          if (userNeighborhood != null) {
            for (String neighborhood in _neighborhoods) {
              if (neighborhood.trim().toLowerCase() ==
                  userNeighborhood.toLowerCase()) {
                matchingNeighborhoodInList = neighborhood.trim();
                break;
              }
            }
          }
          _selectedNeighborhood = matchingNeighborhoodInList;
        });
      } else {
        setState(() {
          _neighborhoods = [];
          _selectedNeighborhood = null;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchCities() async {
    // This method is no longer needed as cities are fetched in _fetchUserProfile
  }

  Future<void> _fetchNeighborhoods(String city) async {
    try {
      final neighborhoods = await _apiService.getNeighborhoods(city);
      setState(() {
        // Trim neighborhoods before setting the list
        _neighborhoods = neighborhoods.map((n) => n.trim()).toList();
      });
    } catch (e) {
      print('Error fetching neighborhoods: $e');
      setState(() {
        _neighborhoods = []; // Clear neighborhoods on error
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Informations du profil'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Informations du profil'),
        ),
        body: Center(child: Text('Error: $_error')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Informations du profil'),
      ),
      body: Center(
        // Center the content horizontally
        child: Container(
          constraints: const BoxConstraints(
              maxWidth: 600), // Limit the width for a professional look
          child: SingleChildScrollView(
            padding:
                const EdgeInsets.all(16.0), // Add padding around the content
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch, // Stretch children horizontally
              children: [
                // Informations du profil section
                Card(
                  // Wrap section in a Card
                  elevation: 2.0, // Add some shadow
                  margin: const EdgeInsets.only(
                      bottom: 24.0), // Add margin below the card
                  child: Padding(
                    // Add padding inside the card
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Informations du profil',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8.0),
                        const Text(
                          'Mettre à jour les informations de profil et l\'adresse e-mail de votre compte.',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 24.0),

                        // Nom
                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nom',
                            border: OutlineInputBorder(), // Add a border
                          ),
                        ),
                        const SizedBox(height: 16.0),

                        // Email
                        TextField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            border: OutlineInputBorder(), // Add a border
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16.0),

                        // Téléphone
                        TextField(
                          controller: _phoneController,
                          decoration: const InputDecoration(
                            labelText: 'Téléphone',
                            border: OutlineInputBorder(), // Add a border
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16.0),

                        // La ville
                        DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'La ville',
                            border: OutlineInputBorder(), // Add a border
                          ),
                          value: _selectedCity,
                          items: _cities
                              .map((city) => DropdownMenuItem(
                                    value: city,
                                    child: Text(city),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedCity = value;
                              _selectedNeighborhood =
                                  null; // Reset neighborhood when city changes
                              _neighborhoods = []; // Clear neighborhood list
                              if (value != null) {
                                _fetchNeighborhoods(value);
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 16.0),

                        // Le quartier
                        DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'Le quartier',
                            border: OutlineInputBorder(), // Add a border
                          ),
                          value: _selectedNeighborhood, // Use state variable
                          items: _neighborhoods
                              .map((label) => DropdownMenuItem(
                                    value: label,
                                    child: Text(label),
                                  ))
                              .toList(),
                          onChanged: _selectedCity == null
                              ? null // Disable if no city is selected
                              : (value) {
                                  setState(() {
                                    _selectedNeighborhood = value;
                                  });
                                },
                        ),
                        const SizedBox(height: 24.0),

                        // Sauvegarder button for profile info
                        Center(
                          child: ElevatedButton(
                            onPressed: _updateProfile,
                            style: ElevatedButton.styleFrom(
                              // Style the button
                              backgroundColor:
                                  Colors.redAccent, // Background color
                              foregroundColor: Colors.white, // Text color
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12.0,
                                  horizontal: 24.0), // Add padding
                              textStyle: const TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.bold), // Text style
                              shape: RoundedRectangleBorder(
                                // Rounded corners
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              minimumSize: Size(double.infinity,
                                  0), // Make button stretch horizontally, adjust as needed
                            ),
                            child: const Text('SAUVEGARDER'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Mettre à jour le mot de passe section
                Card(
                  // Wrap section in a Card
                  elevation: 2.0, // Add some shadow
                  child: Padding(
                    // Add padding inside the card
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mettre à jour le mot de passe',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8.0),
                        const Text(
                          'Assurez-vous que votre compte utilise un mot de passe long et aléatoire pour rester en sécurité.',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 24.0),

                        // Mot de passe actuel
                        TextField(
                          controller: _currentPasswordController,
                          decoration: InputDecoration(
                            labelText: 'Mot de passe actuel',
                            border: OutlineInputBorder(), // Add a border
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isCurrentPasswordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isCurrentPasswordVisible =
                                      !_isCurrentPasswordVisible;
                                });
                              },
                            ),
                          ),
                          obscureText: !_isCurrentPasswordVisible,
                        ),
                        const SizedBox(height: 16.0),

                        // Nouveau mot de passe
                        TextField(
                          controller: _newPasswordController,
                          decoration: InputDecoration(
                            labelText: 'Nouveau mot de passe',
                            border: OutlineInputBorder(), // Add a border
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isNewPasswordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isNewPasswordVisible =
                                      !_isNewPasswordVisible;
                                });
                              },
                            ),
                          ),
                          obscureText: !_isNewPasswordVisible,
                        ),
                        const SizedBox(height: 16.0),

                        // Confirmez le mot de passe
                        TextField(
                          controller: _confirmPasswordController,
                          decoration: InputDecoration(
                            labelText: 'Confirmez le mot de passe',
                            border: OutlineInputBorder(), // Add a border
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isConfirmPasswordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isConfirmPasswordVisible =
                                      !_isConfirmPasswordVisible;
                                });
                              },
                            ),
                          ),
                          obscureText: !_isConfirmPasswordVisible,
                        ),
                        const SizedBox(height: 24.0),

                        // Sauvegarder button for password
                        Center(
                          child: ElevatedButton(
                            onPressed: _updatePassword,
                            style: ElevatedButton.styleFrom(
                              // Style the button
                              backgroundColor:
                                  Colors.redAccent, // Background color
                              foregroundColor: Colors.white, // Text color
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12.0,
                                  horizontal: 24.0), // Add padding
                              textStyle: const TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.bold), // Text style
                              shape: RoundedRectangleBorder(
                                // Rounded corners
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              minimumSize: Size(double.infinity,
                                  0), // Make button stretch horizontally, adjust as needed
                            ),
                            child: const Text('SAUVEGARDER'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _updateProfile() async {
    try {
      // Show a loading indicator (optional)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Updating profile...')),
      );

      final response = await _apiService.updateProfile(
        name: _nameController.text,
        email: _emailController.text,
        telephone: _phoneController.text,
        ville: _selectedCity ?? '',
        quartier: _selectedNeighborhood,
      );

      if (response['success']) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
        // Optionally, update the _user object or re-fetch the profile
        _fetchUserProfile();
      } else {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Failed to update profile: ${response['message']}')),
        );
      }
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    }
  }

  Future<void> _updatePassword() async {
    // Add basic validation
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('New password and confirm password do not match.')),
      );
      return;
    }

    if (_currentPasswordController.text.isEmpty ||
        _newPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all password fields.')),
      );
      return;
    }

    try {
      // Show a loading indicator (optional)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Updating password...')),
      );

      final response = await _apiService.updatePassword(
        currentPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
        newPasswordConfirmation: _confirmPasswordController.text,
      );

      if (response['success']) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password updated successfully!')),
        );
        // Clear password fields
        _currentPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
      } else {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Failed to update password: ${response['message']}')),
        );
      }
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    }
  }

  Future<void> loadUserProfile() async {
    userProfile = await ApiService().fetchUserProfile();
  }
}
