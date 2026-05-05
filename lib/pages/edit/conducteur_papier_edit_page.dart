import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import '../../utils/image_picker_utils.dart';
import '../../models/driver_paper.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_scaffold.dart';
import '../../services/driver_paper_api_service.dart';
import '../home/papiers_conducteur_page.dart';

class ConducteurPapierEditPage extends StatefulWidget {
  final DriverPaper paper;
  final String conducteurId;

  const ConducteurPapierEditPage({
    super.key,
    required this.paper,
    required this.conducteurId,
  });

  @override
  State<ConducteurPapierEditPage> createState() =>
      _ConducteurPapierEditPageState();
}

class _ConducteurPapierEditPageState extends State<ConducteurPapierEditPage> {
  final _formKey = GlobalKey<FormState>();
  File? _imageFile;
  DateTime? _startDate;
  DateTime? _expiryDate;
  final _notesController = TextEditingController();
  String? _selectedPaperType;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _paperTypes = [
    {"id": 1, "type": "Permis de Conduire"},
    {"id": 2, "type": "Visite Médicale (Conduite)"},
    {"id": 3, "type": "Autorisation de Conduire"},
  ];

  @override
  void initState() {
    super.initState();
    // Initialize date formatting for French locale
    initializeDateFormatting('fr_FR', null);

    // Initialize data from existing paper
    _selectedPaperType = widget.paper.name;
    _startDate = widget.paper.startDate;
    _expiryDate = widget.paper.expiryDate;
    _notesController.text = widget.paper.notes ?? '';

    // Don't try to create a File from a network URL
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
            // If end date is before start date, update it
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
    if (_formKey.currentState!.validate()) {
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
        final apiService = DriverPaperApiService();

        // Determine the photo path to send
        String? photoPath;
        if (_imageFile != null) {
          photoPath = _imageFile!.path;
        } else if (widget.paper.imageUrl != null &&
            widget.paper.imageUrl!.isNotEmpty) {
          photoPath = widget.paper.imageUrl;
        }

        // Prepare paper data
        final paperData = {
          'name': _selectedPaperType!,
          'startDate': _startDate?.toIso8601String(),
          'expiryDate': _expiryDate!.toIso8601String(),
          'notes': _notesController.text.trim(),
          'photo': photoPath,
        };

        // Call API to update paper
        final response =
            await apiService.updateDriverPaper(widget.paper.id, paperData);

        if (response['success'] == true) {
          if (mounted) {
            // Navigate to PapiersConducteurPage and remove all previous routes
            await Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => const PapiersConducteurPage(),
              ),
              (route) => false,
            );

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    response['message'] ?? 'Document modifié avec succès!'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    response['message'] ?? 'Erreur lors de la modification'),
                backgroundColor: Colors.redAccent,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur lors de la modification: $e'),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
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
      currentPage: AppPage.papiersConducteur,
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
                            'Modifier un papier de conducteur',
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

                      // Paper type with categories
                      _buildFormField(
                        'Type de papier',
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedPaperType,
                              isExpanded: true,
                              hint:
                                  const Text('Sélectionner un type de papier'),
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
                                    _selectedPaperType = value;
                                  });
                                }
                              },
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
                            ),
                          ),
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
