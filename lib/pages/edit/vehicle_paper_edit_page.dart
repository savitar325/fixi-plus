import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import '../../models/vehicle_paper.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/app_card.dart';
import '../../services/vehicle_paper_api_service.dart';
import '../../utils/image_picker_utils.dart';
import '../../providers/app_state.dart';

class VehiclePaperEditPage extends StatefulWidget {
  final VehiclePaper paper;
  final String vehicleId;
  final String vehicleName;

  const VehiclePaperEditPage({
    super.key,
    required this.paper,
    required this.vehicleId,
    required this.vehicleName,
  });

  @override
  State<VehiclePaperEditPage> createState() => _VehiclePaperEditPageState();
}

class _VehiclePaperEditPageState extends State<VehiclePaperEditPage> {
  final _formKey = GlobalKey<FormState>();
  File? _imageFile;
  DateTime? _startDate;
  DateTime? _expiryDate;
  final _notesController = TextEditingController();
  String? _selectedPaperType;
  bool _isLoading = false;
  final VehiclePaperApiService _paperService = VehiclePaperApiService();
  List<Map<String, dynamic>> _paperTypes = [];

  final TextStyle _labelStyle = const TextStyle(
      fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF4B5563));

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('fr_FR', null);
    _loadPaperTypes().then((_) {
      if (mounted) {
        setState(() {
          // Find the matching paper type from the loaded types
          final matchingType = _paperTypes.firstWhere(
            (type) =>
                type['type'].toString().toLowerCase() ==
                widget.paper.name.toLowerCase(),
            orElse: () => {'type': widget.paper.name, 'id': '0'},
          );
          _selectedPaperType = matchingType['type'];
        });
      }
    });
    _startDate = widget.paper.startDate;
    _expiryDate = widget.paper.expiryDate;
    _notesController.text = widget.paper.notes ?? '';

    if (widget.paper.imageUrl != null &&
        widget.paper.imageUrl!.isNotEmpty &&
        !widget.paper.imageUrl!.startsWith('http')) {
      try {
        _imageFile = File(widget.paper.imageUrl!);
        if (!_imageFile!.existsSync()) {
          _imageFile = null;
        }
      } catch (e) {
        debugPrint("Error creating file from path: $e");
      }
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

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final File? imageFile = await ImagePickerUtils.pickImage(context);
    if (imageFile != null) {
      setState(() {
        _imageFile = imageFile;
      });
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    try {
      final DateTime initial = isStartDate
          ? (_startDate ?? DateTime.now())
          : (_expiryDate ?? DateTime.now().add(const Duration(days: 365)));

      final firstAllowedDate =
          isStartDate ? DateTime(2000) : _startDate ?? DateTime(2000);
      final lastAllowedDate =
          isStartDate ? (_expiryDate ?? DateTime(2101)) : DateTime(2101);

      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: firstAllowedDate,
        lastDate: lastAllowedDate,
        locale: const Locale('fr', 'FR'),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: AppTheme.primaryColor,
                onPrimary: Colors.white,
                onSurface: Colors.grey.shade800,
              ),
              dialogTheme: DialogThemeData(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            child: child!,
          );
        },
      );

      if (picked != null) {
        setState(() {
          if (isStartDate) {
            _startDate = picked;
            if (_expiryDate != null && _expiryDate!.isBefore(_startDate!)) {
              _expiryDate = _startDate;
            }
          } else {
            _expiryDate = picked;
          }
        });
      }
    } catch (e) {
      debugPrint("Date picking cancelled or failed: $e");
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Sélectionner une date';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) {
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

    setState(() => _isLoading = true);

    try {
      final paperData = {
        'type': _selectedPaperType,
        'date_debut':
            DateFormat('yyyy-MM-dd').format(_startDate ?? DateTime.now()),
        'date_fin': DateFormat('yyyy-MM-dd').format(
            _expiryDate ?? DateTime.now().add(const Duration(days: 365))),
        'notes':
            _notesController.text.isNotEmpty ? _notesController.text : null,
        'photo': _imageFile?.path,
      };

      final result = await _paperService.updateVehiclePaper(
          widget.vehicleId, widget.paper.id, paperData);

      if (mounted) {
        if (result['success'] == true) {
          // Update local state
          final updatedPaper = widget.paper.copyWith(
            name: _selectedPaperType,
            startDate: _startDate,
            expiryDate:
                _expiryDate ?? DateTime.now().add(const Duration(days: 365)),
            imageUrl: result['data']['photo'] ?? widget.paper.imageUrl,
            notes:
                _notesController.text.isNotEmpty ? _notesController.text : null,
          );

          context
              .read<AppState>()
              .updateVehiclePaper(widget.vehicleId, updatedPaper);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Papier modifié avec succès'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text(result['message'] ?? 'Erreur lors de la modification'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } catch (e) {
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

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 360;

    return AppScaffold(
      currentPage: AppPage.papiersVehicule,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with back button
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Modifier un papier de véhicule',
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Photo - Moved to be first
                      _buildFormField(
                        'Photo du document (optionnel)',
                        GestureDetector(
                          onTap: _pickImage,
                          child: Center(
                            child: Container(
                              width: double.infinity,
                              height: 180,
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                                image: _imageFile != null
                                    ? DecorationImage(
                                        image: FileImage(_imageFile!),
                                        fit: BoxFit.cover,
                                      )
                                    : (widget.paper.imageUrl != null &&
                                            widget.paper.imageUrl!.isNotEmpty &&
                                            widget.paper.imageUrl!
                                                .startsWith('http'))
                                        ? DecorationImage(
                                            image: NetworkImage(
                                                widget.paper.imageUrl!),
                                            fit: BoxFit.cover,
                                            onError: (error, stackTrace) {
                                              print(
                                                  'Error loading image: $error');
                                            },
                                          )
                                        : null,
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                  width: 1,
                                ),
                              ),
                              child: (_imageFile == null &&
                                      (widget.paper.imageUrl == null ||
                                          widget.paper.imageUrl!.isEmpty ||
                                          !widget.paper.imageUrl!
                                              .startsWith('http')))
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

                      // Type de papier
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Type de papier', style: _labelStyle),
                            const SizedBox(height: 8),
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
                              hint:
                                  const Text('Sélectionner un type de papier'),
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
                          ],
                        ),
                      ),

                      // Start date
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

                      // End date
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
                            fillColor: Colors.grey.shade50,
                          ),
                        ),
                      ),

                      // Update button
                      const SizedBox(height: 12),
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
                                  'MODIFIER',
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
}
