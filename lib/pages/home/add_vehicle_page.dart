import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../models/vehicle.dart';
import '../../providers/app_state.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_button.dart';
import '../../theme/app_theme.dart';
import '../../utils/image_picker_utils.dart';
import '../../services/vehicle_api_service.dart';
// Import the Accueil class

class AddVehiclePage extends StatefulWidget {
  const AddVehiclePage({super.key});

  @override
  State<AddVehiclePage> createState() => _AddVehiclePageState();
}

class _AddVehiclePageState extends State<AddVehiclePage> {
  final _formKey = GlobalKey<FormState>();
  final _vehicleService = VehicleApiService();
  File? _imageFile;
  final _registrationPartOneController = TextEditingController(); // 6 chiffres
  final _registrationPartThreeController =
      TextEditingController(); // 2 chiffres
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  DateTime? _firstRegistrationDate;
  DateTime? _purchaseDate;
  DateTime? _customsDate;
  bool _isLoading = false;
  bool _isLoadingBrands = true;
  String? _selectedBrand;
  String? _selectedModel;
  String? _selectedArabicLetter;
  String? _selectedRegionNumber;
  String? _error;

  List<String> _carBrands = [];
  Map<String, List<String>> _carModels = {};

  final List<String> _arabicLetters = [
    'ا',
    'ب',
    'ت',
    'ث',
    'ج',
    'ح',
    'خ',
    'د',
    'ذ',
    'ر',
    'ز',
    'س',
    'ش',
    'ص',
    'ض',
    'ط',
    'ظ',
    'ع',
    'غ',
    'ف',
    'ق',
    'ك',
    'ل',
    'م',
    'ن',
    'ه',
    'و',
    'ي'
  ];
  final List<String> _regionNumbers =
      List.generate(99, (index) => (index + 1).toString().padLeft(2, '0'));

  @override
  void initState() {
    super.initState();
    _loadBrandsAndModels();
  }

  Future<void> _loadBrandsAndModels() async {
    try {
      setState(() {
        _isLoadingBrands = true;
      });

      final result = await _vehicleService.getBrandsAndModels();

      if (mounted) {
        if (result['success'] == true) {
          setState(() {
            _carBrands = List<String>.from(result['brands']);
            _carModels = Map<String, List<String>>.from(result['models']);
            _isLoadingBrands = false;
          });
        } else {
          setState(() {
            _error = result['message'];
            _isLoadingBrands = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_error ?? 'Erreur lors du chargement des marques'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Erreur lors du chargement des marques: $e';
          _isLoadingBrands = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_error!),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  List<String> _getModelsForBrand(String? brand) {
    if (brand == null) return [];
    return _carModels[brand] ?? [];
  }

  Future<void> _pickImage() async {
    final File? imageFile = await ImagePickerUtils.pickImage(context);
    if (imageFile != null) {
      setState(() {
        _imageFile = imageFile;
      });
    }
  }

  Future<void> _selectDate(BuildContext context, int dateType) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (dateType == 1) {
          _firstRegistrationDate = picked;
        } else if (dateType == 2) {
          _purchaseDate = picked;
        } else if (dateType == 3) {
          _customsDate = picked;
        }
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'JJ/MM/AAAA';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _formatRegistration() {
    String formattedRegistration = '';

    // Add the first part (6 digits)
    if (_registrationPartOneController.text.isNotEmpty) {
      formattedRegistration += _registrationPartOneController.text;
    }

    // Add the Arabic letter with a hyphen
    if (_selectedArabicLetter != null && _selectedArabicLetter!.isNotEmpty) {
      formattedRegistration += '-${_selectedArabicLetter}';
    }

    // Add the region number with a hyphen
    if (_registrationPartThreeController.text.isNotEmpty) {
      formattedRegistration += '-${_registrationPartThreeController.text}';
    }

    return formattedRegistration;
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      try {
        // Format the registration number
        final formattedRegistration = _formatRegistration();

        // Validate the format
        final RegExp registrationFormat = RegExp(r'^\d{6}\-[أ-ي]\-\d{2}$');
        if (!registrationFormat.hasMatch(formattedRegistration)) {
          setState(() {
            _error = 'Le format d\'immatriculation doit être XXXXXX-X-XX';
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_error!),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }

        // Ensure required fields are not null
        if (_selectedBrand == null || _selectedModel == null) {
          setState(() {
            _error = 'Veuillez sélectionner une marque et un modèle';
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_error!),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }

        // Prepare vehicle data
        final vehicleData = {
          'numero_immatriculation': formattedRegistration,
          'marque': _selectedBrand!,
          'modele': _selectedModel!,
          'photo': _imageFile?.path,
          'date_de_première_mise_en_circulation':
              _firstRegistrationDate?.toIso8601String(),
          'date_achat': _purchaseDate?.toIso8601String(),
          'date_dedouanement': _customsDate?.toIso8601String(),
        };

        // Call the API service to add the vehicle
        final result = await _vehicleService.addVehicle(vehicleData);

        if (mounted) {
          if (result['success'] == true) {
            // Create a Vehicle object from the API response
            final vehicleData = result['vehicle'] as Map<String, dynamic>;

            // Ensure required fields are present in the response
            final vehicleId = vehicleData['id']?.toString();
            final vehicleName =
                vehicleData['numero_immatriculation']?.toString();
            final vehicleBrand = vehicleData['marque']?.toString();
            final vehicleModel = vehicleData['modele']?.toString();

            if (vehicleId == null ||
                vehicleName == null ||
                vehicleBrand == null ||
                vehicleModel == null) {
              throw Exception('Missing required fields in vehicle response');
            }

            final vehicle = Vehicle(
              id: vehicleId,
              name: vehicleName,
              brand: vehicleBrand,
              model: vehicleModel,
              imageUrl: vehicleData['photo']?.toString(),
              firstRegistrationDate:
                  vehicleData['date_de_première_mise_en_circulation'] != null
                      ? DateTime.parse(
                          vehicleData['date_de_première_mise_en_circulation']
                              as String)
                      : null,
              purchaseDate: vehicleData['date_achat'] != null
                  ? DateTime.parse(vehicleData['date_achat'] as String)
                  : null,
              customsDate: vehicleData['date_de_dédouanement'] != null
                  ? DateTime.parse(
                      vehicleData['date_de_dédouanement'] as String)
                  : null,
            );

            // Add the vehicle to the app state
            context.read<AppState>().addVehicle(vehicle);

            // Show success message and navigate back
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Véhicule ajouté avec succès'),
                backgroundColor: Colors.green,
              ),
            );

            Navigator.of(context).pop();
          } else {
            // Show error message
            setState(() {
              _error =
                  result['message'] ?? 'Erreur lors de l\'ajout du véhicule';
              if (result['errors'] != null) {
                // Handle specific validation errors
                final errors = result['errors'] as Map<String, dynamic>;
                if (errors.containsKey('numero_immatriculation')) {
                  _error = errors['numero_immatriculation'][0];
                }
              }
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(_error!),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _error = 'Une erreur est survenue: $e';
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_error!),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _registrationPartOneController.dispose();
    _registrationPartThreeController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  // Style commun pour les labels de champ
  TextStyle _getLabelStyle(bool isVerySmallScreen) {
    return TextStyle(
      fontSize: isVerySmallScreen ? 13 : 14,
      fontWeight: FontWeight.w500,
      color: const Color(0xFF1F2937),
    );
  }

  // Style commun pour les bordures des champs
  InputDecoration _getInputDecoration(String hint, bool isVerySmallScreen) {
    return InputDecoration(
      hintText: hint,
      contentPadding: EdgeInsets.symmetric(
        horizontal: isVerySmallScreen ? 10 : 12,
        vertical: isVerySmallScreen ? 12 : 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppTheme.primaryColor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 360;

    return AppScaffold(
      currentPage: AppPage.ajouterVoiture,
      child: _isLoadingBrands
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                vertical: isVerySmallScreen ? 16 : 24,
                horizontal: isVerySmallScreen ? 16 : 24,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with back button
                    Row(
                      children: [
                        const SizedBox(width: 8),
                        Text(
                          'Ajouter un véhicule',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Form in a card
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Registration number section
                          Text(
                            'Numéro d\'immatriculation',
                            style: _getLabelStyle(isVerySmallScreen),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              // First part (6 digits)
                              Expanded(
                                flex: 3,
                                child: TextFormField(
                                  controller: _registrationPartOneController,
                                  keyboardType: TextInputType.number,
                                  maxLength: 6,
                                  decoration: _getInputDecoration(
                                      '123456', isVerySmallScreen),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Requis';
                                    }
                                    if (value.length != 6 ||
                                        !RegExp(r'^\d{6}$').hasMatch(value)) {
                                      return 'Doit être 6 chiffres';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Arabic letter
                              Expanded(
                                flex: 2,
                                child: DropdownButtonFormField<String>(
                                  value: _selectedArabicLetter,
                                  decoration: _getInputDecoration(
                                      'أ', isVerySmallScreen),
                                  items: _arabicLetters.map((String letter) {
                                    return DropdownMenuItem<String>(
                                      value: letter,
                                      child: Text(letter),
                                    );
                                  }).toList(),
                                  onChanged: (String? value) {
                                    if (value != null) {
                                      setState(() {
                                        _selectedArabicLetter = value;
                                      });
                                    }
                                  },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Requis';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Last part (2 digits)
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: _registrationPartThreeController,
                                  keyboardType: TextInputType.number,
                                  maxLength: 2,
                                  decoration: _getInputDecoration(
                                      '01', isVerySmallScreen),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Requis';
                                    }
                                    if (value.length != 2 ||
                                        !RegExp(r'^\d{2}$').hasMatch(value)) {
                                      return 'Doit être 2 chiffres';
                                    }
                                    final numValue = int.tryParse(value);
                                    if (numValue == null ||
                                        numValue < 1 ||
                                        numValue > 99) {
                                      return 'Entre 01 et 99';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Brand field
                          Text(
                            'Marque',
                            style: _getLabelStyle(isVerySmallScreen),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: _selectedBrand,
                            decoration: _getInputDecoration(
                                'Sélectionner la marque', isVerySmallScreen),
                            items: _carBrands.map((String brand) {
                              return DropdownMenuItem<String>(
                                value: brand,
                                child: Text(brand),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              if (newValue != null) {
                                setState(() {
                                  _selectedBrand = newValue;
                                  _selectedModel =
                                      null; // Reset model when brand changes
                                });
                              }
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez sélectionner une marque';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Model field
                          Text(
                            'Modèle',
                            style: _getLabelStyle(isVerySmallScreen),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: _selectedModel,
                            decoration: _getInputDecoration(
                                'Sélectionner le modèle', isVerySmallScreen),
                            items: _getModelsForBrand(_selectedBrand)
                                .map((String model) {
                              return DropdownMenuItem<String>(
                                value: model,
                                child: Text(model),
                              );
                            }).toList(),
                            onChanged: _selectedBrand == null
                                ? null
                                : (String? newValue) {
                                    if (newValue != null) {
                                      setState(() {
                                        _selectedModel = newValue;
                                      });
                                    }
                                  },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez sélectionner un modèle';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // First registration date field
                          Text(
                            'Date de première mise en circulation (Optionnel)',
                            style: _getLabelStyle(isVerySmallScreen),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () => _selectDate(context, 1),
                            child: InputDecorator(
                              decoration: _getInputDecoration(
                                      'JJ/MM/AAAA', isVerySmallScreen)
                                  .copyWith(
                                suffixIcon: Icon(Icons.calendar_today,
                                    size: isVerySmallScreen ? 18 : 20),
                              ),
                              child: Text(
                                _formatDate(_firstRegistrationDate),
                                style: TextStyle(
                                  color: _firstRegistrationDate == null
                                      ? Colors.grey.shade600
                                      : Colors.black87,
                                  fontSize: isVerySmallScreen ? 13 : 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Purchase date field
                          Text(
                            'Date d\'achat (Optionnel)',
                            style: _getLabelStyle(isVerySmallScreen),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () => _selectDate(context, 2),
                            child: InputDecorator(
                              decoration: _getInputDecoration(
                                      'JJ/MM/AAAA', isVerySmallScreen)
                                  .copyWith(
                                suffixIcon: Icon(Icons.calendar_today,
                                    size: isVerySmallScreen ? 18 : 20),
                              ),
                              child: Text(
                                _formatDate(_purchaseDate),
                                style: TextStyle(
                                  color: _purchaseDate == null
                                      ? Colors.grey.shade600
                                      : Colors.black87,
                                  fontSize: isVerySmallScreen ? 13 : 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Customs date field
                          Text(
                            'Date de dédouanement (Optionnel)',
                            style: _getLabelStyle(isVerySmallScreen),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () => _selectDate(context, 3),
                            child: InputDecorator(
                              decoration: _getInputDecoration(
                                      'JJ/MM/AAAA', isVerySmallScreen)
                                  .copyWith(
                                suffixIcon: Icon(Icons.calendar_today,
                                    size: isVerySmallScreen ? 18 : 20),
                              ),
                              child: Text(
                                _formatDate(_customsDate),
                                style: TextStyle(
                                  color: _customsDate == null
                                      ? Colors.grey.shade600
                                      : Colors.black87,
                                  fontSize: isVerySmallScreen ? 13 : 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Photo field
                          Text(
                            'Photo (Optionnel)',
                            style: _getLabelStyle(isVerySmallScreen),
                          ),
                          const SizedBox(height: 12),
                          GestureDetector(
                            onTap: _pickImage,
                            child: Center(
                              child: Container(
                                width: isVerySmallScreen
                                    ? 100
                                    : (isSmallScreen ? 120 : 140),
                                height: isVerySmallScreen
                                    ? 100
                                    : (isSmallScreen ? 120 : 140),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  shape: BoxShape.circle,
                                  image: _imageFile != null
                                      ? DecorationImage(
                                          image: FileImage(_imageFile!),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                    width: 1,
                                  ),
                                ),
                                child: _imageFile == null
                                    ? Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.add_a_photo,
                                            size: isVerySmallScreen
                                                ? 28
                                                : (isSmallScreen ? 32 : 40),
                                            color: Colors.grey[400],
                                          ),
                                          SizedBox(
                                              height:
                                                  isVerySmallScreen ? 4 : 8),
                                          Text(
                                            'Ajouter une photo',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: isVerySmallScreen
                                                  ? 9
                                                  : (isSmallScreen ? 10 : 12),
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    AppButton(
                      text: 'AJOUTER',
                      isLoading: _isLoading,
                      onPressed: _isLoading
                          ? null
                          : () async {
                              _submitForm();
                            },
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
