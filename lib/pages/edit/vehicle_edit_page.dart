import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../models/vehicle.dart';
import '../../providers/app_state.dart';
import '../../widgets/app_scaffold.dart';
import '../../theme/app_theme.dart';
import '../home/voitures_page.dart';
import '../../utils/image_picker_utils.dart';
import '../../services/vehicle_api_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class VehicleEditPage extends StatefulWidget {
  final Vehicle vehicle;

  const VehicleEditPage({
    super.key,
    required this.vehicle,
  });

  @override
  State<VehicleEditPage> createState() => _VehicleEditPageState();
}

class _VehicleEditPageState extends State<VehicleEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _vehicleService = VehicleApiService();
  File? _imageFile;
  String? _imageUrlForPreview;
  final _registrationPartOneController = TextEditingController();
  final _registrationPartThreeController = TextEditingController();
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

  @override
  void initState() {
    super.initState();
    _initializeBasicData();
    _loadBrandsAndModels();
  }

  void _initializeBasicData() {
    try {
      final registrationParts = widget.vehicle.name.split('-');
      if (registrationParts.length >= 3) {
        _registrationPartOneController.text = registrationParts[0];
        _selectedArabicLetter = registrationParts[1];
        _registrationPartThreeController.text = registrationParts[2];
      }

      _brandController.text = widget.vehicle.brand;
      _modelController.text = widget.vehicle.model;
      _selectedBrand = widget.vehicle.brand;
      _selectedModel = widget.vehicle.model;
      _imageUrlForPreview = widget.vehicle.imageUrl;

      _firstRegistrationDate = widget.vehicle.firstRegistrationDate;
      _purchaseDate = widget.vehicle.purchaseDate;
      _customsDate = widget.vehicle.customsDate;
    } catch (e) {
      print('Error initializing data: $e');
    }
  }

  Future<void> _loadBrandsAndModels() async {
    try {
      setState(() {
        _isLoadingBrands = true;
        _error = null;
      });

      final result = await _vehicleService.getBrandsAndModels();

      if (!mounted) return;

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
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_error ?? 'Erreur lors du chargement des marques'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;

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

  List<String> _getModelsForBrand(String? brand) {
    if (brand == null) return [];
    return _carModels[brand] ?? [];
  }

  @override
  void dispose() {
    _registrationPartOneController.dispose();
    _registrationPartThreeController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final File? imageFile = await ImagePickerUtils.pickImage(context);
    if (imageFile != null) {
      setState(() {
        _imageFile = imageFile;
        _imageUrlForPreview = null; // Clear network URL if new file picked
      });
    }
  }

  Future<void> _selectDate(BuildContext context, [int? dateType = 0]) async {
    DateTime? initialDate;
    DateTime? picked;

    // Use the right initial date based on which date we're picking
    switch (dateType) {
      case 1:
        initialDate = _firstRegistrationDate ?? DateTime.now();
        break;
      case 2:
        initialDate = _purchaseDate ?? DateTime.now();
        break;
      case 3:
        initialDate = _customsDate ?? DateTime.now();
        break;
      default:
        initialDate = _firstRegistrationDate ?? DateTime.now();
    }

    picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              onSurface: AppTheme.textPrimaryColor,
            ),
            dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        switch (dateType) {
          case 1:
            _firstRegistrationDate = picked;
            break;
          case 2:
            _purchaseDate = picked;
            break;
          case 3:
            _customsDate = picked;
            break;
          default:
            _firstRegistrationDate = picked;
        }
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Sélectionner la date';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  // Method to format the registration
  String _formatRegistration() {
    String formattedRegistration = '';

    if (_registrationPartOneController.text.isNotEmpty) {
      formattedRegistration += _registrationPartOneController.text;
    }

    if (_selectedArabicLetter != null && _selectedArabicLetter!.isNotEmpty) {
      formattedRegistration += '-$_selectedArabicLetter';
    }

    if (_registrationPartThreeController.text.isNotEmpty) {
      formattedRegistration += '-${_registrationPartThreeController.text}';
    }

    return formattedRegistration;
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Format registration number parts
      final part1 = _registrationPartOneController.text.trim();
      final part2 = _selectedArabicLetter ?? '';
      final part3 = _registrationPartThreeController.text.trim();

      // Validate registration number parts
      if (part1.isEmpty || part2.isEmpty || part3.isEmpty) {
        setState(() {
          _error = 'Tous les champs d\'immatriculation sont obligatoires';
          _isLoading = false;
        });
        return;
      }

      // Format the data exactly as the backend expects it
      final vehicleData = {
        'part1': part1,
        'part2': part2,
        'part3': part3,
        'marque': _selectedBrand ?? '',
        'modele': _selectedModel ?? '',
      };

      // Add optional dates if they are set
      if (_firstRegistrationDate != null) {
        vehicleData['date_de_première_mise_en_circulation'] =
            DateFormat('yyyy-MM-dd').format(_firstRegistrationDate!);
      }

      if (_purchaseDate != null) {
        vehicleData['date_achat'] =
            DateFormat('yyyy-MM-dd').format(_purchaseDate!);
      }

      if (_customsDate != null) {
        vehicleData['date_de_dédouanement'] =
            DateFormat('yyyy-MM-dd').format(_customsDate!);
      }

      // Only add photo if a new one is selected
      if (_imageFile != null) {
        vehicleData['photo'] = _imageFile!.path;
      }

      print('Sending vehicle data: $vehicleData');

      final result =
          await _vehicleService.updateVehicle(widget.vehicle.id, vehicleData);

      if (result['success']) {
        if (mounted) {
          // Get the updated vehicle from the response
          final updatedVehicle = Vehicle(
            id: widget.vehicle.id,
            name: '$part1-$part2-$part3',
            brand: vehicleData['marque']!,
            model: vehicleData['modele']!,
            imageUrl: result['vehicle']?['photo'] ?? widget.vehicle.imageUrl,
            firstRegistrationDate: _firstRegistrationDate,
            purchaseDate: _purchaseDate,
            papers: widget.vehicle.papers,
            operations: widget.vehicle.operations,
          );

          // Update the vehicle in AppState
          final appState = Provider.of<AppState>(context, listen: false);
          appState.updateVehicle(updatedVehicle);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Véhicule mis à jour avec succès'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const VoituresPage()),
            (route) => false,
          );
        }
      } else {
        setState(() {
          _error = result['message'];
          if (result['errors'] != null) {
            final errors = result['errors'] as Map<String, dynamic>;
            final errorMessages = <String>[];

            // Collect all error messages
            errors.forEach((key, value) {
              if (value is List && value.isNotEmpty) {
                errorMessages.add(value[0].toString());
              } else if (value != null) {
                errorMessages.add(value.toString());
              }
            });

            _error =
                errorMessages.isNotEmpty ? errorMessages.join('\n') : _error;
          }
        });

        // Show error in a more visible way
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_error ?? 'Une erreur est survenue'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: 'OK',
                textColor: Colors.white,
                onPressed: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                },
              ),
            ),
          );
        }
      }
    } catch (e) {
      print('Error updating vehicle: $e');
      setState(() {
        _error = 'Une erreur est survenue lors de la mise à jour';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Une erreur est survenue lors de la mise à jour'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Helper for Text Field Decoration
  InputDecoration _buildInputDecoration(String label,
      {String? hint, IconData? prefixIcon}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, color: Colors.grey.shade600, size: 20)
          : null,
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.primaryColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
      labelStyle: TextStyle(color: Colors.grey.shade700, fontSize: 15),
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      counterStyle: TextStyle(color: Colors.grey.shade500, fontSize: 12),
      errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 360;

    return AppScaffold(
      currentPage: AppPage.voitures,
      child: GestureDetector(
        onTap: () =>
            FocusScope.of(context).unfocus(), // Dismiss keyboard on tap outside
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Modifier le véhicule',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimaryColor,
                              fontSize: 24,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Form Card
              Card(
                elevation: 3,
                shadowColor: Colors.black.withOpacity(0.2),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Vehicle Image Picker
                        Center(
                          child: Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              Container(
                                width: 150,
                                height: 150,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.grey.shade300, width: 1),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                  image: _imageFile != null
                                      ? DecorationImage(
                                          image: FileImage(_imageFile!),
                                          fit: BoxFit.cover)
                                      : (_imageUrlForPreview != null
                                          ? DecorationImage(
                                              image: NetworkImage(
                                                  _imageUrlForPreview!),
                                              fit: BoxFit.cover)
                                          : null),
                                ),
                                child: (_imageFile == null &&
                                        _imageUrlForPreview == null)
                                    ? Icon(Icons.directions_car,
                                        size: 70, color: Colors.grey.shade400)
                                    : null,
                              ),
                              Positioned(
                                right: 5,
                                bottom: 5,
                                child: Material(
                                  color: AppTheme.primaryColor,
                                  shape: const CircleBorder(),
                                  elevation: 3,
                                  child: InkWell(
                                    onTap: _pickImage,
                                    customBorder: const CircleBorder(),
                                    child: const Padding(
                                      padding: EdgeInsets.all(10.0),
                                      child: Icon(Icons.camera_alt,
                                          color: Colors.white, size: 22),
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Registration number section
                        Text(
                          'Numéro d\'immatriculation',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppTheme.textPrimaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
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
                                decoration: _buildInputDecoration(
                                  'Numéro',
                                  hint: '123456',
                                ),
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
                                decoration: _buildInputDecoration(
                                  'Lettre',
                                  hint: 'أ',
                                ),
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
                                decoration: _buildInputDecoration(
                                  'Région',
                                  hint: '01',
                                ),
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
                        const SizedBox(height: 24),

                        // Brand field
                        Text(
                          'Marque',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppTheme.textPrimaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedBrand,
                          decoration: _buildInputDecoration(
                            'Marque',
                            hint: 'Sélectionner la marque',
                          ),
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
                        const SizedBox(height: 24),

                        // Model field
                        Text(
                          'Modèle',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppTheme.textPrimaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedModel,
                          decoration: _buildInputDecoration(
                            'Modèle',
                            hint: 'Sélectionner le modèle',
                          ),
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
                        const SizedBox(height: 28),

                        // Dates section
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today,
                                  size: 20, color: AppTheme.primaryColor),
                              const SizedBox(width: 8),
                              Text(
                                'Dates importantes',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // First Registration Date
                        InkWell(
                          onTap: () => _selectDate(context, 1),
                          child: InputDecorator(
                            decoration: _buildInputDecoration(
                              'Date de 1ère mise en circulation',
                              hint: 'Sélectionner la date',
                              prefixIcon: Icons.calendar_today,
                            ),
                            child: Text(
                              _formatDate(_firstRegistrationDate),
                              style: TextStyle(
                                color: _firstRegistrationDate == null
                                    ? Colors.grey.shade500
                                    : Colors.black87,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Purchase Date
                        InkWell(
                          onTap: () => _selectDate(context, 2),
                          child: InputDecorator(
                            decoration: _buildInputDecoration(
                              'Date d\'achat',
                              hint: 'Sélectionner la date',
                              prefixIcon: Icons.calendar_today,
                            ),
                            child: Text(
                              _formatDate(_purchaseDate),
                              style: TextStyle(
                                color: _purchaseDate == null
                                    ? Colors.grey.shade500
                                    : Colors.black87,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Customs Date
                        InkWell(
                          onTap: () => _selectDate(context, 3),
                          child: InputDecorator(
                            decoration: _buildInputDecoration(
                              'Date de dédouanement',
                              hint: 'Sélectionner la date',
                              prefixIcon: Icons.calendar_today,
                            ),
                            child: Text(
                              _formatDate(_customsDate),
                              style: TextStyle(
                                color: _customsDate == null
                                    ? Colors.grey.shade500
                                    : Colors.black87,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton.icon(
                            onPressed: _isLoading
                                ? null
                                : () async {
                                    _submitForm();
                                  },
                            icon: _isLoading
                                ? Container(
                                    width: 24,
                                    height: 24,
                                    padding: const EdgeInsets.all(2.0),
                                    child: const CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 3,
                                    ),
                                  )
                                : const Icon(Icons.save, size: 22),
                            label: Text(
                              _isLoading ? 'MODIFICATION...' : 'Modifier',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 3,
                              shadowColor:
                                  AppTheme.primaryColor.withOpacity(0.3),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
