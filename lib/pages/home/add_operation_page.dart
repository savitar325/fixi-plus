import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../../models/operation.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/app_card.dart';
import '../../utils/image_picker_utils.dart';

class AddOperationPage extends StatefulWidget {
  final String vehicleId;

  const AddOperationPage({
    super.key,
    required this.vehicleId,
  });

  @override
  State<AddOperationPage> createState() => _AddOperationPageState();
}

class _AddOperationPageState extends State<AddOperationPage> {
  final _formKey = GlobalKey<FormState>();
  File? _imageFile;
  DateTime? _operationDate;
  final _mileageController = TextEditingController();
  final _costController = TextEditingController();
  final _garageController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedCategory;
  String? _selectedOperationName;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize date formatting for French locale
    initializeDateFormatting('fr_FR', null);
  }

  // Catégories avec leurs icônes
  final Map<String, IconData> _categoryIcons = {
    'Mécanique': Icons.build,
    'Lavage': Icons.water_drop,
    'Carrosserie': Icons.car_repair,
    'Pneumatique': Icons.tire_repair
  };

  // Couleurs des catégories
  final Map<String, Color> _categoryColors = {
    'Mécanique': Colors.orange,
    'Lavage': Colors.blue,
    'Carrosserie': Colors.green,
    'Pneumatique': Colors.red
  };

  List<String> get _categories => _categoryIcons.keys.toList();

  final Map<String, List<String>> _operationsByCategory = {
    'Mécanique': [
      'Réparation de moteur',
      'Entretien et vidange',
      'Diagnostic électronique',
      'Remplacement de pièces',
      'Autre'
    ],
    'Lavage': [
      'Lavage extérieur',
      'Lavage intérieur',
      'Nettoyage complet',
      'Autre'
    ],
    'Carrosserie': [
      'Réparation de carrosserie',
      'Peinture',
      'Remplacement de vitres',
      'Autre'
    ],
    'Pneumatique': [
      'Changement de pneus',
      'Équilibrage',
      'Réparation de pneus',
      'Autre'
    ]
  };

  Future<void> _pickImage() async {
    final File? imageFile = await ImagePickerUtils.pickImage(context);
    if (imageFile != null) {
      setState(() {
        _imageFile = imageFile;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _operationDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.grey.shade800,
            ),
            dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _operationDate = picked;
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) {
      return 'Sélectionner une date';
    }
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _saveOperation() async {
    if (_formKey.currentState!.validate() &&
        _selectedCategory != null &&
        _selectedOperationName != null &&
        _operationDate != null) {
      setState(() {
        _isLoading = true;
      });

      try {
        final operation = Operation(
          id: DateTime.now().toString(),
          vehicleId: widget.vehicleId,
          category: _selectedCategory!,
          name: _selectedOperationName,
          date: _operationDate!,
          mileage: int.tryParse(_mileageController.text),
          garage:
              _garageController.text.isNotEmpty ? _garageController.text : null,
          description: _descriptionController.text.isNotEmpty
              ? _descriptionController.text
              : null,
          cost: double.tryParse(_costController.text),
          imageUrl: _imageFile?.path,
        );

        final appState = Provider.of<AppState>(context, listen: false);
        appState.addOperationToVehicle(widget.vehicleId, operation);

        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Opération ajoutée avec succès'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 360;

    return AppScaffold(
      currentPage: AppPage.operations,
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
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(50),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Icon(
                            Icons.arrow_back,
                            color: Colors.grey.shade800,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Ajouter une opération',
                        style: TextStyle(
                          fontSize: isVerySmallScreen ? 20 : 22,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1A202C),
                          letterSpacing: 0.3,
                        ),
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
                      // Catégorie
                      _buildFormField(
                        'Catégorie',
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedCategory,
                              isExpanded: true,
                              hint: const Text('Sélectionner une catégorie'),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 15),
                              borderRadius: BorderRadius.circular(10),
                              icon: Icon(Icons.keyboard_arrow_down,
                                  color: Colors.grey.shade700),
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey.shade800,
                              ),
                              onChanged: (String? value) {
                                if (value != null) {
                                  setState(() {
                                    _selectedCategory = value;
                                    _selectedOperationName = null;
                                  });
                                }
                              },
                              items: _categories.map((category) {
                                final iconColor =
                                    _categoryColors[category] ?? Colors.grey;
                                return DropdownMenuItem<String>(
                                  value: category,
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: iconColor.withOpacity(0.1),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          _categoryIcons[category] ??
                                              Icons.build,
                                          color: iconColor,
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        category,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),

                      // Type d'opération
                      if (_selectedCategory != null)
                        _buildFormField(
                          'Type d\'opération',
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedOperationName,
                                isExpanded: true,
                                hint: const Text(
                                    'Sélectionner un type d\'opération'),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 15),
                                borderRadius: BorderRadius.circular(10),
                                icon: Icon(Icons.keyboard_arrow_down,
                                    color: Colors.grey.shade700),
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.grey.shade800,
                                ),
                                onChanged: (String? value) {
                                  if (value != null) {
                                    setState(() {
                                      _selectedOperationName = value;
                                    });
                                  }
                                },
                                items: _operationsByCategory[_selectedCategory]!
                                    .map((operationName) {
                                  return DropdownMenuItem<String>(
                                    value: operationName,
                                    child: Text(
                                      operationName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),

                      // Date d'opération
                      _buildFormField(
                        'Date d\'opération',
                        InkWell(
                          onTap: () => _selectDate(context),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 14),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _formatDate(_operationDate),
                                    style: TextStyle(
                                      color: _operationDate == null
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

                      // Kilométrage
                      _buildFormField(
                        'Kilométrage',
                        TextFormField(
                          controller: _mileageController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade800,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Entrez le kilométrage',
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
                          ),
                        ),
                      ),

                      // Garage
                      _buildFormField(
                        'Garage',
                        TextFormField(
                          controller: _garageController,
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade800,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Entrez le nom du garage',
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
                          ),
                        ),
                      ),

                      // Coût
                      _buildFormField(
                        'Coût (DH)',
                        TextFormField(
                          controller: _costController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade800,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Entrez le coût',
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
                          ),
                        ),
                      ),

                      // Description
                      _buildFormField(
                        'Description',
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 4,
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade800,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Ajoutez des détails sur l\'opération',
                            hintStyle: TextStyle(
                                color: Colors.grey.shade500, fontSize: 15),
                            contentPadding: const EdgeInsets.all(15),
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
                            fillColor: Colors.grey.shade50,
                          ),
                        ),
                      ),

                      // Photo
                      _buildFormField(
                        'Photo (optionnel)',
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
                                            height: isVerySmallScreen ? 4 : 8),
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
                      ),

                      // Bouton d'ajout
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading
                              ? null
                              : () async {
                                  await _saveOperation();
                                },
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
        field,
        const SizedBox(height: 20),
      ],
    );
  }
}
