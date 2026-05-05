import 'dart:io';
import 'package:fixi/models/vehicle_paper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../../models/vehicle.dart';
import '../../providers/app_state.dart';
import '../../widgets/app_scaffold.dart';
import '../../theme/app_theme.dart';
import 'add_vehicle_page.dart';
import '../../services/vehicle_paper_api_service.dart';
import '../../utils/image_picker_utils.dart';
import 'package:intl/intl.dart';
// import '../../utils/date_utils.dart' as utils; // Commented out again - File not found
// import '../../widgets/image_picker_widget.dart'; // Keep image picker commented out

class AddVehiclePaperPage extends StatefulWidget {
  final String vehicleId;
  final VehiclePaper? paperToEdit;

  const AddVehiclePaperPage({
    super.key,
    required this.vehicleId,
    this.paperToEdit,
  });

  @override
  State<AddVehiclePaperPage> createState() => _AddVehiclePaperPageState();
}

class _AddVehiclePaperPageState extends State<AddVehiclePaperPage> {
  final _formKey = GlobalKey<FormState>();
  static const String storageBaseUrl =
      'https://fixirec.com/fixiapp/storage/app/public';
  DateTime? _startDate;
  DateTime? _expiryDate;
  final _notesController = TextEditingController();
  String? _selectedVehicleId;
  String? _selectedPaperType;
  bool _isLoading = false;
  String _paperName = '';
  final VehiclePaperApiService _paperService = VehiclePaperApiService();
  List<Map<String, dynamic>> _paperTypes = [];
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('fr_FR', null);
    _loadPaperTypes().then((_) {
      if (mounted && widget.paperToEdit != null) {
        setState(() {
          // Find the matching paper type from the loaded types
          final matchingType = _paperTypes.firstWhere(
            (type) =>
                type['type'].toString().toLowerCase() ==
                widget.paperToEdit!.name.toLowerCase(),
            orElse: () => {'type': widget.paperToEdit!.name, 'id': '0'},
          );
          _selectedPaperType = matchingType['type'];
        });
      }
    });
    if (widget.paperToEdit != null) {
      final paper = widget.paperToEdit!;
      _paperName = paper.name;
      _startDate = paper.startDate;
      _expiryDate = paper.expiryDate;
      _notesController.text = paper.notes ?? '';
    } else {
      _selectedVehicleId = widget.vehicleId;
    }
  }

  Future<void> _loadPaperTypes() async {
    try {
      final types = await _paperService.getPaperTypes();
      if (mounted) {
        setState(() {
          _paperTypes = types;
        });
      }
    } catch (e) {
      print('Error loading paper types: $e');
      // Show error message to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Erreur lors du chargement des types de papier: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Re-implemented _selectDate locally using showDatePicker
  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime initial = isStartDate
        ? (_startDate ?? DateTime.now())
        : (_expiryDate ?? DateTime.now().add(const Duration(days: 365)));

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _expiryDate = picked;
        }
      });
    }
  }

  // Re-implemented _formatDate locally
  String _formatDate(DateTime? date) {
    if (date == null) return 'Sélectionner une date';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedVehicleId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez sélectionner un véhicule'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      if (_selectedPaperType == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez sélectionner un type de papier'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      if (_startDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez sélectionner une date de début'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      if (_expiryDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez sélectionner une date de fin'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      setState(() => _isLoading = true);

      try {
        final paperData = {
          'type': _selectedPaperType,
          'date_debut': DateFormat('yyyy-MM-dd').format(_startDate!),
          'date_fin': DateFormat('yyyy-MM-dd').format(_expiryDate!),
          'notes': _notesController.text.trim().isNotEmpty
              ? _notesController.text.trim()
              : null,
          'photo': _imageFile?.path,
        };

        print('Submitting paper data: $paperData');
        final result = await _paperService.createVehiclePaper(
            _selectedVehicleId!, paperData);
        print('Submission result: $result');

        if (mounted) {
          if (result['success'] == true) {
            // Update local state
            final appState = context.read<AppState>();
            final paper = VehiclePaper(
              id: result['data']['id'].toString(),
              name: _selectedPaperType!,
              startDate: _startDate,
              expiryDate: _expiryDate!,
              imageUrl: result['data']['photo'] != null
                  ? '$storageBaseUrl${result['data']['photo']}'
                  : null,
              notes: _notesController.text.trim().isNotEmpty
                  ? _notesController.text.trim()
                  : null,
              vehicleId: _selectedVehicleId!,
            );
            appState.addPaperToVehicle(_selectedVehicleId!, paper);

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Papier ajouté avec succès'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context, true);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    result['message'] ?? 'Erreur lors de l\'ajout du papier'),
                backgroundColor: Colors.redAccent,
              ),
            );
          }
        }
      } catch (e) {
        print('Error submitting form: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur: ${e.toString()}'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  Future<void> _pickImage() async {
    final File? imageFile = await ImagePickerUtils.pickImage(context);
    if (imageFile != null) {
      setState(() {
        _imageFile = imageFile;
      });
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 360;

    // Récupérer la liste des véhicules
    final vehicles = Provider.of<AppState>(context).vehicles;

    // Si aucun véhicule n'existe ou si l'ID sélectionné n'existe pas dans la liste
    if (vehicles.isEmpty) {
      // Retourner un message d'erreur si aucun véhicule n'existe
      return AppScaffold(
        currentPage: AppPage.papiersVehicule,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 48, color: Colors.amber),
              const SizedBox(height: 16),
              const Text(
                'Aucun véhicule disponible',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Veuillez d\'abord ajouter un véhicule'),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const AddVehiclePage()),
                  (route) => false,
                ),
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Ajouter un véhicule'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                ),
              )
            ],
          ),
        ),
      );
    }

    // S'assurer que l'ID du véhicule existe dans la liste des véhicules
    if (_selectedVehicleId == null ||
        !vehicles.any((vehicle) => vehicle.id == _selectedVehicleId)) {
      // Sélectionner le premier véhicule si l'ID actuel n'existe pas
      _selectedVehicleId = vehicles.first.id;
    }

    // Récupérer le véhicule sélectionné
    final selectedVehicle =
        vehicles.firstWhere((v) => v.id == _selectedVehicleId,
            orElse: () => Vehicle(
                  id: 'unknown',
                  name: '',
                  brand: 'Véhicule',
                  model: 'inconnu',
                ));

    return AppScaffold(
      currentPage: AppPage.ajouterPapierVehicule,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête amélioré avec retour
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ajouter un papier de voiture',
                            style: TextStyle(
                              fontSize: isVerySmallScreen ? 20 : 22,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1A202C),
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Formulaire dans une carte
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sélection du véhicule
                      _buildFormField(
                        'Choisir un véhicule',
                        DropdownButtonFormField<String>(
                          value: _selectedVehicleId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  BorderSide(color: Colors.grey.shade300),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  BorderSide(color: Colors.grey.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                  color: AppTheme.primaryColor),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          icon: Icon(Icons.keyboard_arrow_down,
                              color: Colors.grey.shade700),
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade800,
                          ),
                          items: vehicles.map((vehicle) {
                            return DropdownMenuItem<String>(
                              value: vehicle.id,
                              child: Text(
                                '${vehicle.brand} ${vehicle.model} (${vehicle.name})',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (String? value) {
                            if (value != null) {
                              setState(() {
                                _selectedVehicleId = value;
                              });
                            }
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez sélectionner un véhicule';
                            }
                            return null;
                          },
                        ),
                      ),

                      // Type de papier
                      _buildFormField(
                        'Type de papier',
                        DropdownButtonFormField<String>(
                          value: _selectedPaperType,
                          isExpanded: true,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  BorderSide(color: Colors.grey.shade300),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  BorderSide(color: Colors.grey.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                  color: AppTheme.primaryColor),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          icon: Icon(Icons.keyboard_arrow_down,
                              color: Colors.grey.shade700),
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade800,
                          ),
                          hint: const Text('Sélectionner un type de papier'),
                          items: _paperTypes.map((type) {
                            return DropdownMenuItem<String>(
                              value: type['type'],
                              child: Text(
                                type['type'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (String? value) {
                            if (value != null) {
                              setState(() {
                                _selectedPaperType = value;
                              });
                            }
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez sélectionner un type de papier';
                            }
                            return null;
                          },
                        ),
                      ),

                      // Date de début
                      _buildFormField(
                        'Date de début',
                        InkWell(
                          onTap: () => _selectDate(context, true),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 14),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.white,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _formatDate(_startDate),
                                    style: TextStyle(
                                      color: _startDate == null
                                          ? Colors.grey.shade500
                                          : Colors.grey.shade800,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 20,
                                  color: Colors.grey.shade600,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Date de fin
                      _buildFormField(
                        'Date de fin',
                        InkWell(
                          onTap: () => _selectDate(context, false),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 14),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.white,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _formatDate(_expiryDate),
                                    style: TextStyle(
                                      color: _expiryDate == null
                                          ? Colors.grey.shade500
                                          : Colors.grey.shade800,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 20,
                                  color: Colors.grey.shade600,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Notes
                      _buildFormField(
                        'Notes (optionnel)',
                        TextFormField(
                          controller: _notesController,
                          maxLines: 3,
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade800,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Ajoutez des détails supplémentaires',
                            hintStyle: TextStyle(
                                color: Colors.grey.shade500, fontSize: 15),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  BorderSide(color: Colors.grey.shade300),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  BorderSide(color: Colors.grey.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                  color: AppTheme.primaryColor),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                      ),

                      // Photo upload section
                      const SizedBox(height: 20),
                      Center(
                        child: Column(
                          children: [
                            Text(
                              'Photo du document (optionnel)',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2D3748),
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 12),
                            GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.grey[100],
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                    width: 2,
                                  ),
                                  image: _imageFile != null
                                      ? DecorationImage(
                                          image: FileImage(_imageFile!),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: _imageFile == null
                                    ? Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.add_a_photo,
                                            size: 32,
                                            color: Colors.grey[400],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'Ajouter une photo',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 11,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      )
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Submit Button
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submitForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.0,
                                  ),
                                )
                              : const Text(
                                  'AJOUTER',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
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
    );
  }

  Widget _buildFormField(String label, Widget field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2D3748),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: field,
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
